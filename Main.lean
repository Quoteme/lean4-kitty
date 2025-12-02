import Lean4Kitty

def p : Protocol := {
    (default : Protocol)
    with
    size := ⟨5, by decide⟩,
  }


def main : IO Unit := do
  IO.print $ p.wrap s!"Hello World!"
  for _ in [1:5] do
    IO.println ""


