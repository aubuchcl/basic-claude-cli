FROM node:22-slim

# TLS roots (required for the Anthropic API and any remote MCP server),
# plus git — Claude Code shells out to it for a few built-ins.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        git \
    && rm -rf /var/lib/apt/lists/*

# Claude Code CLI
ARG CLAUDE_CODE_VERSION=latest
RUN npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
    && npm cache clean --force

# Run as non-root. node:22-slim already ships a uid/gid 1000 "node" user.
# The global install lives in root-owned /usr/local, so turn off the
# self-updater rather than let it fail on every start.
ENV HOME=/home/node \
    CLAUDE_CONFIG_DIR=/home/node/.claude \
    DISABLE_AUTOUPDATER=1
RUN mkdir -p /home/node/.claude /workspace \
    && chown -R node:node /home/node /workspace

USER node
WORKDIR /workspace

ENTRYPOINT ["claude"]
CMD ["--help"]
