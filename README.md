# SaaS Support Triage AI (MVP)

Minimal Rails backend for triaging inbound support tickets into:
- `classification` (incident, billing, general)
- `priority` (high, medium, low)
- `route` (technical_support, billing_support, general_support)

`POST /triage` persists the ticket and returns JSON with those fields plus `explanation`, `confidence`, and `signals`.

Optional JSON parameter `engine`: `deterministic` (default) or `ai`. Unknown values return `400` with `errors.engine`. Selection is centralized in `Triage::EngineResolver`.

## Architecture (brief)

- **Deterministic engine**: `Triage::DeterministicEngine`
  - Rule/keyword based logic.
  - Default engine for the API.
- **AI engine**: `Triage::AiEngine`
  - Implements the same `Triage::Engine` interface.
  - Expects structured client output and validates required fields.
  - Converts client output into `TriageResult`.
- **AI client abstraction**:
  - Base: `Triage::Client` (`#classify(subject:, body:)` returns a structured Hash).
  - `Triage::AiEngine` receives an injected client.
  - **`Triage::StaticAiClient`**: local demo client (fixed structured response; no network).
  - **`Triage::OpenAiClient`**: skeleton for future real calls (`ENV["OPENAI_API_KEY"]`, injectable requester). Not wired to `POST /triage` yet; covered by offline specs only.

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

When you run the full suite, `spec/triage_evaluation_spec.rb` prints a short summary comparing the YAML fixture baseline to:

1. `engine=deterministic` (must match expectations for every case — `10/10`).
2. `engine=ai` with `Triage::StaticAiClient` — **naive by design**: it ignores subject/body and always returns the same labels (`classification: general`, `priority: medium`).

The **`ai(static): … 2/10`** lines count **classification** and **priority** matches **separately**, not joint accuracy:

- Classification is always `general`, so only cases whose expected classification is **`general`** score a hit (**2** of **10**: the two “general_*” fixtures).
- Priority is always `medium`, so only cases whose expected priority is **`medium`** score a hit (**2** of **10**: the two **`billing`** fixtures).

So **`2/10` is expected placeholder behavior**, not a bug and not a tuned model — it proves the harness runs both engines against the same tickets.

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

`engine=ai` currently uses `Triage::StaticAiClient`: a fixed, ticket-independent response used to exercise `Triage::AiEngine` without network calls or API keys. It is not meant to match the deterministic baseline.
