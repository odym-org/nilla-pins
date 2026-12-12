# nilla-pins

Declarative pin management for [nilla](https://github.com/nilla-nix/nilla)
project that takes inspiration from
[flake-file](https://github.com/denful/flake-file). Declare inputs once
(`config.nilla-pins.inputs.<name>`), let a writer serialize them into the
resolver's pin file, and let the resolver lock them.

## Backends

One writer per resolver. Both read the same `config.nilla-pins.inputs`
declarations. A project picks its backend at import (`modules.tack` or
`modules.npins`) and use the exposed writer package.

| package       | pin file             | lock / resolver                              | updater        |
| ------------- | -------------------- | -------------------------------------------- | -------------- |
| `write-tack`  | `.tack/pins.toml`    | `.tack/default.nix` + `.tack/pins.lock.json` | `tack update`  |
| `write-npins` | `npins/sources.json` | `npins/default.nix`                          | `npins update` |

## Usage

Pin nilla-pins through your resolver and import the backend module directly
from its project record. The import is the backend selection: only that
backend's options and writer are loaded.

npins backend:

```nix
# nilla.nix
let
  pins = import ./npins;
  nilla = import pins.nilla;
in
nilla.create (
  [ (import pins.nilla-pins).modules.npins ]
  ++ [
    {
      config.nilla-pins.inputs.nixpkgs = {
        type = "github";
        owner = "nixos";
        repo = "nixpkgs";
        ref = "nixpkgs-unstable";
      };
    }
  ]
)
```

tack backend:

```nix
# nilla.nix
let
  tack = (import ./.tack) {};
  nilla = import tack.nilla;
in
nilla.create (
  [ tack.nilla-pins.modules.tack ]
  ++ [
    {
      # bridge the resolved tack pins into nilla inputs
      config.nilla-pins.tack.resolver = tack;

      config.nilla-pins.inputs.nixpkgs = {
        type = "github";
        owner = "nixos";
        repo = "nixpkgs";
        ref = "nixpkgs-unstable";
      };
    }
  ]
)
```

Regenerate from the repository root:

```console
$ nilla run write-tack    # or: nilla run write-npins
```

The writer embeds the generated pin file, copies it into place, and runs the
resolver's updater (which fills locks/hashes).

## Declaration schema

| field          | tack | npins | notes                                                 |
| -------------- | ---- | ----- | ----------------------------------------------------- |
| `url`          | ✔    | ✖     | raw url; npins needs structured `type`/`owner`/`repo` |
| `type`         | ✔    | ✔     | `github`, `gitlab`, `forgejo`, …                      |
| `owner`/`repo` | ✔    | ✔     |                                                       |
| `host`         | –    | ✔     | forgejo/gitlab server, e.g. `git.auxolotl.org`        |
| `ref`          | ✔    | ✔     | branch or tag (tack); npins branch                    |
| `rev`          | ✔    | ✔     | npins also needs `branch` alongside                   |
| `branch`       | –    | ✔     | npins-only metadata (write-tack accepts and ignores)  |
| `dir`          | ✔    | ✖     | subdirectory of the repo                              |
| `flake`        | ✔    | –     | `false` → `type = "fetch"` (tack); ignored by npins   |
| `submodules`   | ✔    | ✔     |                                                       |
| `follows`      | ✔    | ✖     | `{ child = "pin" }` map, or `"pin/input"` ref string  |

A pin without `ref` becomes a GitRelease tracking the latest release (the closest analogue
of tack's default-branch HEAD).

Nested declarations (`inputs.<group>.<name>`) render under a tack group;npins has no group
concept.

## License

MIT — see [LICENSE](LICENSE).
