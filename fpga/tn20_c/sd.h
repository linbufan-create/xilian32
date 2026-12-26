/* Read-only SDHC/SDXC over the TN20 command engine. No filesystem writes. */
#ifndef XILIAN32_SD_H
#define XILIAN32_SD_H
#include "tn20.h"

static inline void sd_wait(void) {
  /* Hardware always completes in at most 3456 oscillator clocks. */
  while (tn20_in(0x90) & 1) {}
}

static inline void sd_release(void) {
  tn20_out(0x90, 255);
  sd_wait();
}

static inline uint8_t sd_next(void) {
  tn20_out(0x91, 255);
  sd_wait();
  return tn20_in(0x91);
}

static inline unsigned sd_cmd(uint8_t cmd) {
  sd_release();
  tn20_out(0x90, cmd);
  sd_wait();
  for (unsigned n = 0; n < 16; ++n) {
    unsigned r = sd_next();
    if (r < 128) return r;
  }
  return 255;
}

static inline uint32_t sd_response(void) {
  uint32_t v = 0;
  for (unsigned i = 0; i < 4; ++i) v = (v << 8) | sd_next();
  return v;
}

/* Data token followed by a payload and its big-endian CRC16-CCITT. */
static inline int sd_data(uint8_t *dst, unsigned count) {
  for (unsigned n = 0; n < 4096; ++n) {
    unsigned token = sd_next();
    if (token == 255) continue;
    if (token != 254) return 1;
    unsigned crc = 0;
    for (unsigned i = 0; i < count; ++i) {
      unsigned b = sd_next();
      dst[i] = (uint8_t)b;
      crc ^= b << 8;
      for (unsigned j = 0; j < 8; ++j) {
        unsigned high = crc & 0x8000;
        crc <<= 1;
        if (high) crc ^= 0x1021;
      }
    }
    unsigned check = sd_next();
    check = (check << 8) | sd_next();
    return (crc & 65535) == check ? 0 : 2;
  }
  return 3;
}

static inline int sd_init(void) {
  if ((tn20_in(0x90) & 0xfc) != 0xa4) return 1;
  sd_wait();
  for (unsigned i = 0; i < 12; ++i) sd_release();
  unsigned n;
  for (n = 0; n < 10; ++n) if (sd_cmd(0) == 1) break;
  if (n == 10) return 2;
  if (sd_cmd(8) != 1 || sd_response() != 0x1aa) return 3;
  for (n = 0; n < 2048; ++n) {
    if (sd_cmd(55) > 1) return 4;
    unsigned r = sd_cmd(41);
    if (r == 0) break;
    if (r != 1) return 5;
  }
  if (n == 2048) return 6;
  if (sd_cmd(58) != 0 || (sd_response() >> 30) != 3) return 7;
  return 0;
}

static inline int sd_read_block(uint32_t lba, uint8_t *dst) {
  for (unsigned i = 0; i < 4; ++i) {
    tn20_out((uint16_t)(0x92 + i), (uint8_t)lba);
    lba >>= 8;
  }
  int rc = sd_cmd(17) == 0 ? sd_data(dst, 512) : 4;
  sd_release();
  return rc;
}
#endif
