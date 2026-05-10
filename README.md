# SaaS Support Triage AI (MVP)

Minimal Rails backend for triaging inbound support tickets into:
- `classification` (incident, billing, general)
- `priority` (high, medium, low)
- `route` (technical_support, billing_support, general_support)

`POST /triage` persists the ticket and returns JSON with those fields plus `explanation`, `confidence`, and `signals`.

Optional JSON parameter `engine`:
- `deterministic` (default) — `Triage::DeterministicEngine`
- `ai_static` — `Triage::AiEngine` + `Triage::StaticAiClient` (baseline/demo; no network)
- `ai` — `Triage::AiEngine` + `Triage::OpenAiClient` when `OPENAI_API_KEY` is set (`gpt-4o-mini`); otherwise the same static fallback as above (works offline)

Unknown `engine` values return `400` with `errors.engine`. Selection is centralized in `Triage::EngineResolver`.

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
  - **`Triage::StaticAiClient`**: fixed local response; used for `engine=ai_static` and as fallback for `engine=ai` when no API key.
  - **`Triage::OpenAiClient`**: chat completions to `gpt-4o-mini`, JSON object mode, parses the model message into the same Hash shape; used for `engine=ai` when `OPENAI_API_KEY` is present.

## Setup

```bash
mise install
mise exec -- bundle install
mise exec -- bin/rails db:prepare
```

Optional: create `.env` with `OPENAI_API_KEY=...` (see `.gitignore`; never commit secrets).

## Run server

```bash
mise exec -- bin/rails server
```

## Run specs

Offline by default (no API key required):

```bash
mise exec -- bundle exec rspec
```

Live OpenAI evaluation against the YAML fixture set (optional; makes real API calls, one request per case):

```bash
export OPENAI_API_KEY="sk-..."   # your key
mise exec -- bundle exec rspec spec/triage_evaluation_spec.rb
```

When `OPENAI_API_KEY` is unset, the evaluation example still runs but prints `ai(openai): skipped` and does not call OpenAI.

### Evaluation output

`spec/triage_evaluation_spec.rb` exercises **10 hand-written YAML cases** against the deterministic labels in that file. It is a **small regression-style check** for this repo, not a benchmark or production accuracy claim.

**Why `ai_static`:** it holds the `Triage::AiEngine` + client contract to a **known, ticket-independent** response so tests and the harness stay offline and deterministic. It is not trying to match real triage quality.

Example run (scores count **classification** matches and **priority** matches **separately** vs the fixture expectations; `ai_static` always emits the same labels, so those two lines stay at **2/10** each):

```
Evaluation summary (10 cases):
  deterministic: classification 10/10, priority 10/10
  ai(static):    classification 2/10, priority 2/10
  ai(openai):    classification 9/10, priority 8/10
```

`ai(openai)` requires `OPENAI_API_KEY` and uses `gpt-4o-mini`; numbers can shift slightly if you re-run (model, temperature 0, prompt).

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

Static AI baseline (`ai_static`):

```bash
curl -sS -X POST http://localhost:3000/triage \
  -H "Content-Type: application/json" \
  -d '{
    "subject":"Production outage",
    "body":"Users cannot login and see 500 errors",
    "engine":"ai_static"
  }'
```

OpenAI-backed AI engine (`ai`; requires `OPENAI_API_KEY` in the server environment):

```bash
export OPENAI_API_KEY="sk-..."
mise exec -- bin/rails server
```

In another terminal:

```bash
curl -sS -X POST http://localhost:3000/triage \
  -H "Content-Type: application/json" \
  -d '{
    "subject":"Production outage",
    "body":"Users cannot login and see 500 errors",
    "engine":"ai"
  }'
```

Without `OPENAI_API_KEY`, `engine=ai` uses the same fixed static client as `ai_static`.
