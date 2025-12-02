inductive Horizontal where
  | Left
  | Center
  | Right

instance : Inhabited Horizontal where
  default := .Left
instance : Coe Horizontal Nat where
  coe 
    | .Left   => 0
    | .Center => 1
    | .Right  => 2
  

inductive Vertical where
  | Top
  | Middle
  | Bottom

instance : Inhabited Vertical where
  default := .Top
instance : Coe Vertical Nat where
  coe 
    | .Top    => 0
    | .Middle => 1
    | .Bottom => 2
