final: prev:
let
  withPatches =
    package: patches:
    package.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ patches;
    });
in
{
  hydra-builder = withPatches prev.hydra-builder [
    ./patches/0001-hydra-builder-make-drv-available-to-pre-build-hook.patch
  ];

  hydra-queue-runner = withPatches prev.hydra-queue-runner [
    ./patches/0002-queue-runner-skip-unparseable-drvpath.patch
  ];
}
