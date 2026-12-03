{
  lib,
  rustPlatform,
  clippy,
  aws-lc,
  pkg-config,
}:
rustPlatform.buildRustPackage {
  name = "helpers";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./Cargo.toml
      ./Cargo.lock
      ./src
    ];
  };

  cargoLock.lockFile = ./Cargo.lock;

  buildInputs = [ aws-lc ];
  nativeBuildInputs = [ pkg-config ];
  nativeCheckInputs = [ clippy ];
  preCheck = ''
    echo "Running clippy..."
    cargo clippy -- -Dwarnings
  '';

  meta.mainProgram = "helpers";
}
