#ifndef VG_VALIDATION_H
#define VG_VALIDATION_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Usernames are 3-32 lowercase ASCII characters: a-z, 0-9, underscore. */
int vg_validate_username(const char *value, size_t length);

#ifdef __cplusplus
}
#endif

#endif
