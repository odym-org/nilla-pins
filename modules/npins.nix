{config, ...}: let
  inherit (builtins) attrNames lessThan map sort;

  # nilla-pins type -> npins repository type.
  repoTypes = {
    github = "GitHub";
    gitlab = "GitLab";
    forgejo = "Forgejo";
  };

  repoOf = inp:
    {
      type = repoTypes.${inp.type} or inp.type;
      inherit (inp) owner;
      inherit (inp) repo;
    }
    // (
      if (inp.host or "") != ""
      then {
        server = "https://${inp.host}/";
      }
      else {}
    );

  # no ref -> GitRelease (latest release); ref -> Git branch; rev -> Git revision
  pinEntry = inp: let
    ref = inp.ref or "";
    rev = inp.rev or "";
    base = {
      repository = repoOf inp;
      submodules = inp.submodules or false;
    };
  in
    if rev != ""
    then
      base
      // {
        type = "Git";
        branch = inp.branch or "";
        revision = rev;
      }
    else if ref != ""
    then
      base
      // {
        type = "Git";
        branch = ref;
      }
    else
      base
      // {
        type = "GitRelease";
        pre_releases = true;
      };

  pins = config.nilla-pins.inputs;

  # Sorted input names keep the generated file diff-stable regardless of which
  # module declared a pin.
  inputNames = sort lessThan (attrNames pins);

  sourcesJson = builtins.toJSON {
    pins = builtins.listToAttrs (
      map
      (
        name: {
          inherit name;
          value = pinEntry pins.${name};
        }
      )
      inputNames
    );
    version = 8;
  };
in {
  config.packages.write-npins = {
    systems = [
      "aarch64-linux"
      "x86_64-linux"
    ];

    package = {pkgs, ...}:
      pkgs.writeShellApplication {
        name = "write-npins";
        meta.description = "Generate npins/sources.json from the pins declarations and run npins update.";
        runtimeInputs = [
          pkgs.npins
          pkgs.coreutils
        ];
        text = ''
          # Run from the repository root: npins resolves ./npins relative to
          # the current directory.
          NPINS_DIR=./npins
          mkdir -p "$NPINS_DIR"
          cp ${pkgs.writeText "sources.json" sourcesJson} "$NPINS_DIR/sources.json"
          chmod +w "$NPINS_DIR/sources.json"
          [ -e "$NPINS_DIR/default.nix" ] || npins init
          exec npins update "$@"
        '';
      };
  };
}
