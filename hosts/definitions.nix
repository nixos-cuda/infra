let
  byOxide = "(provided by [Oxide computers](https://oxide.computer))";
  ifdFeature = "hydra-eval-ifd";
in
{
  #############
  # Hetzner 1 #
  #############
  # hydra
  htz1-01 = {
    purpose = "Hydra + binary cache + Grafana";
    ip = "37.27.129.22";
    ip6Prefix = "2a01:4f9:3071:1108";
    hwaddr = "04:42:1a:23:df:46";
    cores = 16;
    max-jobs = "auto";
    speedFactor = 1;
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKXeZfqYHdhw0f213fo5qY054LIP7NxWox5UWyp7HfGn";
    profiles = [
      ./configs/htz1-01
      ../profiles/hydra-builder.nix
      {
        nix.settings.system-features = [ ifdFeature ];
        services.hydra-builder.settings = {
          maxJobs = 1;
          supportedFeatures = [ ifdFeature ];
          mandatoryFeatures = [ ifdFeature ];
        };
      }
    ];
  };
  # AMD EPYC 9454P
  htz1-02 = {
    purpose = "CPU builder (AMD EPYC 9454P)";
    ip = "95.216.20.88";
    cores = 96;
    max-jobs = 10;
    speedFactor = 10;
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBEwzY+IkGbTLK7FDTVOHYEhYt9oxHGPx3p0pkMBReiZ";
    profiles = [
      ./configs/htz1-02
      {
        nix.settings.system-features = [ ifdFeature ];
        services.hydra-builder.settings.supportedFeatures = [ ifdFeature ];
      }
    ];
  };
  # Ada GPU builder
  htz1-03 = {
    purpose = "GPU builder";
    ip = "144.76.101.55";
    cores = 20;
    max-jobs = 6;
    speedFactor = 4;
    gpu = {
      name = "RTX 4000 ada (SFF)";
      arch = "Ada Lovelace";
    };
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMtqgoU8yr3YYFuDIRwm+BbxnkYVtdJ5H0ue66QL+/8K";
    profiles = [
      ./configs/htz1-03
    ];
  };
  # Pascal GPU builder
  htz1-04 = {
    purpose = "GPU builder";
    ip = "95.216.72.164";
    cores = 8;
    max-jobs = 1;
    speedFactor = 2;
    gpu = {
      name = "GeForce GTX 1080";
      arch = "Pascal";
    };
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIJnN2QprSW/RBkQQuUDezsqjGrsGak5Fo897CkysGvB";
    profiles = [
      ./configs/htz1-04
    ];
  };

  #########
  # Oxide #
  #########
  oxi1-01 = {
    purpose = "CPU builder ${byOxide}";
    ip = "45.154.216.84";
    cores = 32;
    max-jobs = 2;
    speedFactor = 4;
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJzcW06o32bJ/bdIgyRoDvL86HwF2MmO+iVUDs6qHkUn";
    profiles = [
      ../profiles/hardware/oxide-32.nix
      ../profiles/hydra-builder.nix
      {
        system.stateVersion = "25.05";
        nix.settings.system-features = [ ifdFeature ];
        services.hydra-builder.settings.supportedFeatures = [ ifdFeature ];
      }
    ];
  };
  oxi1-02 = {
    purpose = "CPU builder ${byOxide}";
    ip = "45.154.216.166";
    cores = 32;
    max-jobs = 2;
    speedFactor = 4;
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAID9pppAkVGQPrih9r2paU2SPQ1bK/epRYNlu0hbwf7ac";
    profiles = [
      ../profiles/hardware/oxide-32.nix
      ../profiles/hydra-builder.nix
      {
        system.stateVersion = "25.05";
        nix.settings.system-features = [ ifdFeature ];
        services.hydra-builder.settings.supportedFeatures = [ ifdFeature ];
      }
    ];
  };

  #######
  # TTN #
  #######
  ttn1-01 = {
    purpose = "CPU builder";
    ip = null; # public IP not known yet
    cores = 16;
    max-jobs = 2;
    speedFactor = 4;
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMOoYoXf1ypQp8a8b7aBLQWzvMN8KmAfrTfedAInp4sl";
    profiles = [
      ../profiles/hardware/mac.nix
      ../profiles/hydra-builder.nix
      { system.stateVersion = 7; }
    ];
  };
  ttn1-02 = {
    purpose = "CPU builder";
    ip = null; # public IP not known yet
    cores = 16;
    max-jobs = 2;
    speedFactor = 4;
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC41PTleG86zYfOcb0PpEZavPxVwM742ODpPKAEMimu6";
    profiles = [
      ../profiles/hardware/mac.nix
      ../profiles/hydra-builder.nix
      { system.stateVersion = 7; }
    ];
  };
  ttn1-03 = {
    purpose = "CPU builder";
    ip = null; # public IP not known yet
    cores = 16;
    max-jobs = 2;
    speedFactor = 4;
    publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN8IQ86vnA/HgASBEsOTbQ7qwUtNbdFi8CiX7g4Rgjoa";
    profiles = [
      ../profiles/hardware/mac.nix
      ../profiles/hydra-builder.nix
      { system.stateVersion = 7; }
    ];
  };
}
