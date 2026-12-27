#pragma once

#include <cstdint>

uint32_t crc32_str(const char* P);
uint32_t crc32(const void* P, uint32_t len);
