/* One bounded AT probe over COM2. Use only with a ready, idle AT peer.
 * COM1 remains the loader console. No credentials or configuration commands. */
#include "tn20.h"

enum { DATA = 0x2f8, IER, FCR, LCR, MCR, LSR, MSR, SCR };

static int wait_status(uint8_t mask) {
  for (unsigned i = 0; i < 20000; ++i) {
    uint8_t status = tn20_in(LSR);
    if (status & 0x1e) return 0;
    if (status & mask) return 1;
  }
  return 0;
}

static int probe(void) {
  const char *command = "AT\r\n";
  const char *ok = "\r\nOK\r\n";
  unsigned matched = 0;
  tn20_out(LCR, 0x83);
  tn20_out(DATA, 15);
  tn20_out(IER, 0);
  tn20_out(LCR, 3);
  tn20_out(IER, 0);
  tn20_out(MCR, 0);
  tn20_out(FCR, 7);
  while (*command) {
    if (!wait_status(0x20)) return 0;
    tn20_out(DATA, *command++);
  }
  for (unsigned i = 0; i < 128; ++i) {
    if (!wait_status(1)) return 0;
    uint8_t c = tn20_in(DATA);
    if (c == ok[matched]) {
      if (!ok[++matched]) return 1;
    } else {
      matched = c == '\r';
    }
  }
  return 0;
}

int main(void) {
  uint8_t saved = tn20_in(SCR);
  tn20_out(SCR, 0x5a);
  uint8_t check = tn20_in(SCR);
  tn20_out(SCR, saved);
  if (check != 0x5a) {
    tn20_puts("COM2 absent\r\n");
    return 1;
  }
  int ok = probe();
  tn20_puts(ok ? "COM2 AT OK\r\n" : "COM2 no OK\r\n");
  return !ok;
}
