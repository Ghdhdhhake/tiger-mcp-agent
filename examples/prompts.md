# Example prompts for your Tiger-connected agent

Each prompt below maps to Tiger MCP tools the agent calls on your behalf.
They assume the setup in the [README](../README.md) is complete.

## Service management

- "List my Tiger Cloud database services and their status."
- "Show me the details and recent logs of my `agent-db` service."
- "Create a new Tiger Cloud service called `staging-db`."
- "Stop the `staging-db` service — I don't need it overnight."

## Schema and data

- "Show me the schema of `agent-db` and explain each table."
- "Run the SQL in examples/schema.sql against `agent-db`."
- "Convert `sensor_readings` into a hypertable on the `time` column and add a compression policy."
- "What was the average temperature per device over the last 24 hours? Use hourly buckets."
- "Which device reported the highest humidity today?"

## Design help (built-in skills + docs search)

- "I'm designing a schema for IoT sensor data at ~1M rows/day. Should I use a hypertable? What chunk interval do you recommend?"
- "Search the TimescaleDB docs for how continuous aggregates work, then write one that keeps hourly rollups of `sensor_readings`."
- "Review my schema and suggest indexing or schema improvements based on the actual data."

## Ground rules worth giving the agent

- "Always show me the SQL before running anything that writes or deletes."
- "Work read-only against production services."
