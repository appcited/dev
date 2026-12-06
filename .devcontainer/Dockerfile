FROM debian:13.8-slim

# Use Bash in the running container and during the build.
ENV SHELL=/bin/bash
SHELL ["/bin/bash", "-c"]

# Install common tools and remove the package indexes. jq parses dev shells for the shims.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        git \
        jq \
        openssh-client \
        procps \
    && rm -rf /var/lib/apt/lists/*

# Work as a non-root user. The dev container CLI maps it to the owner of the workspace: with Podman
# through keep-id, with Docker by changing its UID and GID. The CLI keeps the GID when another group
# already has the owner's GID, so the primary group is users (100), the primary group of many hosts.
RUN useradd --create-home --uid 1000 --gid users --shell /bin/bash dev

# Run commands through shims that pick the dev shell of the nearest flake.nix above the working
# directory, so every process gets it, whether started from a shell, an IDE or CI. They live in the
# home of dev, which stays writable for it whatever its UID. Also expose the system-wide Nix profile.
COPY bin/dev /opt/dev/bin/dev
ENV DEV_SHIMS=/home/dev/.local/share/dev/shims
ENV DEV_STATE=/home/dev/.cache/dev
RUN install -d -o dev -g users /home/dev/.local /home/dev/.local/share /home/dev/.local/share/dev "$DEV_SHIMS" /home/dev/.cache
ENV PATH="${DEV_SHIMS}:/opt/dev/bin:/nix/var/nix/profiles/default/bin:${PATH}"

# Login shells reset PATH in /etc/profile, so add the shims and Nix again.
COPY profile.d/dev.sh /etc/profile.d/dev.sh
