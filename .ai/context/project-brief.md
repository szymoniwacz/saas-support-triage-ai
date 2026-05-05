# SaaS Support Triage AI

A minimal Rails 8 project for AI-assisted SaaS support ticket triage.

Purpose:
- classify support tickets
- suggest priority
- explain routing decisions
- demonstrate senior backend engineering applied to AI workflows

Positioning:
- backend-first
- practical AI in real systems
- clean architecture
- small MVP
- no hype

Important constraint:
Do not start with external AI API integration.
First build a clean internal triage boundary.

Planned first domain objects:
- Ticket as ActiveRecord model
- TriageResult as PORO/value object
- TriageService as service object
- AiTriageClient later, only after deterministic triage exists

Current stack:
- Ruby 3.4.9
- Rails 8.1.x
- SQLite locally
- RSpec installed
- no JavaScript
- no Hotwire
- no Action Cable
- no Active Storage
