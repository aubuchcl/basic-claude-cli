# Claude Code CLI container

Minimal `node:22-slim` image with the Claude Code CLI installed globally. Runs as
non-root (`node`, uid 1000). Nothing extra beyond `ca-certificates` and `git`.

## Build

```bash
docker build -t claude-code:local .
```

Pin a version instead of tracking `latest`:

```bash
docker build --build-arg CLAUDE_CODE_VERSION=2.1.222 -t claude-code:2.1.222 .
```

## Auth

Either pass an API key:

```bash
docker run -it --rm -e ANTHROPIC_API_KEY=sk-ant-... claude-code:local
```

...or log in interactively once and persist the credentials in a volume:

```bash
docker volume create claude-config
docker run -it --rm -v claude-config:/home/node/.claude claude-code:local /login
```

`CLAUDE_CONFIG_DIR` is set to `/home/node/.claude`, so that one volume holds both
auth and MCP server config.

## Connecting to an MCP server

Add it once into the persisted config:

```bash
# remote HTTP server
docker run -it --rm -v claude-config:/home/node/.claude claude-code:local \
  mcp add --transport http my-server https://example.com/mcp \
  --header "Authorization: Bearer $TOKEN"

# stdio server
docker run -it --rm -v claude-config:/home/node/.claude claude-code:local \
  mcp add my-server -e API_KEY=xxx -- npx -y some-mcp-server
```

Then verify and use it:

```bash
docker run -it --rm -v claude-config:/home/node/.claude claude-code:local mcp list
docker run -it --rm -v claude-config:/home/node/.claude claude-code:local
```

Or skip the persisted config and hand it a config file per run:

```bash
docker run -it --rm -v "$PWD:/workspace" claude-code:local \
  --mcp-config /workspace/.mcp.json -p "list the tools you have"
```

The entrypoint is `claude`, so everything after the image name is passed
straight through as CLI args.

## Compose

`compose.yml` wires up the config volume and a `./workspace` bind mount:

```bash
mkdir -p workspace
ANTHROPIC_API_KEY=sk-ant-... docker compose run --rm claude
```

## Notes

- `DISABLE_AUTOUPDATER=1` is set — the global install lives in root-owned
  `/usr/local`, so the self-updater can't write there. Rebuild the image to
  upgrade.
- If you point this at a stdio MCP server that shells out to `npx`, the package
  is fetched at runtime and needs network egress from the container.
