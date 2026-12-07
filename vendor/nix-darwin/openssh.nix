{
  config,
  lib,
  ...
}:
let
  cfg = config.services.openssh;
  allowAllUsers = cfg.allowUsers == "all";
in
{
  options = {
    services.openssh = {
      allowUsers = lib.mkOption {
        type = lib.types.nullOr (
          lib.types.either (lib.types.enum [ "all" ]) (lib.types.listOf lib.types.str)
        );
        default = null;
        description = ''
          List of users to allow SSH access for or "all" to allow access for
          all users.

          Note that this option only manipulates users that are given SSH
          access directly. macOS also supports giving such access to groups,
          and by default allows access to "Administrators" group (UNIX name
          `admin`).

          Defaults to `null` that lets the system manage this setting.

          `"all"` matches the default macOS behaviour when Remote Login is
          enabled.
        '';
      };
    };
  };

  config = {
    # Rename com.apple.access_ssh group to com.apple.access_ssh-disabled to allow all users
    # and back to allow only a limited list of users.
    system.activationScripts.groups.text = lib.mkIf (cfg.allowUsers != null) (
      let
        groupName = "com.apple.access_ssh";
        fromGroup = rec {
          name = if allowAllUsers then groupName else groupName + "-disabled";
          path = lib.escapeShellArg "/Groups/${name}";
        };
        toGroup = rec {
          name = if allowAllUsers then groupName + "-disabled" else groupName;
          path = lib.escapeShellArg "/Groups/${name}";
        };
      in
      lib.mkBefore ''
        if ! dscl . -read ${toGroup.path} PrimaryGroupID 2> /dev/null; then
          echo "${if allowAllUsers then "enabling" else "disabling"} SSH access for all users" >&2
          # SSH access must be enabled for all users, check the back up group
          if ! dscl . -read ${fromGroup.path} PrimaryGroupID 2> /dev/null; then
            echo "neither ${toGroup.name} nor ${fromGroup.name} group found, don't know what to do" >&2
            exit 1
          fi
          if dscl . -read ${toGroup.path} > /dev/null 2> /dev/null; then
            echo "deleting stub ${toGroup.name} group" >&2
            dscl . -delete ${toGroup.path}
          fi
          dscl . -change ${fromGroup.path} RecordName ${fromGroup.name} ${toGroup.name}
        fi
      ''
    );

    users = lib.mkIf (cfg.allowUsers != null && !allowAllUsers) {
      groups."com.apple.access_ssh" = {
        gid = 399;
        members = cfg.allowUsers;
      };
      knownGroups = [ "com.apple.access_ssh" ];
    };
  };
}
