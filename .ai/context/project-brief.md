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

Likely domain objects:
- Ticket
- TriageResult
- TriageService
- AiTriageClient later

Current stack:
- Ruby 3.4.9
- Rails 8.1.x
- SQLite locally
- RSpec planned
- no JavaScript
- no Hotwire
- no Action Cable
- no Active Storage
