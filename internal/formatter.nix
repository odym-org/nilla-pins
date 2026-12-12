_: {
  config.packages.fmt = {
    systems = [
      "aarch64-linux"
      "x86_64-linux"
    ];

    package = {pkgs, ...}:
      pkgs.treefmt.withConfig {
        runtimeInputs = with pkgs; [
          # keep-sorted start block=yes
          alejandra
          deadnix
          keep-sorted
          nixfmt
          prettier
          statix
          # keep-sorted end
        ];
        settings = {
          excludes = [
            ".gitignore"
          ];

          formatter = {
            # keep-sorted start block=yes newline_separated=yes
            alejandra = {
              command = "alejandra";
              includes = ["*.nix"];
              excludes = ["npins/default.nix"];
              priority = 1;
            };

            deadnix = {
              command = "deadnix";
              includes = ["*.nix"];
              excludes = ["npins/default.nix"];
              options = ["--edit"];
            };

            keep-sorted = {
              command = "keep-sorted";
              includes = ["*"];
              priority = 10;
            };

            prettier = {
              command = "prettier";
              includes = [
                "*.md"
                "*.html"
              ];
              options = ["--write"];
            };

            statix = {
              command = pkgs.writeShellScript "statix-fix" ''
                for file in "$@"; do
                  ${pkgs.lib.getExe pkgs.statix} fix "$file"
                done
              '';
              includes = [
                "*.nix"
              ];
              excludes = ["npins/default.nix"];
            };
            # keep-sorted end
          };
        };
      };
  };
}
