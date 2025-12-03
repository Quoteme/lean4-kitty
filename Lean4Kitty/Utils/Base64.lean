/-- Encode a string to base64 format -/
@[extern "lean_base64_encode"]
opaque encode : String → String

/-- Decode a base64 string. Returns None if decoding fails. -/
@[extern "lean_base64_decode"]
opaque decode : String → Option String


#eval encode "hall"

-- Example usage (can be tested with `#eval`):
-- #eval Lean4Kitty.Base64.encode "Hello, World!"
-- #eval Lean4Kitty.Base64.decode "SGVsbG8sIFdvcmxkIQ=="
