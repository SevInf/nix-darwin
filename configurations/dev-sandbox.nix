{
  pkgs,
  unstable,
  lib,
  inputs,
  ...
}:
{
  users.users.sevinf = {
    group = "sevinf";
    uid = 1500;
    isNormalUser = true;
    home = "/home/sevinf";
    shell = pkgs.zsh;
    extraGroups = [ "rex" ];
  };
  users.groups.sevinf = { };
  programs.nix-ld.enable = true;

  services.rex.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };

  networking.hostName = "dev-sandbox";
  environment.systemPackages = with pkgs; [
    ghostty.terminfo
    unstable.herdr
    unstable.tuicr
    inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.tuicr-herdr
    unstable.pi-coding-agent
  ];

  services.lima.enable = true;
  services.openssh.enable = true;

  security = {
    sudo.wheelNeedsPassword = false;
  };

  boot.loader.grub = {
    device = "nodev";
    efiSupport = true;
    efiInstallAsRemovable = true;
  };
  fileSystems."/boot" = {
    device = lib.mkForce "/dev/vda1"; # /dev/disk/by-label/ESP
    fsType = "vfat";
  };
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    autoResize = true;
    fsType = "ext4";
    options = [
      "noatime"
      "nodiratime"
      "discard"
    ];
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  home-manager.users.sevinf.imports = [ ../home/sandbox.nix ];

  system.stateVersion = "26.05";
}
