// XL33 guest. Send one serial byte to leave the color bars.
#include "tn20.h"

enum { VIDEO = 0x3d0, PIXEL = 0x3d1 };
static const uint8_t bars[8] = {0xff, 0xfc, 0x1f, 0x1c, 0xe3, 0xe0, 0x03, 0x00};

int main(void) {
  if ((tn20_in(VIDEO) & 0xfc) != 0xb0) {
    tn20_puts("Video unavailable\r\n");
    return 1;
  }
  tn20_out(VIDEO, 0);
  tn20_out(VIDEO, 2);
  for (unsigned y = 0; y < 120; ++y) {
    for (unsigned x = 0; x < 160; ++x) {
      unsigned pixel = y < 90 ? bars[x / 20] : ((x >> 3) ^ (y >> 3)) & 1 ? 0xff : 0;
      tn20_out(PIXEL, (uint8_t)pixel);
    }
  }
  if (tn20_in(VIDEO) != 0xb2) {
    tn20_puts("Incomplete frame\r\n");
    return 2;
  }
  tn20_out(VIDEO, 1);
  if (tn20_in(VIDEO) != 0xb3) {
    tn20_puts("Mode switch failed\r\n");
    return 3;
  }
  tn20_puts("RGB332 active. Send one byte for text.\r\n");
  tn20_getc();
  tn20_out(VIDEO, 0);
  if (tn20_in(VIDEO) != 0xb2) return 4;
  tn20_puts("Xilian-32 text mode restored\r\n");
  return 0;
}
