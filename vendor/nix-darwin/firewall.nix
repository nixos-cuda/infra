{ config, lib, ... }:
let
  cfg = config.networking.applicationFirewall;

  socketfilterfwApp =
    action: pkgOrPath:
    let
      path = (if lib.isString pkgOrPath then pkgOrPath else lib.getExe pkgOrPath);
    in
    lib.concatStringsSep " " [
      "/usr/libexec/ApplicationFirewall/socketfilterfw"
      "--add"
      path
      "--${action}"
      path
    ];
in
{
  options.networking.applicationFirewall = {
    allowApps = lib.mkOption {
      type = lib.types.listOf (
        lib.types.oneOf [
          lib.types.path
          lib.types.package
        ]
      );
      default = [ ];
      example = lib.literalExpression ''[ "/usr/libexec/sshd-session" pkgs.nginx ]'';
      description = ''
        List of binaries and packages that are allowed to accept incoming connections.
      '';
    };

    blockApps = lib.mkOption {
      type = lib.types.listOf (
        lib.types.oneOf [
          lib.types.path
          lib.types.package
        ]
      );
      default = [ ];
      example = lib.literalExpression "[ pkgs.php ]";
      description = ''
        List of binaries and packages that are not allowed to accept incoming connections.
      '';
    };
  };

  config = {
    system.activationScripts.networking.text = ''
      ${lib.concatMapStringsSep "\n" (socketfilterfwApp "unblock") cfg.allowApps}
      ${lib.concatMapStringsSep "\n" (socketfilterfwApp "block") cfg.blockApps}
    '';
  };
}
