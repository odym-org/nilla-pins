{lib, ...}: let
  equalValues = lib.types.create {
    name = "EqualValues";
    description = "a value declared identically by every definition";
    check = lib.fp.const true;
    merge = location: definitions: let
      identifier = lib.options.getIdentifier location;
      first = builtins.elemAt definitions 0;
      values = map (definition: definition.value) definitions;
      equal = builtins.all (value: value == first.value) (builtins.tail values);
    in
      if equal
      then first.value
      else throw "The option `${identifier}' has conflicting definitions:\n${lib.options.getDefinitions definitions}";
  };
in {
  options.nilla-pins = lib.options.create {
    description = "Pin declarations and backend settings.";
    type = lib.types.submodule {
      options = {
        inputs = lib.options.create {
          description = "Pin declarations, serialized to the resolver's pin file.";
          type = lib.types.attrs.lazy equalValues;
          default.value = {};
        };

        tack = lib.options.create {
          description = "Tack resolver config, consumed by write-tack.";
          type = lib.types.submodule {
            options = {
              shorturls = lib.options.create {
                description = "Serialized to [shorturls] table.";
                type = lib.types.attrs.lazy lib.types.string;
                default.value = {};
              };

              allFollow = lib.options.create {
                description = "Serialized to [all_follow] table.";
                type = lib.types.attrs.lazy lib.types.string;
                default.value = {};
              };

              omitInputs = lib.options.create {
                description = "Serialized to [omit_inputs] names array.";
                type = lib.types.list.of lib.types.string;
                default.value = [];
              };

              resolver = lib.options.create {
                description = "The evaluated tack resolver record, bridged to nilla inputs by the loader.";
                type = lib.types.attrs.any;
                default.value = {};
              };
            };
          };

          default.value = {};
        };
      };
    };

    default.value = {};
  };
}
