import Lean4Kitty
import Lean4Kitty.Graphics.Protocol
import Base64Lean

def p : Protocol := {
    (default : Protocol)
    with
    size := ⟨5, by decide⟩,
  }


def main : IO Unit := do
  /- let size ← getTerminalSize () -/
  /- IO.println s!"number of rows: {size.ws_row}, number of columns: {size.ws_col}, screen width: {size.ws_xpixel}, screen height: {size.ws_ypixel}" -/
  /- IO.print $ p.wrap s!"Hello World!" -/
  /- for _ in [1:5] do -/
  /-   IO.println "" -/
  let file := ⟨"./assets/example.png"⟩ 
  displayPNGImage file
