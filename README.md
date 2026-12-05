# Dev

This repo provides one shared Dev Container for working on several independent Git repositories in the same IDE workspace. Each project defines its own toolchain in Nix, and `direnv` activates that environment as you move between checkouts.

Clone each project directly into this directory. Open this directory as a Dev Container, then add the checkouts you want to work on to your IDE workspace.

## Use your repo in "Dev"

Commit `flake.nix`, `flake.lock`, and `.envrc` at the root of the project repo. The flake should expose a default dev shell for the Linux architectures the project supports. If the project already uses a flake, add the shell to its existing outputs. A minimal new flake looks like this.

```nix
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }: {
    devShells = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        default = pkgs.mkShell {
          packages = [
            # List the project's tools here using pkgs.<name>.
          ];
        };
      });
  };
}
```

Put this in `.envrc` and add `/.direnv/` to the project's `.gitignore`.

```bash
use flake
```

From the project checkout inside the container, stage the flake before creating the lockfile. Nix reads tracked files when it evaluates a Git checkout.

```bash
git add flake.nix .envrc
nix flake lock
git add flake.lock
```

The container automatically approves Git-tracked `.envrc` files. Run `direnv allow` to approve an untracked or ignored `.envrc`. Interactive Bash loads the matching environment as you move between projects.

## Use your repo standalone

Add the following to each project's `.devcontainer/devcontainer.json`.

```json
{
  "image": "ghcr.io/appcited/dev/devcontainer:latest",
  "workspaceMount": "source=${localWorkspaceFolder},target=/workspace,type=bind",
  "workspaceFolder": "/workspace",
  "runArgs": ["--userns=host"],
  "mounts": [
    "source=dev-nix-store,target=/nix,type=volume"
  ]
}
```

The container runs as `root`. With rootless Podman, `--userns=host` maps the container's `root` to your host user, so files in the workspace stay owned by you and Podman never has to copy image layers to change their owner. With Docker, this is the default.

Open the project root as a Dev Container to use the published image directly. The same `flake.nix`, `flake.lock`, and `.envrc` configure the project's toolchain in both the standalone container and the shared Dev workspace.
