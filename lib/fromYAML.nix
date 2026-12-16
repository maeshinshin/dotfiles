pkgs: path:
builtins.fromJSON (
  builtins.readFile (
    pkgs.runCommand "fromYAML.json" { nativeBuildInputs = [ pkgs.yq-go ]; } ''
      yq -o=json '(.. | select(tag == "!pkg")) |= {"__pkg": .}' ${path} > $out
    ''
  )
)
