{
  lib,
  config,
  pkgs,
  isLinux,
  isDarwin,
  ...
}:
let
  userNames = lib.filter (
    name:
    let
      x = config.nixos-cuda.users.${name};
    in
    (x.hosts == [ ] || lib.elem config.networking.hostName x.hosts)
  ) (lib.attrNames config.nixos-cuda.users);
in
{
  options.nixos-cuda = lib.mkOption {
    type = lib.types.submodule { imports = [ ../../users.nix ]; };
  };
  config = lib.mkMerge [
    (lib.optionalAttrs isLinux {
      security.sudo = {
        enable = true;
        execWheelOnly = true;
        wheelNeedsPassword = false;
      };
      services.openssh.authorizedKeysInHomedir = false;
      services.userborn.enable = true;

      users = {
        mutableUsers = false;

        users = {
          nix = {
            isNormalUser = true;
            group = "nix";
          };
        };
        groups.nix = { };
        groups.users = { };
      };
    })
    (lib.optionalAttrs isDarwin {
      users = {
        users.nix = { };
        knownUsers = userNames;
        groups.nix-wheel = {
          gid = 555;
          members = userNames;
        };
        # Allow SSH access for these users
        groups."com.apple.access_ssh" = {
          gid = 399;
          members = userNames;
        };
        knownGroups = [
          "nix-wheel"
          "com.apple.access_ssh"
        ];
      };

      system.activationScripts.groups.text =
        let
          group = config.users.groups."com.apple.access_ssh";
          dsclGroup = lib.escapeShellArg "/Groups/${group.name}";
        in
        lib.mkBefore ''
          if ! dscl . -read ${dsclGroup} PrimaryGroupID 2> /dev/null; then
            # SSH access must be enabled for all users, check the back up group
            if ! dscl . -read ${dsclGroup}-disabled PrimaryGroupID 2> /dev/null; then
              echo "neither ${group.name} nor ${group.name}-disabled group found, don't know what to do" >&2
              exit 1
            fi
            echo "restoring com.apple.access_ssh group" >&2
            if dscl . -read ${dsclGroup} > /dev/null 2> /dev/null; then
              echo "deleting stub com.apple.access_ssh group" >&2
              dscl . -delete ${dsclGroup}
            fi
            dscl . -change ${dsclGroup}-disabled RecordName ${group.name}-disabled ${group.name}
          fi
        '';

      security.sudo.extraConfig = ''
        %nix-wheel ALL = NOPASSWD: ALL
      '';
    })
    {
      users = {
        users = lib.genAttrs userNames (
          name:
          let
            user = config.nixos-cuda.users.${name};
          in
          {
            openssh.authorizedKeys.keys = user.authorizedKeys;
            inherit (user) uid;
          }
          // lib.optionalAttrs isLinux {
            isNormalUser = true;
            group = "users";
            extraGroups = [ "wheel" ];
          }
          // lib.optionalAttrs isDarwin {
            createHome = true; # default in NixOS, but not in nix-darwin
            home = "/Users/${name}";
            shell = pkgs.zsh;
          }
        );
      };
    }
  ];
}
