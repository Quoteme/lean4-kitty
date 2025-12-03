import Lake
open Lake DSL

package «lean4-kitty» where
  version := v!"0.1.0"

require batteries from git "https://github.com/leanprover-community/batteries" @ "main"


module_facet base64_ffi mod : System.FilePath := do
  -- This condition ensures the C file is only included when building the Base64 module.
  guard (mod.name == `Lean4Kitty.Utils.Base64)
    -- Return the path to the C source file (assuming it's at 'Lean4Kitty/Utils/base64.c')
    let path := (← getRootPackage).dir / "Lean4Kitty" / "Utils" / "base64.c"
    return .pure path

@[default_target]
lean_lib «Lean4Kitty»

@[default_target]
lean_exe «lean4-kitty» where
  root := `Main
  moreLinkArgs := #["-lterminal_size", "-lbase64", "-lssl", "-lcrypto", "-lz", "-L.lake/build/lib"]
  nativeFacets := fun shouldExport => #[Module.nativeFacet `base64_ffi shouldExport]
  

target terminal_size.o pkg : System.FilePath := do
  let oFile := pkg.buildDir / "lib" / "terminal_size.o"
  let srcPath := pkg.dir / "Lean4Kitty" / "Graphics" / "terminal_size.c"
  let srcJob ← inputTextFile srcPath
  let flags := #["-I", (← getLeanIncludeDir).toString, "-fPIC"]
  buildO oFile srcJob flags

extern_lib libterminal_size pkg := do
  let name := nameToStaticLib "terminal_size"
  let terminal_size_o ← fetch <| pkg.target ``terminal_size.o
  buildStaticLib (pkg.staticLibDir / name) #[terminal_size_o]

target base64.o pkg : System.FilePath := do
  let oFile := pkg.buildDir / "lib" / "base64.o"
  let srcPath := pkg.dir / "Lean4Kitty" / "Utils" / "base64.c"
  let srcJob ← inputTextFile srcPath
  let flags := #["-I", (← getLeanIncludeDir).toString, "-fPIC"]
  buildO oFile srcJob flags

extern_lib libbase64 pkg := do
  let name := nameToStaticLib "base64"
  let base64_o ← fetch <| pkg.target ``base64.o
  buildStaticLib (pkg.staticLibDir / name) #[base64_o]

script compdb do
  let leancInclude ← getLeanIncludeDir
  let projectDir ← IO.currentDir
  
  let entry1 := Lean.Json.mkObj [
    ("directory", Lean.Json.str projectDir.toString),
    ("command", Lean.Json.str s!"cc -c -o .lake/build/lib/terminal_size.o Lean4Kitty/Graphics/terminal_size.c -I{leancInclude} -fPIC"),
    ("file", Lean.Json.str "Lean4Kitty/Graphics/terminal_size.c")
  ]
  
  let entry2 := Lean.Json.mkObj [
    ("directory", Lean.Json.str projectDir.toString),
    ("command", Lean.Json.str s!"cc -c -o .lake/build/lib/base64.o c/Base64.c -I{leancInclude} -fPIC"),
    ("file", Lean.Json.str "c/Base64.c")
  ]
  
  let json := Lean.Json.arr #[entry1, entry2]
  let jsonStr := Lean.Json.pretty json
  
  IO.FS.writeFile "compile_commands.json" jsonStr
  return 0
