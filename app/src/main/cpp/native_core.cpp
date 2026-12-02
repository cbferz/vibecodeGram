#include "native_core.hpp"
#include "../../../../shared/c/vg_validation.h"

namespace vibecodegram::core {

bool valid_username(std::string_view value) noexcept {
    return vg_validate_username(value.data(), value.size()) == 1;
}

std::string engine_info() {
    return "vibecodeGram Native Core " + std::string{kVersion} +
           "\nRuntime: " + std::string{kLanguage} +
           "\nShared validation: C17" +
           "\nMigration: foundation";
}

} // namespace vibecodegram::core
