#ifndef CORE_ENCODING_H
#define CORE_ENCODING_H

#include "core/locale.h"

#include <stdint.h>


/**
 * Returns the number of bytes that the next utf-8 character takes up
 * @param input Next input byte
 * @return Number of bytes used by the character
 */
int encoding_get_utf8_character_bytes(const char input);

/**
 * Converts an UTF-16 input input to UTF-8 output
 * @param input Input to convert, encoded using UTF-16
 * @param output Output buffer to store the UTF-8 encoded input
 */
void encoding_utf16_to_utf8(const uint16_t* input, char* output);

/**
 * Converts an UTF-8 input input to UTF-16 output
 * @param input Input to convert, encoded using UTF-8
 * @param output Output buffer to store the UTF-16 encoded input
 */
void encoding_utf8_to_utf16(const char* input, uint16_t* output);

uint32_t encoding_utf8_decode(const uint8_t* str, int* out_bytes);
bool encoding_is_cjk_codepoint(uint32_t cp);

#endif // CORE_ENCODING_H
