let
  pins = import ./npins;

  nilla = import pins.nilla;
in
  nilla.create (
    (import ./modules)
    ++ [
      ./internal/pins.nix
      ./internal/formatter.nix
      {
        config.inputs =
          builtins.mapAttrs (_name: value: {src = value;})
          (removeAttrs pins ["__functor"]);
      }
    ]
  )
