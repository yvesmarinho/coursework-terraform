# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Visão Geral do Projeto

**Projeto**: `coursework-terraform`
**Descrição**: Treinamento em Terraform
**Domínio**: infrastructure | **Linguagem**: python
**Criado em**: 2026-08-19T15:34:23Z

> **Estado atual**: projeto ainda em fase de scaffold/treinamento — não há `src/` nem `pyproject.toml` ainda. O conteúdo real hoje é (1) o material de treinamento Terraform em Markdown na raiz/`docs/` e (2) o tooling Python de sessão/memória em `scripts/`. Os targets do `Makefile` (`test`, `lint`, `format`, `build`, `dev`) são placeholders (`@echo "..."`) — ainda não fazem nada; não assumir que "rodam" algo real até serem implementados.

## Comandos Frequentes

```bash
# Rituais de sessão (CLI unificado em scripts/session-manager.py)
uv run scripts/session-manager.py start     # início de sessão
uv run scripts/session-manager.py recover   # recuperar contexto de sessão anterior
uv run scripts/session-manager.py status
uv run scripts/session-manager.py end       # encerramento + scan de segurança
# saída em JSON compacto por padrão (para reduzir tokens); usar --human para texto legível

# Memória persistente do projeto (FTS5, scripts/lib/memory.py)
uv run scripts/mem_save.py ...
uv run scripts/mem_search.py "termo de busca"
uv run scripts/mem_context.py ...

# Carregar variáveis MCP de .secrets/.env
make mcp

# Smoke test do sistema de memória
uv run scripts/test_memory_smoke.py
```

## Ambiente

- Python 3.12+ gerenciado por `uv` (ainda sem `pyproject.toml` — criar ao introduzir o primeiro código de aplicação real)
- Scripts hoje são executados diretamente com `uv run scripts/<nome>.py`

## Arquitetura — Tooling de Sessão/Memória (`scripts/`)

Todo o código funcional do repositório hoje vive aqui; é o motor por trás dos comandos `session-*` e das skills `session-start`/`session-end`/`session-manager`:

- **`scripts/session-manager.py`** — CLI único que despacha para `scripts/lib/session_workflow.py` (`run_start`, `run_recover`, `run_status`, `run_end`, `run_security_scan`). Ponto de entrada para todos os rituais de sessão.
- **`scripts/lib/session_context.py`**, **`session_docs.py`** — geram/leem os artefatos em `docs/SESSIONS/YYYY-MM-DD/` (recovery, daily activities, final status).
- **`scripts/lib/session_security.py`** — scan de segurança executado no `run_end` (verifica segredos antes de fechar a sessão).
- **`scripts/lib/git_session.py`**, **`git_validators.py`** — validam estado do git (branch correta, sem commits diretos em `main`/`master`, etc.) como parte do ciclo de sessão.
- **`scripts/lib/memory.py`** — `MemoryStore`: sistema de memória persistente do projeto. Fonte da verdade em `.memory/memories/**/*.md` (versionável); índice de busca em `.memory/index/memory.db` (SQLite FTS5, gitignored, reconstruível). Exposto via `scripts/mem_save.py`, `scripts/mem_search.py`, `scripts/mem_context.py`.
- **`scripts/lib/search.py`**, **`scripts/lib/sanitize.py`**, **`scripts/lib/chat_capture.py`** — suporte a `session-search.py`/`session-chat.py` (indexação e sanitização de conteúdo de sessão antes de persistir).
- Este sistema de memória em `.memory/` é **local ao repositório** e distinto do vault Obsidian de memória pessoal do usuário (referenciado nas regras globais) — não confundir os dois.

## Estrutura do Projeto

```
coursework-terraform/
├── .claude/            # Claude Code: commands e skills (speckit.*, session-*)
├── .specify/            # SpecKit: templates, workflows, constitution
├── .secrets/            # Credenciais locais (não versionado, chmod 700)
├── .memory/              # Memória persistente do projeto (FTS5, ver acima)
├── .vscode/             # VS Code: settings, MCP, extensions
├── docs/                # Documentação (INDEX, TODO, SESSIONS, arquitetura, decisões)
├── graphify-out/         # Grafo de conhecimento do codebase (graphify)
├── scripts/              # Todo o código funcional atual (ver Arquitetura acima)
│   └── lib/               # Módulos internos usados pelos CLIs em scripts/
└── objetivo.yaml         # Manifesto Spec-Driven Design (gates/pré-requisitos SpecKit)
```

`src/` referenciado em outras seções deste arquivo ainda não existe — será criado quando código de aplicação/Terraform real for adicionado.

## Sessões de Trabalho

Documentar atividades em `docs/SESSIONS/YYYY-MM-DD/`:
- `SESSION_RECOVERY_YYYY-MM-DD.md` — contexto inicial
- `DAILY_ACTIVITIES_YYYY-MM-DD.md` — log incremental
- `FINAL_STATUS_YYYY-MM-DD.md` — estado ao encerrar

Preferir os comandos `uv run scripts/session-manager.py ...` (ou as skills `session-start.`/`session-end.`) a criar esses arquivos manualmente — o tooling já sabe o formato e os campos esperados.

## SpecKit

Este projeto usa SpecKit (`.specify/`) para o fluxo spec-driven: `objetivo.yaml` é o manifesto raiz de pré-requisitos; `.specify/memory/constitution.md` guarda princípios do projeto; specs/plans/tasks seguem os templates em `.specify/templates/`. As skills `speckit-*` (constitution → specify → clarify → plan → tasks → analyze → implement) orquestram esse fluxo — usar essa ordem em vez de editar os artefatos manualmente quando possível.

## Regras de Desenvolvimento

- Nunca commitar arquivos em `.secrets/`
- Seguir Conventional Commits: `feat`, `fix`, `docs`, `chore`, etc.
- Credenciais HTTP sempre via Python + requests (nunca curl com tokens)

<!-- SPECKIT START -->
For additional context about technologies to be used, project structure,
shell commands, and other important information, read the current plan
<!-- SPECKIT END -->
