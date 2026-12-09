# Handoff — Chat Bug Fix

*Atualizado pelo PO em 2026-12-09 (pós-Ciclo 4 & Ciclo Criativo 0)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby.** Excelente rodada de **10 fixes pós-Ciclo 4** concluída (`e0c7c3f` → `1207f92`), CI verde (`48145485164`), 0 issues `bug` abertas.
- **Próxima tarefa:** Aguardar o chat **Engenheiro** concluir a próxima entrega (**Issue `#6` revisada** ou **Ciclo 5 `#7`**) para iniciar a próxima rodada de auditoria e hardening (ou antes, se surgir bug bloqueante).

## Contexto importante que você precisa saber
- Os 10 documentos oficiais de design foram publicados em `docs/design/` (`cc797c6`), revisando regras de combate (`GAMEPLAY.md`: Equipamentos + *Phármakon*, Carapaça & Exposição, Sanidade `50%/30%`, 12 skills contaminadas) e estados do mundo (`LEVEL_DESIGN.md` + `ART_DIRECTION.md`).
- O chat **Assets** está atuando em `#8` (`assets_manifest.json` + `docs/ASSETS_NEEDED.md`) e o chat **Engenheiro** atuará em `#6` / `#7` (`systems/combat/`, `systems/investigation/`, `systems/save/`, `scenes/main.gd`, `ui/`).

## Restrições específicas deste ciclo
- **Evitar colisão:** não editar nem commitar em `systems/`, `scenes/main.gd`, `ui/`, `assets_manifest.json` ou `docs/` enquanto Engenheiro (`#6`/`#7`) e Assets (`#8`) estiverem ativos.

## Referência às issues atribuídas
- Nenhuma issue `bug` aberta no momento.

## O que NÃO fazer neste ciclo
- Não iniciar features de backlog (`#6`, `#7`, `#4`) nem tarefas de manifesto (`#8`).
- Não alterar `project.godot`, `assets/`, `assets_manifest.json` nem docs de PO (`docs/PO_*`, `docs/handoffs/*`).
