-- Define the winsize structure
structure WinSize where
  ws_row : UInt16
  ws_col : UInt16
  ws_xpixel : UInt16
  ws_ypixel : UInt16
  deriving Repr

-- TIOCGWINSZ constant (0x5413 on most Linux systems, 0x40087468 on macOS)
-- You may need to adjust this based on your system
@[extern "lean_get_tiocgwinsz"]
opaque getTIOCGWINSZ : Unit → UInt32

-- Wrapper for ioctl system call
@[extern "lean_get_terminal_size"]
opaque getTerminalSize : Unit → IO WinSize
