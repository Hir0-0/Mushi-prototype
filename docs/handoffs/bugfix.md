# Handoff — Chat Bug Fix

*Atualizado pelo PO em 2026-12-07 (início do Ciclo 4)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby.** Excelente rodada de hardening pós-Ciclo 3 + playtest concluída (`52300e2` → `9326118`), 0 issues `bug` abertas.
- **Próxima tarefa:** Aguardar o chat **Engenheiro** concluir o **Ciclo 4 (`#3` — Procedural + Inventário)** e então entrar na janela de auditoria/hardening pós-Ciclo 4 (ou antes, caso surja bug bloqueante).

## Contexto importante que você precisa saber
- O chat **Engenheiro** está iniciando o **Ciclo 4 (`#3`)**, tocando em `systems/roguelike/`, `systems/save/`, `scenes/main.gd`, `ui/` e `tests/`.
- Todos os seus 5 fixes recentes (`DialogueEngine`, `InvestigationHUD`, `ESC` em modal, trava em `VICTORY`/`DEFEAT` e atalho `F6` quick-load) foram registrados no handoff do Engenheiro como contratos a preservar.

## Restrições específicas deste ciclo
- **Evitar colisão de arquivos:** não editar nem commitar em `scenes/main.gd`, `systems/save/`, `systems/roguelike/` ou `ui/` enquanto o Engenheiro estiver executando o Ciclo 4.
- Caso surja um bug bloqueante, o PO serializará o Engenheiro antes de liberar a correção.

## Referência às issues atribuídas
- Nenhuma issue `bug` aberta no momento.

## O que NÃO fazer neste ciclo
- Não iniciar features do backlog (`#3`, `#6`, `#4`).
- Não alterar `project.godot`, `assets/`, `assets_manifest.json` nem docs de PO (`docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`, `docs/handoffs/*`).
