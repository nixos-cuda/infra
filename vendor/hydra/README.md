# Hydra

| Path | What it does |
| --- | --- |
| `patches/` | Fixes not upstream yet |

## Our patches

`overlay.nix` applies these with `overrideAttrs`. Neither touches
`Cargo.lock`, so the packages' `cargoHash` stays valid.

- `0001-hydra-builder-make-drv-available-to-pre-build-hook.patch` --
  `hydra-builder` only imports the closure of the *resolved* derivation's
  inputs, so the unresolved drv path Nix hands to `pre-build-hook` is not a
  valid store path on the agent. `nix-required-mounts` reads that path with
  `nix derivation show` to decide which devices to bind into the sandbox, so
  without this our CUDA steps build with no GPU. This is the `hydra-builder`
  counterpart of the `copyClosureTo` patch the C++ queue runner needed.
  Cf. [NixOS/nix#9272](https://github.com/NixOS/nix/issues/9272) and
  [NixOS/hydra#1565](https://github.com/NixOS/hydra/pull/1565); needs
  reshaping as an opt-in setting before it is upstreamable, since as written
  it makes every build fetch the whole derivation graph.

- `0002-queue-runner-skip-unparseable-drvpath.patch` --
  `get_not_finished_builds` parsed every row's `drvPath` and collected the
  batch into one `Result`, so a single unparseable row failed the whole query:
  the queue monitor read *no* builds and nothing was scheduled at all, with
  only an ERROR line per retry to say why. We hit this right after the
  migration, from 33 pre-migration builds whose `drvPath` was stored without
  the `/nix/store/` prefix (the Perl and C++ code treat the column as an opaque
  string, so they never minded). Those rows were normalised with
  `UPDATE builds SET drvpath = '/nix/store/' || drvpath WHERE drvpath NOT LIKE
  '/nix/store/%'`, but the fragility is worth removing.

Both patch `NixOS/hydra`, not nixpkgs, so they need their own upstream PRs.

**They are pinned to a Hydra `src` rev by nothing but luck.** `nixpkgs-hydra`
currently builds Hydra `0-unstable-2026-10-04`
(`588f42497842e9c0172067c8156f8d1b1ea691ff`), which is what they were last
rebased onto. When upstream bumps Hydra, `patch -p1` may stop applying -- at build
time, on whoever runs `nix flake update`. Re-check them on every bump of this
input.

## Dropping this

Once the patches are either upstreamed or no longer needed:

1. delete this directory,
2. remove `overlays.hydra` from `flake.nix`
2. drop the `inputs.self.overlays.hydra` overlay from `hosts/config/htz1-01/hydra/default.nix`
   and `modules/common/hydra-builder.nix`.
