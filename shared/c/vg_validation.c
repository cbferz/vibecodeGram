#include "vg_validation.h"

int vg_validate_username(const char *value, size_t length) {
    size_t i;
    if (value == NULL || length < 3U || length > 32U) {
        return 0;
    }
    for (i = 0U; i < length; ++i) {
        const unsigned char c = (unsigned char)value[i];
        if (!((c >= (unsigned char)'a' && c <= (unsigned char)'z') ||
              (c >= (unsigned char)'0' && c <= (unsigned char)'9') ||
              c == (unsigned char)'_')) {
            return 0;
        }
    }
    return 1;
}
