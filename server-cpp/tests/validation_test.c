#include "vg_validation.h"

#include <assert.h>
#include <stddef.h>

int main(void) {
    assert(vg_validate_username("ferz_01", 7U) == 1);
    assert(vg_validate_username("abc", 3U) == 1);
    assert(vg_validate_username("ab", 2U) == 0);
    assert(vg_validate_username("Upper", 5U) == 0);
    assert(vg_validate_username("has-dash", 8U) == 0);
    assert(vg_validate_username("with space", 10U) == 0);
    assert(vg_validate_username("", 0U) == 0);
    assert(vg_validate_username(NULL, 4U) == 0);
    return 0;
}
