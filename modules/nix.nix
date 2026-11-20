{ pkgs, inputs, ... }:
{
  nix = {
    channel.enable = false;
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
    # package = pkgs.lix; # alternative to nix
    package = pkgs.nixVersions.latest;
    
    registry = rec {
      nixpkgs.flake = inputs.nixpkgs; # Pin nixpkgs to speed up nix commands;
      n = nixpkgs;
    };
    
    gc = {
      # Auto discard system generations
      automatic = true; # Slows boot, but need to stop myself from deleting all generations!
      dates = "daily";
      options = "--delete-older-than 1d";
    };
    
    nixPath = [
      "nixpkgs=${inputs.nixpkgs}"
    ]; # Fix <nixpkgs> for flakes. See environment.etc."nix/inputs/nixpkgs"
    
    optimise.automatic = true; # Auto optimize once per day at 3:45am (default)
    
    settings = {
      auto-optimise-store = false; # Auto optimize every build. (slow)
      builders-use-substitutes = true;
      substituters = [
        # "https://install.determinate.systems"
        # "https://hyprland.cachix.org"
        # "https://niri.cachix.org"
        # "https://cosmic.cachix.org/"
        # "https://watersucks.cachix.org"
        "https://umbriel.cachix.org"
      ];
      trusted-substituters = [ ];
      trusted-public-keys = [
        # "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
        # "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        # "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964="
        # "cosmic.cachix.org-1:Dya9IyXD4xdBehWjrkPv6rtxpmMdRel02smYzA85dPE="
        # "watersucks.cachix.org-1:6gadPC5R8iLWQ3EUtfu3GFrVY7X6I4Fwz/ihW25Jbv8="
        "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
      ];
      trusted-users = [ "root" "@wheel" ]; # Needed to use substituters with nix profile install/upgrade
    };
  };
}
