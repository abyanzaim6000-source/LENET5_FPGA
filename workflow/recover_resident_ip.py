"""Recreate this experiment's resident IP package from the generated HLS RTL."""

import argparse
from pathlib import Path
import re
import shutil
import xml.etree.ElementTree as ET

DRIVER = Path("drivers/lenet5_top_int8_v1_0/src")
OFFSETS = re.compile(r"^#define\s+XLENET5_TOP_INT8_CONTROL_ADDR_(\w+)\s+(0x[\da-f]+)", re.M)
REGISTER = """        <spirit:register>
          <spirit:name>reuse_weights</spirit:name>
          <spirit:displayName>reuse_weights</spirit:displayName>
          <spirit:description>Reuse the loaded parameter buffers</spirit:description>
          <spirit:addressOffset>240</spirit:addressOffset>
          <spirit:size spirit:format="long">32</spirit:size>
          <spirit:access>write-only</spirit:access>
          <spirit:reset><spirit:value spirit:format="long">0</spirit:value></spirit:reset>
          <spirit:field><spirit:name>reuse_weights</spirit:name><spirit:bitOffset>0</spirit:bitOffset><spirit:bitWidth spirit:format="long">1</spirit:bitWidth><spirit:access>write-only</spirit:access></spirit:field>
        </spirit:register>
"""


def register_offsets(driver):
    return dict(OFFSETS.findall((driver / "xlenet5_top_int8_hw.h").read_text(encoding="utf-8")))


def recover(baseline, resident, destination):
    resident_driver = resident / "misc" / DRIVER
    original_registers = register_offsets(baseline / DRIVER)
    if len(original_registers) != 26 or register_offsets(resident_driver) != {
        **original_registers, "REUSE_WEIGHTS_DATA": "0xf0",
    }:
        raise ValueError("The generated resident and baseline driver maps differ")
    pairs = []
    for language in ("verilog", "vhdl"):
        original = baseline / "hdl" / language
        generated = resident / language
        suffixes = {".v", ".vhd", ".dat"}
        names = {file.name for file in original.iterdir() if file.suffix in suffixes}
        if names != {file.name for file in generated.iterdir() if file.suffix in suffixes}:
            raise ValueError(f"Generated {language} file set differs")
        pairs += [(generated / name, destination / "hdl" / language / name) for name in names]
    xml = (baseline / "component.xml").read_text(encoding="utf-8")
    name = xml.index("<spirit:name>result_2</spirit:name>")
    terminal = xml.index("</spirit:addressBlock>", name)
    insertion = xml.rindex("\n", 0, terminal) + 1
    new_xml = xml[:insertion] + REGISTER + xml[insertion:]
    ET.fromstring(new_xml)
    shutil.copytree(baseline, destination)
    for source, output in pairs:
        shutil.copyfile(source, output)
    shutil.copytree(resident_driver, destination / DRIVER, dirs_exist_ok=True)
    (destination / "component.xml").write_text(new_xml, encoding="utf-8")
    script = """set component [file join [file dirname [info script]] component.xml]
ipx::open_core $component
ipx::update_checksums [ipx::current_core]
ipx::save_core [ipx::current_core]
puts "===IP_REFRESHED==="
exit
"""
    (destination / "refresh_ip.tcl").write_text(script, encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline_ip", type=Path)
    parser.add_argument("resident_solution_impl", type=Path)
    parser.add_argument("output_ip", type=Path)
    args = parser.parse_args()
    recover(args.baseline_ip, args.resident_solution_impl, args.output_ip)
