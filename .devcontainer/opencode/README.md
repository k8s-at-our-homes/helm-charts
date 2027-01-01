# OpenCode dev container

Dev container for working on this repository with [OpenCode](https://opencode.ai),
plus the Kubernetes tooling used here (kubectl, helm, talosctl, ripgrep, powershell).

The repository also has a plain `copilot` container in `.devcontainer/devcontainer.json`.
In VS Code, run "Dev Containers: Reopen in Container" and pick the `opencode` folder.
With the CLI, select the config explicitly:

```bash
devcontainer up --workspace-folder . --config .devcontainer/opencode/devcontainer.json
```

Host requirements: a Linux host with (rootless) Docker. The container runs as `root`,
which rootless Docker maps to the host user that owns the workspace files, and the
`initializeCommand` below uses POSIX shell syntax, so Windows/PowerShell hosts are
not supported.

## Persistent config: `AGENT_ENV_HOME` (optional)

OpenCode reads user config from `/root/.config/opencode` inside the container. To keep
that config on the host — so it survives container rebuilds and is shared across every
checkout of this repo — point `AGENT_ENV_HOME` at a host directory:

```bash
# in your shell profile; the path must be absolute
export AGENT_ENV_HOME="$HOME/.config"
```

The container then bind-mounts `$AGENT_ENV_HOME/opencode` to `/root/.config/opencode`.
A typical layout:

```text
$AGENT_ENV_HOME/
└── opencode/
    ├── opencode.json   # provider/model configuration
    ├── AGENTS.md       # global agent instructions
    └── plugins/        # rtk plugin (recreated on every start, see below)
```

Notes:

- The directory is created automatically if it does not exist, so setting the variable
  is enough — an empty config directory works fine.
- The `rtk` plugin is reinitialized on every container start (`postStartCommand`:
  `rtk init -g --opencode`), so you do not need to persist it yourself.
- **Opting out:** simply do not set `AGENT_ENV_HOME`. The mount then falls back to
  `/tmp/opencode` on the host: a fresh, ephemeral config directory that is wiped on
  host reboot. Nothing else changes.

## Auth persistence

OpenCode stores its database (including auth credentials) in the named Docker volume
`opencode-data` (mounted at `/root/.local/share/opencode`), so you authenticate once
per host and it survives container rebuilds and repo switches. To start over:

```bash
docker volume rm opencode-data
```
