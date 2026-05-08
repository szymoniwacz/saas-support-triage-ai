# SaaS Support Triage AI (MVP)

Minimal Rails 8 API for triaging inbound support tickets into:
- `classification` (incident, billing, general)
- `priority` (high, medium, low)
- `route` (technical_support, billing_support, general_support)

The endpoint persists the ticket and returns a structured triage result.

## Architecture (brief)

- **Deterministic engine**: `Triage::DeterministicEngine`
  - Rule/keyword based logic.
  - Default engine for the API.
- **AI engine**: `Triage::AiEngine`
  - Implements the same `Triage::Engine` interface.
  - Expects structured client output and validates required fields.
  - Converts client output into `TriageResult`.
- **AI client abstraction**:
  - `Triage::AiEngine` receives an injected client object (`#classify`).
  - Current MVP client is `Triage::StaticAiClient` (local, fixed response; no external API calls).

## Setup

```bash
mise install
mise exec -- bundle install
mise exec -- bin/rails db:prepare
```

## Run server

```bash
mise exec -- bin/rails server
```

## Run specs

```bash
mise exec -- bundle exec rspec
```

## API examples

Default deterministic engine:

```bash
curl -sS -X POST http://localhost:3000/triage \
  -H "Content-Type: application/json" \
  -d '{
    "subject":"Production outage",
    "body":"Users cannot login and see 500 errors"
  }'
```

Explicit AI engine:

```bash
curl -sS -X POST http://localhost:3000/triage \
  -H "Content-Type: application/json" \
  -d '{
    "subject":"Production outage",
    "body":"Users cannot login and see 500 errors",
    "engine":"ai"
  }'
```

`engine=ai` currently uses a local static AI client (`Triage::StaticAiClient`) for deterministic demo responses and does not call external providers.
