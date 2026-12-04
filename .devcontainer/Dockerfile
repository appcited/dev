FROM debian:13.8-slim

# Use Bash in the running container and during the build.
ENV SHELL=/bin/bash
SHELL ["/bin/bash", "-c"]

# Create the development user.
ENV NON_ROOT_USER=dev
ENV NON_ROOT_USER_HOME=/home/${NON_ROOT_USER}
ARG NON_ROOT_USER_UID=1000
ARG NON_ROOT_USER_GID=1000
RUN groupadd --gid ${NON_ROOT_USER_GID} ${NON_ROOT_USER} \
    && useradd ${NON_ROOT_USER} --uid ${NON_ROOT_USER_UID} --gid ${NON_ROOT_USER_GID} --create-home --shell "${SHELL}"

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
COPY .bashrc.d/ ${NON_ROOT_USER_HOME}/.bashrc.d/
RUN printf '\n%s\n' 'source "$HOME/.bashrc.d/init.bash"' >> "${NON_ROOT_USER_HOME}/.bashrc"

# Expose the system-wide Nix profile to IDE tasks as well as shells.
ENV PATH="/nix/var/nix/profiles/default/bin:${PATH}"
USER ${NON_ROOT_USER}
