# Dev

This repo provides one shared Dev Container for working on several independent Git repositories in the same IDE workspace. Each project defines its own toolchain in a Nix flake, and every command runs with the dev shell of the nearest `flake.nix` above its working directory.

Clone each project directly into this directory. Open this directory as a Dev Container, then add the checkouts you want to work on to your IDE workspace.

## How it works

The image puts `~/.local/share/dev/shims` of the user `dev` first in `PATH`. It holds one symlink per command that a known flake provides, all pointing to [dev](.devcontainer/bin/dev). Every process that starts a command by name finds its shim, whether it runs in an interactive shell, `sh -c`, an IDE extension, a VS Code task or CI. The shim

1. looks for the nearest `flake.nix` above the working directory,
2. loads the dev shell of that flake from a cache, building it with `nix print-dev-env` when `flake.lock` or a `*.nix` file next to `flake.nix` changed,
3. runs the command with the PATH and variables of the dev shell, as `nix develop` would.

The PATH of the command keeps the shims in front, so its child processes pick their dev shell again by their own working directory. Without a flake above the working directory, the command runs from the image's `PATH`.

The cache lives in `~/.cache/dev` and keeps a GC root per dev shell. A new container starts with an empty cache, which rebuilds in seconds from the packages on the `dev-nix` volume. Shims are created whenever a dev shell is built, and `dev sync` runs when the container starts.

## Container

The image installs multi-user Nix without a nixpkgs channel, as flakes bring their own nixpkgs, through the local feature [nix](.devcontainer/features/nix). The feature starts the Nix daemon whenever the container starts. The Nix store lives on the `dev-nix` volume, so packages survive container rebuilds and are shared between all containers that use it.

Commands run as the non-root user `dev`, who reaches the store through the daemon. The Dev Containers CLI maps `dev` to the owner of the workspace, so files in the workspace stay owned by you: with rootless Podman it passes `--userns=keep-id`, with Docker it changes the UID and GID of `dev`, e.g. to the runner user in CI.

| Command | Purpose |
| --- | --- |
| `dev sync [dir...]` | Build the dev shells of all flakes up to three levels below the directories, the working directory by default, and update the shims. Run it after cloning a project |
| `dev exec <cmd> [args...]` | Run any command with the dev shell of the working directory, e.g. `dev exec bash` for a shell with its variables |
| `dev which <cmd>` | Print the executable a shim runs in the working directory |

Only the packages of a dev shell get shims, not the stdenv tools like `coreutils`, `bash` or `gcc` that come with every dev shell. Its `shellHook` does not run. Declare tools as packages and variables as attributes of the dev shell.

## Use your repo in "Dev"

Commit `flake.nix` and `flake.lock` at the root of the project repo. The flake should expose a default dev shell for the Linux architectures the project supports. If the project already uses a flake, add the shell to its existing outputs. A minimal new flake looks like this.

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
          # Attributes become environment variables, e.g. MY_VARIABLE = "value";
        };
      });
  };
}
```

From the project checkout inside the container, stage the flake before creating the lockfile. Nix reads only tracked files when it evaluates a Git checkout.

```bash
git add flake.nix
nix flake lock
git add flake.lock
dev sync
```

## Use your repo standalone

Add the following to each project's `.devcontainer/devcontainer.json`.

```json
{
  "image": "ghcr.io/appcited/dev/devcontainer:latest",
  "workspaceMount": "source=${localWorkspaceFolder},target=/workspace,type=bind",
  "workspaceFolder": "/workspace"
}
```

The image already brings the user `dev`, the `dev-nix` volume and `dev sync` on start.

Open the project root as a Dev Container to use the published image directly. The same `flake.nix` and `flake.lock` configure the project's toolchain in both the standalone container and the shared Dev workspace. In CI, run commands in the container directly, e.g. `runCmd: turbo ci` with `devcontainers/ci`.
