#pragma once

#include <string>
#include <string_view>

namespace vibecodegram::core {

inline constexpr std::string_view kVersion = "0.1.0";
inline constexpr std::string_view kLanguage = "C++20";

bool valid_username(std::string_view value) noexcept;
std::string engine_info();

} // namespace vibecodegram::core
