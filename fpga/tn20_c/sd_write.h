/* Optional single-sector SPI writer. Caller must check partition and ownership. */
#ifndef XILIAN32_SD_WRITE_H
#define XILIAN32_SD_WRITE_H
#include "sd.h"

static inline void sd_tx(uint8_t b) {
  tn20_out(0x96, b);
  sd_wait();
}

static inline int sd_write_block(uint32_t lba, const uint8_t *src) {
  if (!lba || tn20_in(0x97) != 0xc7) return 1;
  sd_release();
  for (unsigned i = 0; i < 4; ++i) {
    tn20_out((uint16_t)(0x92 + i), (uint8_t)lba);
    lba >>= 8;
  }
  tn20_out(0x97, 0xa5);
  tn20_out(0x90, 24);
  sd_wait();
  unsigned r = 255;
  for (unsigned n = 0; n < 16 && r >= 128; ++n) r = sd_next();
  if (r) { sd_release(); return 2; }
  sd_next();
  sd_tx(0xfe);
  unsigned crc = 0;
  for (unsigned i = 0; i < 512; ++i) {
    sd_tx(src[i]);
    crc ^= (unsigned)src[i] << 8;
    for (unsigned j = 0; j < 8; ++j)
      crc = (crc << 1) ^ ((crc & 0x8000) ? 0x1021 : 0);
  }
  sd_tx((uint8_t)(crc >> 8));
  sd_tx((uint8_t)crc);
  r = 255;
  for (unsigned n = 0; n < 16 && r == 255; ++n) r = sd_next();
  unsigned ready = 0;
  for (unsigned n = 0; n < 32768 && !ready; ++n) ready = sd_next() == 255;
  sd_release();
  if (!ready || (r & 31) != 5) return 3;
  int failed = sd_cmd(13) != 0 || sd_next() != 0;
  sd_release();
  return failed ? 4 : 0;
}
#endif
