{
  config.modules = {
    tack = {
      includes = [
        (import ./pins.nix)
        (import ./tack.nix)
        (import ./loaders/tack.nix)
      ];
    };

    npins = {
      includes = [
        (import ./pins.nix)
        (import ./npins.nix)
      ];
    };
  };
}
