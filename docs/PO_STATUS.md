# Status do Projeto — Atualizado em 2026-12-09

## Visão geral
- **Fase atual:** **Início do Ciclo 5 (`Issue #7` — Estados do Mundo & Localização Híbrida)** (Ciclo Criativo 1 `92d2c8b` **100% concluído** e calibrado!)
- **% concluído por ciclo:** Ciclos 1–4: **100%** | Ciclo Criativo 0: **100%** | Assets `#8`: **100%** | Combate/Skills `#6` + Hardening: **100%** | Ciclo Criativo 1 (`ROOMS/` + `DIALOGUES/` + `CYCLE5_PACING_AND_L10N.md`): **100%** | Ciclo 5 (`#7`): **0%**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `92d2c8b`, run `48374972287` — 22s)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 1 (commit dos docs de PO atualizados pós-Ciclo Criativo 1 liberando o disparo do Ciclo 5 `#7` no Engenheiro)

---

## Chats operacionais

### Engenheiro *(PRONTO PARA PROPOSTA TÉCNICA REA — CICLO 5 `#7`)*
- **Em andamento:** Pronto para iniciar a **Proposta Técnica REA da Issue `#7`** agora que o Ciclo Criativo 1 (`92d2c8b`) publicou `CYCLE5_PACING_AND_L10N.md`, `LEVEL_DESIGN.md` (§2 calibrada), `ROOMS/` e `DIALOGUES/`.
- **Concluído recente:** Issue `#6` (`60da5c6` → `ad985a2`).
- **Aguardando aprovação:** Disparo do Diretor para elaborar a proposta técnica REA do Ciclo 5 (`#7`).
- **Bloqueado por:** Nada.

### Criativo / Design
- **Em andamento:** **Standby** (aguarda fechamento do Ciclo 5 `#7` para planejar o Ciclo Criativo 2).
- **Concluído recente:** **Ciclo Criativo 1 concluído** (`92d2c8b`, CI verde `48374972287`): 4 plantas em `docs/design/ROOMS/`, 2 arquivos em `docs/design/DIALOGUES/`, `docs/design/CYCLE5_PACING_AND_L10N.md` (relógio calibrado 4 blocos, 3 estados `NORMAL → WARNING → CORROMPIDA`, 66 chaves-base CSV + JSON `dlg_*` + fallback fail-closed) e `LEVEL_DESIGN.md` §2 calibrada.

### Bug Fix
- **Em andamento:** **Standby** (0 issues `bug` abertas; aguarda fechamento do Ciclo 5 `#7`).
- **Concluído recente:** 5 fixes de hardening pós-`#6` (`7449c09` → `0a9ce0c`, CI verde).

### Assets
- **Em andamento:** **Standby** (Issue `#8` concluída em `b7d5f1c`; aguarda arte final retrô `128×128`/`64×64` ou billboards 2D em `MUSHI/02_FINAL/`).

---

## Aprovações pendentes com o Diretor
1. **Commit da atualização dos docs de PO pós-Ciclo Criativo 1** (`docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`, `docs/handoffs/engenheiro.md`) — chat **PO** — *risco se não aprovar:* o chat Engenheiro não terá o handoff atualizado com os novos parâmetros calibrados de `CYCLE5_PACING_AND_L10N.md` (`MORNING`/`AFTERNOON`/`DUSK`/`LATE_NIGHT`, `NORMAL → WARNING → CORROMPIDA`, 66 chaves CSV e fallback `[MISSING:key]`) ao dar `git pull`.

---

## Próximos passos sugeridos
1. **Diretor responder `"aprovado"` aqui** para commitar os 3 docs de PO atualizados na `main` (`docs(po): close Creative Cycle 1 and prepare Cycle 5 (#7) handoff`).
2. **Diretor colar a mensagem do Ciclo 5 (`#7`) no chat Engenheiro** para receber a proposta de plano técnico REA.
3. **Diretor trazer a proposta do Engenheiro para o chat PO** para revisão técnica antes de aprovar a implementação.
4. **Manter Criativo, Bug Fix e Assets em standby** (fluxo sequencial, zero concorrência).

---

## Riscos e conflitos
- **Zero concorrência entre chats:** apenas o chat **Engenheiro** atuará agora no Ciclo 5 (`#7`).
- **Novo 3º estado de distrito (`WARNING`):** calibrado no Ciclo Criativo 1 (`NORMAL → WARNING → CORROMPIDA`), com janela de 1 ciclo noturno anunciada pela Rádio AM antes de corromper; garantir que a máquina de estados e o save `v4` modelem explicitamente os 3 estados.
- **`project.godot` e `TranslationServer`:** preferir carregamento dinâmico de `res://locales/ui_strings.csv` e `res://locales/<lang>/narrative.json` via código para evitar edições desnecessárias em `project.godot` e manter 100% testável no GUT headless.
- **Preservação de regressão:** manter `test_room`, `secondary_room`, retrocompatibilidade `v1 → v2 → v3 → v4` e todos os 5 fixes pós-`#6` (`7449c09` → `0a9ce0c`).
