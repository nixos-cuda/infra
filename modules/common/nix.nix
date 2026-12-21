{
  lib,
  isLinux,
  isDarwin,
  ...
}:
{
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      warn-dirty = false;

      trusted-users = [ "nix" ];

      extra-substituters = [
        "https://cache.flox.dev"
        "https://nix-community.cachix.org"
        "https://cache.nixos-cuda.org"
      ];
      extra-trusted-public-keys = [
        "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      ];
    };

    # Garbage collection
    gc = lib.mkMerge [
      {
        automatic = true;
        options = "--delete-older-than 30d";
      }
      (lib.optionalAttrs isLinux {
        dates = "05:00";
      })
      (lib.optionalAttrs isDarwin {
        interval = [
          {
            Hour = 5;
            Minute = 0;
          }
        ];
      })
    ];
  };
}
