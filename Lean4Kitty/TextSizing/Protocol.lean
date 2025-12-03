import Lean4Kitty.TextSizing.Alignment
import Lean4Kitty.Utils.KeyCodes

structure Protocol where
  size : { n : Nat // 0 < n ∧ n ≤ 7 }
  width: { n : Nat // 0 ≤ n ∧ n ≤ 7 }
  numerator: { n : Nat // 0 ≤ n ∧ n ≤ 15 }
  denominator: { n : Nat // 0 ≤ n ∧ n ≤ 15 }
  vertical: Vertical
  horizontal: Horizontal

  fraction : Prop := numerator ≠ ⟨0, by decide⟩ 
    → denominator ≠ ⟨0, by decide⟩

instance : Inhabited Protocol where
  default := {
    size := ⟨1, by decide⟩,
    width := ⟨0, by decide⟩,
    numerator := ⟨0, by decide⟩,
    denominator := ⟨0, by decide⟩,
    vertical := .Top,
    horizontal := .Left
  }


def Protocol.prefix (p : Protocol) : String 
  := ESC ++ "]66;"
  ++ s!"s={p.size}:"
  ++ s!"w={p.width}:"
  ++ s!"n={p.numerator}:"
  ++ s!"d={p.denominator}:"
  ++ s!"v={(p.vertical : Nat)}:"
  ++ s!"h={(p.horizontal : Nat)};"

def Protocol.postfix (p : Protocol) : String := BELL

def Protocol.wrap (p: Protocol) (s: String) : String :=
  p.prefix ++ s ++ p.postfix

