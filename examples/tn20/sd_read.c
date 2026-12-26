/* Verify three reads without printing card contents. */
#include "sd.h"
static uint8_t first[512], temp[512];

static int fail(int code) {
  if (code != 1) sd_release();
  tn20_puts("SD FAIL ");
  tn20_putc("0123456789ABCDEF"[code]);
  tn20_puts("\r\n");
  return 1;
}

int main(void) {
  tn20_puts("SD PROBE\r\n");
  int rc = sd_init();
  if (rc) return fail(rc);
  if (sd_cmd(9) || sd_data(temp, 16) || (temp[0] >> 6) != 1) return fail(8);
  uint32_t units = (((uint32_t)(temp[7] & 63) << 16) |
                    ((uint32_t)temp[8] << 8) | temp[9]) + 1;
  tn20_puts("SDHC/XC MiB=0x");
  for (int shift = 20; shift >= 0; shift -= 4)
    tn20_putc("0123456789ABCDEF"[(units >> (shift + 1)) & 15]);
  tn20_puts("\r\n");
  rc = sd_read_block(0, first);
  if (rc) return fail(8 + rc);
  tn20_puts("LBA0 CRC OK\r\n");
  if (sd_read_block(1, temp)) return fail(13);
  tn20_puts("LBA1 CRC OK\r\n");
  if (sd_read_block(0, temp)) return fail(14);
  for (unsigned i = 0; i < 512; ++i)
    if (first[i] != temp[i]) return fail(15);
  tn20_puts("SD READ PASS\r\n");
  return 0;
}
