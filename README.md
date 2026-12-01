# NixOS-CUDA CI/CD

[NixOS-CUDA](https://hydra.nixos-cuda.org) CI/CD Infrastructure, including NixOS configurations for Hydra and the builders.
This is not an official NixOS project.

## Scope

The purpose of this system is to advance maintainability of hardware-accelerated (specifically CUDA) software in Nixpkgs.
Sustainable maintenance and development of Nixpkgs CUDA requires both a comprehensive test suite run on-schedule, for retroactive detection,
and a lighter on-push test-suite for early notification of contributors and the prevention of regressions from being merged.

We aim to detect and distinguish between:
- build failures;
- breakages of basic functionality, like the loading of shared libraries by downstream applications in their GPU branches;
- architecture-specific errors;
- errors in collective communication libraries;
- regressions in performance and closure sizes.

## Hosts

Accounts of currently available hardware and access.

<!--begin hosts table-->
| Hostname | Purpose                                                             | IP                                        | system         | GPU                | GPU architecture |
|----------|---------------------------------------------------------------------|-------------------------------------------|----------------|--------------------|------------------|
| htz1-01  | Hydra + binary cache + Grafana                                      | `htz1-01.nixos-cuda.org` - 37.27.129.22   | x86_64-linux   | -                  | -                |
| htz1-02  | CPU builder (AMD EPYC 9454P)                                        | `htz1-02.nixos-cuda.org` - 95.216.20.88   | x86_64-linux   | -                  | -                |
| htz1-03  | GPU builder                                                         | `htz1-03.nixos-cuda.org` - 144.76.101.55  | x86_64-linux   | RTX 4000 ada (SFF) | Ada Lovelace     |
| htz1-04  | GPU builder                                                         | `htz1-04.nixos-cuda.org` - 95.216.72.164  | x86_64-linux   | GeForce GTX 1080   | Pascal           |
| ttn1-01  | CPU builder                                                         | `ttn1-01.nixos-cuda.org`                  | aarch64-darwin | -                  | -                |
| ttn1-02  | CPU builder                                                         | `ttn1-02.nixos-cuda.org`                  | aarch64-darwin | -                  | -                |
| ttn1-03  | CPU builder                                                         | `ttn1-03.nixos-cuda.org`                  | aarch64-darwin | -                  | -                |
| oxi1-01  | CPU builder (provided by [Oxide computers](https://oxide.computer)) | `oxi1-01.nixos-cuda.org` - 45.154.216.84  | x86_64-linux   | -                  | -                |
| oxi1-02  | CPU builder (provided by [Oxide computers](https://oxide.computer)) | `oxi1-02.nixos-cuda.org` - 45.154.216.166 | x86_64-linux   | -                  | -                |
| brv1-01  | CPU builder (provided by [NVIDIA](https://www.nvidia.com))          | `brv1-01.nixos-cuda.org` - 54.235.229.247 | x86_64-linux   | -                  | -                |
| brv1-02  | CPU builder (provided by [NVIDIA](https://www.nvidia.com))          | `brv1-02.nixos-cuda.org` - 3.88.168.65    | x86_64-linux   | -                  | -                |
| brv1-03  | CPU builder (provided by [NVIDIA](https://www.nvidia.com))          | `brv1-03.nixos-cuda.org` - 98.84.33.137   | x86_64-linux   | -                  | -                |
| brv1-04  | CPU builder (provided by [NVIDIA](https://www.nvidia.com))          | `brv1-04.nixos-cuda.org` - 44.192.102.46  | x86_64-linux   | -                  | -                |
| brv1-05  | CPU builder (provided by [NVIDIA](https://www.nvidia.com))          | `brv1-05.nixos-cuda.org` - 3.81.157.120   | aarch64-linux  | -                  | -                |
| brv1-06  | CPU builder (provided by [NVIDIA](https://www.nvidia.com))          | `brv1-06.nixos-cuda.org` - 54.210.202.168 | aarch64-linux  | -                  | -                |
| brv1-07  | CPU builder (provided by [NVIDIA](https://www.nvidia.com))          | `brv1-07.nixos-cuda.org` - 184.72.199.142 | aarch64-linux  | -                  | -                |
| brv1-08  | CPU builder (provided by [NVIDIA](https://www.nvidia.com))          | `brv1-08.nixos-cuda.org` - 3.89.64.43     | aarch64-linux  | -                  | -                |
<!--end hosts table-->

`hydra.nixos-cuda.org`, `cache.nixos-cuda.org` and `grafana.nixos-cuda.org` are CNAMEs pointing to `htz1-01`.

## [Hydra](https://hydra.nixos-cuda.org) jobsets

We are using [declarative Hydra jobsets](https://hydra.nixos.org/build/320151937/download/1/hydra/plugins/declarative-projects.html).
All jobsets are defined in [a dedicated repository](https://github.com/nixos-cuda/hydra-jobsets).

Here are the jobsets currently running on Hydra.

- `cuda-packages-[un]stable`: builds `nixpkgs`'s [`release-cuda.nix`](https://github.com/NixOS/nixpkgs/blob/master/pkgs/top-level/release-cuda.nix) jobset.
- `cuda-gpu-tests-[un]stable`: runs the nixpkgs GPU tests on builders with `cuda` capability.

Learn more [here](https://github.com/nixos-cuda/hydra-jobsets?tab=readme-ov-file#nixos-cuda-hydra-jobsets).

## [Binary cache](https://cache.nixos-cuda.org)

Hydra's binary cache is exposed for development purposes.
For a compliant way to consume CUDA with Nix refer to [NVIDIA](https://developer.nvidia.com/blog/developers-can-now-get-cuda-directly-from-their-favorite-third-party-platforms).
The substituter is currently backed by [harmonia](https://github.com/nix-community/harmonia).

```nix
{
  nix.settings.substituters = [
    "https://cache.nixos-cuda.org"
  ];

  nix.settings.trusted-public-keys = [
    "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
  ];
}
```

## ROADMAP

- [ ] Hardware monitoring
    - [x] Set up Grafana -> https://grafana.nixos-cuda.org
    - [x] Monitor basic hardware metrics
    - [ ] Monitor GPU metrics
        - [ ] Set-up `collectd` + Prometheus on the GPU nodes
            - https://grafana.com/grafana/dashboards/1500-cuda-gpu/
            - https://search.nixos.org/options?channel=unstable&show=services.collectd.enable&query=services.collectd
        - [ ] Add the [`cuda-gpu` dashboard](https://grafana.com/grafana/dashboards/1500-cuda-gpu/)
    - [ ] Harmonia binary cache monitoring in Grafana\
        When we'll update to `nixos-26.05`, [Harmonia will be at version `>=0.3.0`](https://github.com/NixOS/nixpkgs/pull/488515).\
        It ships the ability to monitor metrics from Grafana:
        - https://github.com/nix-community/harmonia?tab=readme-ov-file#grafana-dashboard
        - Full changelog: https://github.com/nix-community/harmonia/releases/tag/harmonia-v3.0.0
- [ ] Coverage
    - [ ] Remove hard-coded attribute lists: cf. "Collect `gpuCheck`s by following `recurseIntoAttrs`" in "MVE"; same for packages.
    - [ ] Data-Center Hardware and Multi-GPU set-ups
      - [ ] Probably requires ephemeral builders due to cost.
      - [ ] Currently no multi-GPU/collective communications test-suites available in Nixpkgs.
    - [ ] Jetson (tentatively, based on owned hardware and colocation)
- [ ] Efficiency:
    - [ ] `harmonia` → `snix-narbridge`;
    - [ ] virtiofsd flat stores → snix virtiofs; in particular, we should hope to eliminate the inefficient Nix substitution;
    - [ ] Ephemeral Builders:
        - [ ] Make NixOS work on Azure (under pain limits).
        - [ ] Basic functionality: on-demand deployment and automatic deallocation of remote builders; the hooking up the builders to Hydra.
        - [ ] IO costs: synchronizing the closures is likely to be the bottleneck. Cf. the snix virtio story.
- [ ] Isolation and Access Control:
    - [ ] [Serge] Move remote builders, Hydra, and web services to microvms with isolated stores.
    - [ ] Prevent unaudited SSH access to hypervisors and to Hydra (currently Gaetan and Serge in authorized keys).
    - [ ] Pull-based Deployment.
- [x] Mimimal Viable Example:
    - [x] [third parties via Jonas] Initial funding for GPU hardware.
    - [x] [Jonas] GitHub organization, domain names, web page.
    - [x] [Gaetan] Set up NixOS and Hydra.
    - [x] [Gaetan] ZFS Nix store on `ada`, `pascal`.
    - [x] [Gaetan] Set up `sops-nix` for managing the secrets.
    - [x] [Gaetan] Hydra.
        - [x] [Gaetan] Back up the Hydra configuration (DB?, jobsets?).
        - [x] [Gaetan] Move Hydra to `ada` (more storage available).
        - [x] [Serge] Figure out how Hydra inputs work.
        - [x] Open PR for cuda-gpu-tests jobset (currently the input points at Gaetan's branch)
            -> https://github.com/NixOS/nixpkgs/pull/454251
        - [x] Collect `gpuCheck`s by following `recurseIntoAttrs` and `passthru.tests` (currently using a hard-coded list).
            -> https://github.com/nixos-cuda/hydra-jobsets/pull/2
        - [x] Declarative jobsets (currently configured via web UI).
            -> https://github.com/nixos-cuda/hydra-jobsets/pull/4
    - [x] [Gaetan] Expose binary cache
