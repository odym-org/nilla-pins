_: {
  config.nilla-pins.inputs = {
    # keep-sorted start block=yes newline_separated=yes
    nilla = {
      type = "github";
      owner = "nilla-nix";
      repo = "nilla";
      flake = false;
    };

    nixpkgs = {
      type = "github";
      owner = "nixos";
      repo = "nixpkgs";
      ref = "nixpkgs-unstable";
    };

    tack = {
      type = "github";
      # TODO: change from fork when upstreamed
      owner = "re1n0";
      repo = "tack";
      ref = "nilla";
    };
    # keep-sorted end
  };
}
