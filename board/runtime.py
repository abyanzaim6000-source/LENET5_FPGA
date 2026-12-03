"""PYNQ ownership and cache synchronization for the native execution loop."""

import ctypes as ct
import struct
import threading
from pathlib import Path

import numpy as np

_retained_after_fault = []
_board_lock = threading.RLock()
_active_runtime = None


class Runtime:
    def __init__(self, bitstream, native, parameters, scalars):
        global _active_runtime
        from pynq import Overlay, allocate

        self.native = ct.CDLL(str(Path(native).resolve()))
        self.native.l5_execute.argtypes = (ct.POINTER(ct.c_uint32), ct.c_uint32)
        self.native.l5_execute.restype = ct.c_int
        self.native.l5_argmax.argtypes = (ct.POINTER(ct.c_float),)
        self.native.l5_argmax.restype = ct.c_int
        self.native.l5_quantize_pixels.argtypes = (ct.POINTER(ct.c_uint8), ct.POINTER(ct.c_int8))
        self.native.l5_quantize_pixels.restype = None
        self.native.l5_execute_batch.argtypes = (
            ct.POINTER(ct.c_uint32), ct.POINTER(ct.c_uint32), ct.c_uint64,
            ct.c_uint64, ct.c_uint32, ct.c_uint32,
        )
        self.native.l5_execute_batch.restype = ct.c_int
        self.buffers = {}
        self.failed = False
        self.closed = False
        self.reuse = False
        with _board_lock:
            if _active_runtime is not None:
                raise RuntimeError("Close the existing runtime before reprogramming the overlay")
            self.overlay = Overlay(str(Path(bitstream).resolve()))
            instance = "lenet5_top_int8_0"
            self.accelerator = getattr(self.overlay, instance)
            registers = self.overlay.ip_dict[instance]["registers"]
            self.offsets = {key: int(item["address_offset"]) for key, item in registers.items()}
            mmio = self.accelerator.mmio.array
            self.registers = mmio.ctypes.data_as(ct.POINTER(ct.c_uint32))
            ctrl_word = self.offsets["CTRL"] // 4
            self.control = mmio[ctrl_word:ctrl_word + 1].ctypes.data_as(ct.POINTER(ct.c_uint32))
            try:
                self.buffers["image_r"] = allocate((784,), dtype=np.int8)
                self.buffers["result"] = allocate((10,), dtype=np.float32)
                for name, data in parameters.items():
                    buffer = allocate(data.shape, dtype=data.dtype)
                    self.buffers[name] = buffer
                    np.copyto(buffer, data)
                    buffer.sync_to_device()
                for name, buffer in self.buffers.items():
                    self._write_address(name, buffer)
                for name, value in scalars.items():
                    if isinstance(value, float):
                        value = struct.unpack("<I", struct.pack("<f", value))[0]
                    self.accelerator.write(self.offsets[name], value & 0xFFFFFFFF)
                _active_runtime = self
            except BaseException:
                self.close()
                raise

    def _write_address(self, name, buffer):
        address = int(buffer.device_address)
        self.accelerator.write(self.offsets[name + "_1"], address & 0xFFFFFFFF)
        self.accelerator.write(self.offsets[name + "_2"], address >> 32)

    def _dispatch(self, operation, *args):
        try:
            status = operation(*args)
            if status:
                raise RuntimeError(f"Accelerator did not complete (native status {status})")
        except BaseException:
            self.failed = True
            _retained_after_fault.append(self)
            raise

    def predict(self, image, timeout_ms=1000):
        if image.shape != (784,) or image.dtype not in (np.dtype("int8"), np.dtype("uint8")):
            raise ValueError("Expected 784 uint8 or quantized int8 pixels")
        if not 0 < timeout_ms <= 0xFFFFFFFF:
            raise ValueError("Timeout must be a positive uint32 in milliseconds")
        with _board_lock:
            if self.failed or self.closed:
                raise RuntimeError("Overlay instance is unavailable")
            target = self.buffers["image_r"]
            if image.dtype == np.uint8:
                source = np.ascontiguousarray(image)
                self.native.l5_quantize_pixels(
                    source.ctypes.data_as(ct.POINTER(ct.c_uint8)),
                    target.ctypes.data_as(ct.POINTER(ct.c_int8)),
                )
            else:
                np.copyto(target, image)
            target.sync_to_device()
            if "reuse_weights" in self.offsets and not self.reuse:
                self.accelerator.write(self.offsets["reuse_weights"], 0)
            self._dispatch(self.native.l5_execute, self.control, timeout_ms)
            if "reuse_weights" in self.offsets and not self.reuse:
                self.accelerator.write(self.offsets["reuse_weights"], 1)
                self.reuse = True
            scores = self.buffers["result"]
            scores.sync_from_device()
            index = self.native.l5_argmax(scores.ctypes.data_as(ct.POINTER(ct.c_float)))
            if index < 0:
                raise ValueError("The accelerator returned a non-finite score")
            return index, np.array(scores)

    def predict_batch(self, images, timeout_ms=1000):
        from pynq import allocate

        if images.ndim != 2 or images.shape[1] != 784 or images.dtype != np.int8:
            raise ValueError("Expected an array of quantized int8 images")
        if not 0 < len(images) <= 4096 or not 0 < timeout_ms <= 0xFFFFFFFF:
            raise ValueError("Invalid batch size or timeout")
        with _board_lock:
            if self.failed or self.closed:
                raise RuntimeError("Overlay instance is unavailable")
            if "reuse_weights" in self.offsets and not self.reuse:
                self.predict(images[0], timeout_ms)
            images_key, scores_key = "batch_images", "batch_scores"
            if self.buffers.get(images_key) is None or self.buffers[images_key].shape != images.shape:
                for key in (images_key, scores_key):
                    previous = self.buffers.pop(key, None)
                    if previous is not None:
                        previous.freebuffer()
                batch_images = allocate(images.shape, dtype=np.int8)
                self.buffers[images_key] = batch_images
                try:
                    self.buffers[scores_key] = allocate((len(images), 10), dtype=np.float32)
                except BaseException:
                    self.buffers.pop(images_key).freebuffer()
                    raise
            batch_images, batch_scores = self.buffers[images_key], self.buffers[scores_key]
            np.copyto(batch_images, images)
            batch_images.sync_to_device()
            fields = ("CTRL", "image_r_1", "image_r_2", "result_1", "result_2")
            offsets = (ct.c_uint32 * len(fields))(*(self.offsets[field] // 4 for field in fields))
            self._dispatch(
                self.native.l5_execute_batch, self.registers, offsets,
                batch_images.device_address, batch_scores.device_address,
                len(images), timeout_ms,
            )
            self._write_address("image_r", self.buffers["image_r"])
            self._write_address("result", self.buffers["result"])
            batch_scores.sync_from_device()
            return np.array(batch_scores)

    def close(self):
        global _active_runtime
        with _board_lock:
            if self.closed or self.failed:
                return
            self.closed = True
            for buffer in self.buffers.values():
                buffer.freebuffer()
            self.buffers.clear()
            if _active_runtime is self:
                _active_runtime = None
