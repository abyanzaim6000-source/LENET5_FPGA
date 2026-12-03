#include <chrono>
#include <cmath>
#include <cstddef>
#include <cstdint>

extern "C" int l5_execute(volatile std::uint32_t* control, std::uint32_t timeout_ms) {
    using clock = std::chrono::steady_clock;
    constexpr std::uint32_t start = 1;
    constexpr std::uint32_t done = 2;
    constexpr std::uint32_t idle = 4;

    // Reading the control word clears any previous completion.
    if ((*control & idle) == 0) {
        return 2;
    }
    const auto deadline = clock::now() + std::chrono::milliseconds(timeout_ms);
    *control = start;
    do {
        for (int poll = 0; poll < 64; ++poll) {
            if ((*control & done) != 0) {
                return 0;
            }
        }
    } while (clock::now() < deadline);
    return 1;
}

extern "C" int l5_argmax(const float* scores) {
    int best = 0;
    for (int i = 0; i < 10; ++i) {
        if (!std::isfinite(scores[i])) {
            return -1;
        }
        if (scores[i] > scores[best]) {
            best = i;
        }
    }
    return best;
}

extern "C" void l5_quantize_pixels(const std::uint8_t* input, std::int8_t* output) {
    for (std::size_t i = 0; i < 784; ++i) {
        output[i] = static_cast<std::int8_t>((input[i] * 127 + 127) / 255);
    }
}

extern "C" int l5_execute_batch(volatile std::uint32_t* registers,
                               const std::uint32_t* offsets,
                               std::uint64_t image_address, std::uint64_t result_address,
                               std::uint32_t count, std::uint32_t timeout_ms) {
    for (std::uint32_t i = 0; i < count; ++i) {
        registers[offsets[1]] = static_cast<std::uint32_t>(image_address);
        registers[offsets[2]] = static_cast<std::uint32_t>(image_address >> 32);
        registers[offsets[3]] = static_cast<std::uint32_t>(result_address);
        registers[offsets[4]] = static_cast<std::uint32_t>(result_address >> 32);
        const int status = l5_execute(registers + offsets[0], timeout_ms);
        if (status != 0) {
            return status;
        }
        image_address += 784;
        result_address += 10 * sizeof(float);
    }
    return 0;
}
