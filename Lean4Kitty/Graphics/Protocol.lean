-- Kitty Graphics Protocol Implementation for Lean 4
import Lean4Kitty.Utils.KeyCodes
import Batteries.Data.List.Basic

-- Existing structures
structure WinSize where
  ws_row : UInt16
  ws_col : UInt16
  ws_xpixel : UInt16
  ws_ypixel : UInt16
  deriving Repr

structure CursorPosition where
  row : UInt32
  col : UInt32
  deriving Repr

-- PNG image data structure
structure ImageData where
  data : ByteArray
  width : UInt32
  height : UInt32

-- Format for image transmission
inductive ImageFormat where
  | png : ImageFormat        -- format=100
  | rgb : ImageFormat        -- format=24
  | rgba : ImageFormat       -- format=32
  deriving Repr

inductive TransmissionMedium where
  | direct : TransmissionMedium 
  | file : TransmissionMedium 
  | temporaryFile : TransmissionMedium
  | sharedMemory : TransmissionMedium
  deriving Repr

-- Existing FFI functions
@[extern "lean_get_tiocgwinsz"]
opaque getTIOCGWINSZ : Unit → UInt32

@[extern "lean_get_terminal_size"]
opaque getTerminalSize : Unit → IO WinSize

def testSupport := do
  IO.println s!"{ESC}_Gi=31,s=1,v=1,a=q,t=d,f=24;AAAA{ESC}\\{ESC}[c"

def displayPNGImage (filePath : System.FilePath) : IO Unit :=
  IO.println s!"{ESC}_Gf=100,t=f,a=T;%s{ESC}\\\\"

/-- Encode a string to base64 format -/
@[extern "lean_base64_encode"]
opaque encode : String → String

/-- Decode a base64 string. Returns None if decoding fails. -/
@[extern "lean_base64_decode"]
opaque decode : String → Option String
