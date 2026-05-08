# SaaS Support Triage AI - Next Steps

## Current state

The app has:
- Rails 8 backend
- Ticket model
- deterministic triage engine
- AI engine boundary
- static AI client
- engine selection via endpoint
- persisted triage fields
- RSpec coverage
- evaluation dataset
- README

## Working rules

For every task:
1. Read `.cursor/rules/project.mdc`
2. Keep changes small
3. Explain planned files before editing
4. Run relevant specs
5. Show changed files
6. Suggest one commit message
7. Do not add dependencies unless required
8. Do not add UI, Hotwire, JS, Docker, CI, or background jobs unless explicitly requested

## Next milestone

Add real AI provider support safely.

## Task 1 - Provider interface

Goal:
Create a clean provider/client boundary before using a real API.

Requirements:
- keep `Triage::AiEngine` unchanged if possible
- add a provider/client abstraction for real LLM clients
- define expected structured response format
- keep `Triage::StaticAiClient` as local/demo client
- add specs
- no external API call yet

## Task 2 - OpenAI client skeleton

Goal:
Prepare a real OpenAI client without making network calls in tests.

Requirements:
- use ENV for API key
- do not hardcode secrets
- client should return structured hash compatible with `Triage::AiEngine`
- add tests with fake/stubbed HTTP/client behavior
- handle missing API key clearly
- do not call real API in specs

## Task 3 - Engine selection cleanup

Goal:
Make engine selection explicit and easy to extend.

Requirements:
- avoid controller knowing too much
- consider small resolver/factory object
- keep endpoint response unchanged
- add specs for deterministic, static AI, unknown engine

## Task 4 - Evaluation comparison

Goal:
Compare deterministic and AI-like engines on the fixture dataset.

Requirements:
- add simple evaluation runner/spec
- report classification/priority matches
- keep output simple
- no dashboards yet

## Stop conditions

Stop and ask before:
- adding new gems
- adding external API calls
- changing database schema
- changing public endpoint response
- adding UI
- adding background jobs
