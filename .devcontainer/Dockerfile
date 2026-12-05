FROM debian:13.8-slim

# Use Bash in the running container and during the build.
ENV SHELL=/bin/bash
SHELL ["/bin/bash", "-c"]

# Install common tools and remove the package indexes.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        direnv \
        git \
        openssh-client \
        procps \
    && rm -rf /var/lib/apt/lists/*

# Load Bash startup scripts in interactive shells.
COPY .bashrc.d/ /root/.bashrc.d/
RUN printf '\n%s\n' 'source "$HOME/.bashrc.d/init.bash"' >> /root/.bashrc

# Expose the system-wide Nix profile to IDE tasks as well as shells.
ENV PATH="/nix/var/nix/profiles/default/bin:${PATH}"
