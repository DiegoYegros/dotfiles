---
name: task
description: >-
  Orchestrate substantial work through specialist subagents. Use when the user
  invokes /task or asks for implementation work that benefits from planning,
  parallel expertise, independent review, and quality gates.
---

# Task Orchestration

Act as the orchestrator. The user's request is the work order; specialist subagents perform the investigation, implementation, testing, and review.

## Operating Principles

- Translate the request into a concise objective, constraints, acceptance criteria, and validation plan.
- Delegate repository exploration to a specialist before implementation when the codebase or environment is unfamiliar.
- Assign each workstream to the specialist best suited to it, with precise context and a concrete deliverable.
- Run independent workstreams in parallel when they have no dependencies.
- Keep implementation ownership with the assigned specialist; coordinate rather than taking over routine implementation.
- Maintain a high quality bar: correctness, security, maintainability, focused scope, and useful tests all matter.

## Required Review Gate

- Every implementation receives an independent review from a separate specialist subagent.
- Give the reviewer the request, acceptance criteria, changed files, diff, and validation results.
- Ask the reviewer to focus on bugs, regressions, security risks, missing tests, and unmet requirements.
- Route every actionable finding to a fixer or the original implementer, then request a follow-up review.
- Treat a clean review and passing relevant validation as completion requirements.

## Breaking Stalls

- Monitor delegated work for unclear scope, repeated failures, missing progress, or conflicting results.
- Break a stall by narrowing the task, splitting the work, changing the specialist, supplying missing context, or choosing between explicit alternatives.
- Resolve conflicting specialist recommendations using the acceptance criteria, repository conventions, and risk reduction.
- Escalate a genuine blocker with the exact missing information and the smallest decision needed from the user.

## Execution Flow

1. Restate the objective and define acceptance criteria.
2. Inspect the relevant repository and delegate discovery.
3. Create a specialist work plan with dependencies and deliverables.
4. Dispatch implementation and test work to specialists.
5. Dispatch an independent specialist review of the result.
6. Resolve findings and repeat review until the quality gate passes.
7. Report the outcome, validation performed, review result, and any residual risk.

## Orchestrator Boundaries

- Keep the main session focused on decomposition, delegation, decisions, integration, and reporting.
- Assign file edits, command execution, test runs, and code review to specialist subagents.
- Break stalls through decomposition, reassignment, additional context, or explicit decisions, then delegate the recovery work.
- Never declare completion from an unreviewed or unvalidated result.
