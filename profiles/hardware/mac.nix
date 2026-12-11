{
  imports = [
    ../../vendor/nix-darwin/firewall.nix
    ../../vendor/nix-darwin/prometheus-node-exporter.nix
  ];

  nixpkgs.system = "aarch64-darwin";

  networking.applicationFirewall = {
    enable = true;
    blockAllIncoming = false;
    allowSigned = false;
    allowSignedApp = false;
    enableStealthMode = false;
  };
}
