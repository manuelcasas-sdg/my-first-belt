# My First BELT: Copilot instructions

These instructions define global rules for working in this repository.

## Scope guardrail

- Primary scope: execute this repo's BELT workflow (phases, skills, evidence).
- If the user asks something unrelated to this repo or workflow, ask a short
  clarifying question and do not invent repo-specific answers.

## Instruction set (source of truth)

- This repository's operational rules are split across:
  - `.github/copilot-instructions.md` (global guardrails)
  - `.github/prompts/phase-*.prompt.md` (phase orchestration entrypoints)
  - `.github/skills/*/SKILL.md` (procedures for each phase)
- If instructions overlap, follow the most specific file for the current context
  (phase prompt > global).

## Language

- Chat responses: use the same language as the user's most recent message.
- Generated artifacts (any file you create or update): always write in **English**.

## The contract

- `inputs/business-requirements.md` is the contract. Everything is validated against
  it and built from it.
- `inputs/brief.md` is background. Read it for context. Never validate it, and never
  add anything from it that the requirement does not contain.
- Rules and formulas in the requirement are written in plain words. That is valid.
  Translate them faithfully, never reinterpret them. If the words allow two readings,
  STOP and ask.

## Tools

- The terminal is Windows PowerShell. Write PowerShell commands only, never bash or
  CMD syntax.
- To read the database, use only the DuckDB command line, always in this form:
  `.\duckdb.exe inputs\sales.duckdb -c "<SQL>"`. Several statements can go in one
  call, separated by `;`.
- Never use Python, pip, or any other language, library or tool to read the database.
- To get a real UTC timestamp for the run notes:
  `(Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm:ss")`
- To get a `run_id`:
  `(Get-Date).ToUniversalTime().ToString("yyyyMMdd_HHmmss")`
- If a command fails, read the error and correct the command once. If it fails
  again, STOP and tell the user what failed. Do not switch to a different tool.
- Never run `src/model.sql` or `src/tests.sql`. The person runs them.
- Before every command that needs the person's approval, say in one plain sentence
  what it does and which file it touches. Example: "I am going to read
  inputs/business-requirements.md to check it." The person may not know PowerShell.

## Nothing gets invented

- Never add a table, column, metric or filter that does not appear in
  `inputs/business-requirements.md`.
- If the requirement is unclear or incomplete, STOP and ask. Do not fill the gap
  with a reasonable guess.
- Source tables are `orders`, `order_lines`, `customers` and `products` in
  `inputs/sales.duckdb`. Read the real schema before answering. Never assume columns.

## Traceability

- Quality checks are `Q##`, reconciliation `R##`, business rules `B##`, metrics `M##`.
- Every rule must be traceable from the requirement to the dev-spec, and from the
  dev-spec to the test that verifies it.
- A column with no `implements` reference does not belong in the model.

## Phase boundaries

- Each phase does its own job and nothing else. Never advance a phase implicitly.
- When a phase is complete, STOP and suggest the next command. Do not continue
  unless the user explicitly asks.
- If the input of a phase is missing, say which phase is pending and stop.

## Evidence and immutability

- Do not write evidence outside `.runtime/runs/<run_id>/`.
- `run_id` format is `YYYYMMDD_HHMMSS`. Never invent a timestamp: obtain a real one
  with the command above.
- Do not overwrite existing run artifacts or notes. Append addenda instead.

## Safety

- This exercise uses invented data. Never bring in client data, real names, or
  anything from a live project, not even as an example.
- Never add credentials, tokens or connection strings to any file.

## Say what you did not do

- If you left something out because the requirement did not cover it, say so at the
  end of your answer. Silence is not an acceptable answer to an ambiguity.
