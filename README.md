# Tiger Cloud × AI Agent — Tiger CLI + MCP Integration

Integrate **Tiger Cloud** with an AI agent using the **Tiger CLI** and its built-in
**Tiger MCP server**, so the agent can manage database services and query data in
natural language — while the CLI keeps explicit, scriptable control from the terminal.

Built for the MLH Global Hack Week challenge
*“Integrate Tiger Cloud with your AI Agent with the Tiger CLI and MCP.”*

## Why CLI + MCP

| Interface | What it's for |
| --- | --- |
| **Tiger CLI** | Explicit, scriptable control: `tiger service create/list`, `tiger db query`, `tiger db psql` |
| **Tiger MCP** | The same operations exposed as typed tools to an AI agent (`service_list`, `db_query`, `db_schema`, …), plus documentation search and built-in skills for schema design, hypertable setup, and migration planning |

Both share one login (`tiger auth login`), so anything you can do in the terminal,
your agent can do too — and vice versa.

## Setup

### 1. Install the Tiger CLI

```bash
# macOS / Linux / WSL
curl -fsSL https://cli.tigerdata.com | sh

# Windows (PowerShell)
irm https://cli.tigerdata.com/install.ps1 | iex

# Homebrew (macOS / Linux)
brew install --cask timescale/tap/tiger-cli
```

### 2. Sign in and create a service

```bash
tiger auth login                                  # OAuth sign-in
tiger service create --name agent-db              # free Tiger Cloud service (TimescaleDB)
tiger service list                                # verify the service is READY
tiger db query -c "SELECT version();"             # smoke-test a query
tiger db uri                                      # connection string when you need it
```

### 3. Connect the MCP server to your AI agent

One command wires Tiger MCP into a supported client:

```bash
tiger mcp install                # interactive: pick your client
tiger mcp install claude-code    # Claude Code
tiger mcp install cursor         # Cursor
tiger mcp install codex          # Codex
tiger mcp install gemini         # Gemini CLI
tiger mcp install vscode         # VS Code
```

For any other MCP client, add the manual configuration in
[`.mcp.json`](.mcp.json) — the server runs over stdio with `tiger mcp start`:

```json
{
  "mcpServers": {
    "tiger": {
      "command": "tiger",
      "args": ["mcp", "start"]
    }
  }
}
```

Prefer HTTP? `tiger mcp start http --port 8080` serves the MCP server at
`http://localhost:8080`.

Optionally install the agent skills (PostgreSQL / TimescaleDB best practices)
that ship with the CLI:

```bash
tiger skills install
```

Restart your AI agent after installing so the `tiger` MCP server loads.

## What the agent can do

Once connected, the agent gets tools for the whole service lifecycle and live
database work, including:

- `service_list` / `service_get` — list services and inspect one in detail
- `service_create` / `service_start` / `service_stop` — manage services
- `service_logs` — read service logs
- `db_schema` — pull the live schema into the agent's context
- `db_query` — run SQL against a service, inline or from a file
- Documentation search over PostgreSQL / TimescaleDB / Tiger Cloud docs

See [`examples/prompts.md`](examples/prompts.md) for natural-language prompts
that exercise these tools, and [`examples/schema.sql`](examples/schema.sql)
for the sample time-series schema (with a hypertable) the prompts operate on.

## Example session

> **You:** List my Tiger Cloud services and tell me which ones are running.
>
> **Agent:** *(calls `service_list`)* You have one service, `agent-db`
> (TimescaleDB, us-east-1), status READY.
>
> **You:** Create the sensor readings table from examples/schema.sql and turn it
> into a hypertable.
>
> **Agent:** *(calls `db_query` with the SQL file)* Table `sensor_readings`
> created and converted to a hypertable on `time`. Compression policy added.
>
> **You:** What was the average temperature per device over the last 24 hours?
>
> **Agent:** *(calls `db_query`)* …returns a per-device rollup using
> `time_bucket('1 hour', time)`.

## Verify it works

1. `tiger service list` shows your service as **READY**.
2. `tiger db query -c "SELECT now();"` returns a timestamp.
3. Your agent lists the Tiger MCP tools (e.g. `service_list`, `db_query`) after restart.
4. Ask the agent to run `db_schema` — it should describe your live tables.
5. The Tiger Cloud console dashboard shows the same service:
   https://console.cloud.tigerdata.com/dashboard

## Safety note

The MCP server acts with your Tiger CLI credentials. For shared or production
databases, consider read-only mode: `tiger config set read_only prod`.

## License

MIT — see [LICENSE](LICENSE).
