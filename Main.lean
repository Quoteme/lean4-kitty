import Lean4Kitty
import Lean4Kitty.Graphics.Protocol
import Lean4Kitty.Utils.Base64

def p : Protocol := {
    (default : Protocol)
    with
    size := ⟨5, by decide⟩,
  }


def main : IO Unit := do
  let size ← getTerminalSize ()
  IO.println s!"number of rows: {size.ws_row}, number of columns: {size.ws_col}, screen width: {size.ws_xpixel}, screen height: {size.ws_ypixel}"
  IO.print $ p.wrap s!"Hello World!"
  for _ in [1:5] do
    IO.println ""
  let encoded := Lean4Kitty.Base64.encode "Hello!"
  IO.println encoded
  testSupport
  /- displayPNGImage ("assets/screenshot.png" : System.FilePath) -/

