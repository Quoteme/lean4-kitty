#include <lean/lean.h>
#include <openssl/bio.h>
#include <openssl/buffer.h>
#include <openssl/evp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <unistd.h>
#include <zlib.h>

// Return the TIOCGWINSZ constant
uint32_t lean_get_tiocgwinsz(b_lean_obj_arg unit) { return TIOCGWINSZ; }

// Get terminal size using ioctl
lean_obj_res lean_get_terminal_size(b_lean_obj_arg unit, lean_obj_arg world) {
  struct winsize sz;

  if (ioctl(STDOUT_FILENO, TIOCGWINSZ, &sz) == -1) {
    // Return default values on error
    sz.ws_row = 0;
    sz.ws_col = 0;
    sz.ws_xpixel = 0;
    sz.ws_ypixel = 0;
  }

  // Create Lean structure (WinSize has 4 UInt16 fields)
  lean_object *result = lean_alloc_ctor(0, 0, 8); // 4 fields × 2 bytes each
  lean_ctor_set_uint16(result, 0, sz.ws_row);
  lean_ctor_set_uint16(result, 2, sz.ws_col);
  lean_ctor_set_uint16(result, 4, sz.ws_xpixel);
  lean_ctor_set_uint16(result, 6, sz.ws_ypixel);

  return lean_io_result_mk_ok(result);
}
