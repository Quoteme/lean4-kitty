#include <lean/lean.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <termios.h>
#include <unistd.h>
#include <zlib.h>

// Existing functions
uint32_t lean_get_tiocgwinsz(b_lean_obj_arg unit) { return TIOCGWINSZ; }

lean_obj_res lean_get_terminal_size(b_lean_obj_arg unit, lean_obj_arg world) {
  struct winsize sz;

  if (ioctl(STDOUT_FILENO, TIOCGWINSZ, &sz) == -1) {
    sz.ws_row = 0;
    sz.ws_col = 0;
    sz.ws_xpixel = 0;
    sz.ws_ypixel = 0;
  }

  lean_object *result = lean_alloc_ctor(0, 0, 8);
  lean_ctor_set_uint16(result, 0, sz.ws_row);
  lean_ctor_set_uint16(result, 2, sz.ws_col);
  lean_ctor_set_uint16(result, 4, sz.ws_xpixel);
  lean_ctor_set_uint16(result, 6, sz.ws_ypixel);

  return lean_io_result_mk_ok(result);
}

// Load PNG file into memory
lean_obj_res lean_load_png_file(b_lean_obj_arg filepath, lean_obj_arg world) {
  const char *path = lean_string_cstr(filepath);
  FILE *file = fopen(path, "rb");

  if (!file) {
    return lean_io_result_mk_error(
        lean_mk_io_user_error(lean_mk_string("Failed to open PNG file")));
  }

  // Get file size
  fseek(file, 0, SEEK_END);
  long file_size = ftell(file);
  fseek(file, 0, SEEK_SET);

  if (file_size <= 0) {
    fclose(file);
    return lean_io_result_mk_error(
        lean_mk_io_user_error(lean_mk_string("Invalid file size")));
  }

  // Allocate buffer and read file
  uint8_t *buffer = (uint8_t *)malloc(file_size);
  if (!buffer) {
    fclose(file);
    return lean_io_result_mk_error(
        lean_mk_io_user_error(lean_mk_string("Memory allocation failed")));
  }

  size_t bytes_read = fread(buffer, 1, file_size, file);
  fclose(file);

  if (bytes_read != (size_t)file_size) {
    free(buffer);
    return lean_io_result_mk_error(
        lean_mk_io_user_error(lean_mk_string("Failed to read file")));
  }

  // Read PNG dimensions from header (simplified - assumes valid PNG)
  uint32_t width = 0, height = 0;
  if (file_size > 24 && buffer[0] == 0x89 && buffer[1] == 'P' &&
      buffer[2] == 'N' && buffer[3] == 'G') {
    // PNG width and height are at bytes 16-23 in big-endian
    width = (buffer[16] << 24) | (buffer[17] << 16) | (buffer[18] << 8) |
            buffer[19];
    height = (buffer[20] << 24) | (buffer[21] << 16) | (buffer[22] << 8) |
             buffer[23];
  }

  // Create Lean ByteArray
  lean_object *byte_array = lean_alloc_sarray(1, 0, file_size);
  memcpy(lean_sarray_cptr(byte_array), buffer, file_size);
  free(buffer);

  // Create ImageData structure (3 fields: ByteArray, width, height)
  lean_object *result = lean_alloc_ctor(0, 1, 8);
  lean_ctor_set(result, 0, byte_array);
  lean_ctor_set_uint32(result, sizeof(void *), width);
  lean_ctor_set_uint32(result, sizeof(void *) + 4, height);

  return lean_io_result_mk_ok(result);
}

// Compress data using zlib
lean_obj_res lean_compress_data(b_lean_obj_arg data, lean_obj_arg world) {
  size_t input_size = lean_sarray_size(data);
  const uint8_t *input_data = (const uint8_t *)lean_sarray_cptr(data);

  // Allocate output buffer (worst case: slightly larger than input)
  uLongf output_size = compressBound(input_size);
  uint8_t *output_buffer = (uint8_t *)malloc(output_size);

  if (!output_buffer) {
    return lean_io_result_mk_error(
        lean_mk_io_user_error(lean_mk_string("Memory allocation failed")));
  }

  // Compress data
  int result = compress2(output_buffer, &output_size, input_data, input_size,
                         Z_BEST_COMPRESSION);

  if (result != Z_OK) {
    free(output_buffer);
    return lean_io_result_mk_error(
        lean_mk_io_user_error(lean_mk_string("Compression failed")));
  }

  // Create Lean ByteArray with compressed data
  lean_object *compressed = lean_alloc_sarray(1, 0, output_size);
  memcpy(lean_sarray_cptr(compressed), output_buffer, output_size);
  free(output_buffer);

  return lean_io_result_mk_ok(compressed);
}

// Base64 encoding table
static const char base64_table[] =
    "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

// Base64 encode data
lean_obj_res lean_base64_encode(b_lean_obj_arg data) {
  size_t input_size = lean_sarray_size(data);
  const uint8_t *input = (const uint8_t *)lean_sarray_cptr(data);

  // Calculate output size
  size_t output_size = 4 * ((input_size + 2) / 3);
  char *output = (char *)malloc(output_size + 1);

  if (!output) {
    return lean_mk_string("");
  }

  size_t i, j;
  for (i = 0, j = 0; i < input_size;) {
    uint32_t octet_a = i < input_size ? input[i++] : 0;
    uint32_t octet_b = i < input_size ? input[i++] : 0;
    uint32_t octet_c = i < input_size ? input[i++] : 0;
    uint32_t triple = (octet_a << 16) + (octet_b << 8) + octet_c;

    output[j++] = base64_table[(triple >> 18) & 0x3F];
    output[j++] = base64_table[(triple >> 12) & 0x3F];
    output[j++] = base64_table[(triple >> 6) & 0x3F];
    output[j++] = base64_table[triple & 0x3F];
  }

  // Add padding
  size_t padding = (3 - (input_size % 3)) % 3;
  for (i = 0; i < padding; i++) {
    output[output_size - 1 - i] = '=';
  }

  output[output_size] = '\0';
  lean_object *result = lean_mk_string(output);
  free(output);

  return result;
}

// Get cursor position using ANSI escape sequences
lean_obj_res lean_get_cursor_position(b_lean_obj_arg unit, lean_obj_arg world) {
  struct termios old_tio, new_tio;

  // Save current terminal settings
  tcgetattr(STDIN_FILENO, &old_tio);
  new_tio = old_tio;

  // Disable canonical mode and echo
  new_tio.c_lflag &= ~(ICANON | ECHO);
  tcsetattr(STDIN_FILENO, TCSANOW, &new_tio);

  // Query cursor position
  printf("\033[6n");
  fflush(stdout);

  // Read response: ESC [ row ; col R
  char buf[32];
  int i = 0;
  while (i < 31) {
    if (read(STDIN_FILENO, &buf[i], 1) != 1)
      break;
    if (buf[i] == 'R')
      break;
    i++;
  }
  buf[i] = '\0';

  // Restore terminal settings
  tcsetattr(STDIN_FILENO, TCSANOW, &old_tio);

  // Parse response
  uint32_t row = 0, col = 0;
  if (i >= 2 && buf[0] == '\033' && buf[1] == '[') {
    sscanf(buf + 2, "%u;%u", &row, &col);
  }

  // Create CursorPosition structure (2 UInt32 fields)
  lean_object *result = lean_alloc_ctor(0, 0, 8);
  lean_ctor_set_uint32(result, 0, row);
  lean_ctor_set_uint32(result, 4, col);

  return lean_io_result_mk_ok(result);
}
