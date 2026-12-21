{
  inputs,
  lib,
  gnused,
  writeScriptBin,
  runCommand,
  ssh-to-age,
}:
let
  defs = inputs.self.hosts;
  hostKeys =
    runCommand "host-keys.yaml"
      {
        __structuredAttrs = true;
        buildInputs = [ ssh-to-age ];
        keys = lib.mapAttrs (_: def: def.publicKey) defs;
      }
      ''
        set -euo pipefail
        for i in $(printf '%s\n' "''${!keys[@]}" | sort); do
          echo "host name: $i" >&2
          echo "host key: ''${keys[$i]}" >&2
          echo "  #   ''${keys[$i]}"
          echo "  - &$i $(ssh-to-age <<<"''${keys[$i]}")"
        done > $out
      '';
  hostList = lib.concatMapStringsSep "" (name: "      - *${name}\n") (lib.attrNames defs);
in
writeScriptBin "update-sops-yaml.sed" ''
  #!${lib.getExe gnused} -nf
  # Print all lines
  p
  # When encounter the start line
  /^  ## begin host keys$/ {
    # It will already be printed
    # Append contents of the generated doc file
    r ${hostKeys}
    # Set a label for iteration
    :0
    # Until we find the end line
    /^  ## end host keys$/! {
      # Advance to the next lien
      n
      # Jump to the label
      b0
    }
    # Print the end line
    p
  }
  # We consumed all lines between start and end lines
  # When encounter the start line
  /^      ## begin host list$/ {
    # It will already be printed
    # Append contents of the generated doc file
    r ${lib.toFile "host-list.yaml" hostList}
    # Set a label for iteration
    :1
    # Until we find the end line
    /^      ## end host list$/! {
      # Advance to the next lien
      n
      # Jump to the label
      b1
    }
    # Print the end line
    p
  }
  # We consumed all lines between start and end lines
''
