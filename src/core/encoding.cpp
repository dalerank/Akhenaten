#include "core/encoding.h"

int encoding_get_utf8_character_bytes(const char input) {
    if ((input & 0x80) == 0) { // 0xxx xxxx
        return 1;
    } else if ((input & 0xe0) == 0xc0) { // 110x xxxx
        return 2;
    } else if ((input & 0xf0) == 0xe0) { // 1110 xxxx
        return 3;
    } else if ((input & 0xf8) == 0xf0) { // 1111 0xxx
        return 4;
    } else {
        // continuation byte or unknown: fall back to 1
        return 1;
    }
}

void encoding_utf16_to_utf8(const uint16_t* input, char* output) {
    for (int i = 0; input[i]; i++) {
        if ((input[i] & 0xff80) == 0)
            *(output++) = input[i] & 0xff;
        else if ((input[i] & 0xf800) == 0) {
            *(output++) = ((input[i] >> 6) & 0xff) | 0xc0;
            *(output++) = (input[i] & 0x3f) | 0x80;
        } else if ((input[i] & 0xfc00) == 0xd800 && (input[i + 1] & 0xfc00) == 0xdc00) {
            *(output++) = (((input[i] + 64) >> 8) & 0x3) | 0xf0;
            *(output++) = (((input[i] >> 2) + 16) & 0x3f) | 0x80;
            *(output++) = ((input[i] >> 4) & 0x30) | 0x80 | ((input[i + 1] << 2) & 0xf);
            *(output++) = (input[i + 1] & 0x3f) | 0x80;
            i += 1;
        } else {
            *(output++) = ((input[i] >> 12) & 0xf) | 0xe0;
            *(output++) = ((input[i] >> 6) & 0x3f) | 0x80;
            *(output++) = (input[i] & 0x3f) | 0x80;
        }
    }

    *output = '\0';
}

void encoding_utf8_to_utf16(const char* input, uint16_t* output) {
    for (int i = 0; input[i];) {
        if ((input[i] & 0xe0) == 0xe0) {
            *(output++) = ((input[i] & 0x0f) << 12) | ((input[i + 1] & 0x3f) << 6) | (input[i + 2] & 0x3f);
            i += 3;
        } else if ((input[i] & 0xc0) == 0xc0) {
            *(output++) = ((input[i] & 0x1f) << 6) | (input[i + 1] & 0x3f);
            i += 2;
        } else {
            *(output++) = input[i];
            i += 1;
        }
    }

    *output = '\0';
}

uint32_t encoding_utf8_decode(const uint8_t* str, int* out_bytes) {
    *out_bytes = 1;
    int length = 0;
    uint32_t code = 0;
    if (str[0] < 0x80) {
        return str[0];
    } else if ((str[0] & 0xE0) == 0xC0) {
        length = 2;
        code = str[0] & 0x1F;
    } else if ((str[0] & 0xF0) == 0xE0) {
        length = 3;
        code = str[0] & 0x0F;
    } else if ((str[0] & 0xF8) == 0xF0) {
        length = 4;
        code = str[0] & 0x07;
    } else {
        return 0xFFFD;
    }

    for (int i = 1; i < length; ++i) {
        if ((str[i] & 0xC0) != 0x80) {
            return 0xFFFD;
        }
        code = (code << 6) | (str[i] & 0x3F);
    }

    *out_bytes = length;
    return code;
}

bool encoding_is_cjk_codepoint(uint32_t cp) {
    return (cp >= 0x2E80 && cp <= 0x9FFF) || (cp >= 0xAC00 && cp <= 0xD7AF) || (cp >= 0xF900 && cp <= 0xFAFF)
           || (cp >= 0xFE30 && cp <= 0xFE4F) || (cp >= 0xFF00 && cp <= 0xFF65);
}
