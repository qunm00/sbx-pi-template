# Multi-arch: the index is published for linux/amd64 and linux/arm64 so the
# image runs on sandbox hosts of either arch (sandboxes have no CPU emulation).
# $TARGETPLATFORM keeps each leg on its native base manifest.
ARG TARGETPLATFORM
# revdiff release to install (pi extension needs the binary on PATH)
ARG REVDIFF_VERSION=v1.13.0
FROM docker/sandbox-templates:shell-docker

USER root

# Install Node 24 (Active LTS, supported through April 2028)
RUN curl -fsSL https://deb.nodesource.com/setup_24.x | bash - \
    && apt-get install -y nodejs \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install pi as the non-root user the shell-docker base runs as
USER agent
RUN mkdir -p "$HOME/.npm-global" \
    && npm config set prefix "$HOME/.npm-global" \
    && npm install -g --ignore-scripts @earendil-works/pi-coding-agent
ENV PATH="/home/agent/.npm-global/bin:${PATH}"

# Install pi extensions and skills (git-based). pi-deepseek-search gives the
# agent web_search and web_fetch through DeepSeek's Search and Fetch APIs. It
# needs no key of its own: it reads DEEPSEEK_API_KEY, and the kit binds that
# key to api.deepseek.com.
RUN mkdir -p "$HOME/.pi/agent" \
    && pi install git:github.com/qunm00/pi-continual-learning \
    && pi install npm:@upstash/context7-pi \
    && pi install git:github.com/qunm00/pi-skills \
    && pi install npm:pi-ask-user-questions \
    && pi install npm:pi-ollama \
    && pi install npm:pi-deepseek-search \
    && pi install git:github.com/obra/superpowers \
    && pi install git:github.com/AminBlg/SimpleEnglish \
    && pi install npm:@plannotator/pi-extension \
    && pi update \
    && pi update --extensions

USER agent
WORKDIR /workspace
