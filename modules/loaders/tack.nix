{
  lib,
  config,
}: let
  resolver = config.nilla-pins.tack.resolver;

  # Resolver-internal attrs are not pins.
  pins =
    removeAttrs resolver
    [
      "_meta"
      "_patched"
      "__functor"
    ];

  meta = resolver._meta or {};

  # Structural classification.
  isNillaProject = value: builtins.isAttrs value && value ? extend && value ? nilla;

  isFollow = name: ((meta.${name} or {}).type or null) == "follows";

  keep = name: let
    value = pins.${name} or null;
  in
    value != null && !(isFollow name) && !(isNillaProject value);

  names = builtins.filter keep (builtins.attrNames pins);

  # Same reduction as tack's own follow handling.
  srcFor = value:
    if builtins.isAttrs value && value ? drvPath
    then value
    else if builtins.isAttrs value && value ? outPath
    then value.outPath
    else value;
in {
  config = {
    # Pass value through untouched.
    loaders.tack = {
      settings = {
        type = lib.types.attrs.any;
        default.value = {};
      };

      # The converter assigns this loader explicitly.
      check = lib.fp.const false;

      load = input: let
        value = input.settings.value;
      in
        if builtins.isAttrs value && value ? legacyPackages && !(value ? "x86_64-linux")
        then
          value
          // lib.attrs.generate (builtins.attrNames value.legacyPackages) (
            system: value.legacyPackages.${system}
          )
        else value;
    };

    inputs =
      if resolver == {}
      then {}
      else
        builtins.listToAttrs (
          map
          (name: let
            value = pins.${name};
          in {
            inherit name;
            value = {
              src = srcFor value;
              loader = "tack";
              settings = {
                inherit value;
              };
            };
          })
          names
        );
  };
}
