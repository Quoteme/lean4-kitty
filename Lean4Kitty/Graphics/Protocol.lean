-- Kitty Graphics Protocol Implementation for Lean 4
import Lean4Kitty.Utils.KeyCodes
import Batteries.Data.List.Basic
import Base64Lean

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

def displayPNGImage (filePath : System.FilePath) : IO Unit := do
  let absoluePath ← IO.FS.realPath filePath
  let encoded := encode absoluePath.toString.toUTF8
  IO.println s!"{ESC}_Gf=100,t=f,a=T;{encoded}{ESC}\\"

