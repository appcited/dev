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

# Run commands through shims that pick the dev shell of the nearest flake.nix above the working
# directory, so every process gets it, whether started from a shell, an IDE or CI. Also expose the
# system-wide Nix profile.
COPY bin/dev /opt/dev/bin/dev
RUN mkdir -p /opt/dev/shims
ENV PATH="/opt/dev/shims:/opt/dev/bin:/nix/var/nix/profiles/default/bin:${PATH}"

# Login shells reset PATH in /etc/profile, so add the shims and Nix again.
COPY profile.d/dev.sh /etc/profile.d/dev.sh
