# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-09 (pós-Issue `#6` — standby durante hardening do Bug Fix)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby.** Issue [#6](https://github.com/Hir0-0/Mushi-prototype/issues/6) concluída e fechada (`60da5c6` → `ad985a2`, CI verde `48365620180`). O chat **Bug Fix** está ativo na janela de auditoria/hardening pós-`#6`.
- **Próxima tarefa (após fechamento do Bug Fix):**
  - **Issue [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) — Ciclo 5:** `[Ciclo 5] Estados do Mundo (Relógio por Ações + Distritos Normal/Corrompida) e Localização Híbrida (5 idiomas)`.

## Contexto importante que você precisa saber
- Não editar nem commitar arquivos enquanto o chat **Bug Fix** estiver ativo pós-`#6`.
- Quando liberado para o Ciclo 5 (`#7`), fazer `git pull origin main` (para puxar todos os fixes pós-`#6`) e apresentar primeiro a proposta técnica REA baseada em `docs/design/LEVEL_DESIGN.md` (§§2–5) e `docs/design/ART_DIRECTION.md` (§3), incluindo o bump de save `v3 -> v4` (relógio 4 blocos, estado `NORMAL`/`CORROMPIDA` por distrito e idioma).

## Restrições específicas deste ciclo
- **Fluxo obrigatório REA:** sempre apresentar proposta técnica antes de codar e aguardar `"aprovado"` antes de commitar.
- **Limite de docs:** não editar `docs/PO_*`, `docs/handoffs/*`, `assets_manifest.json` nem `project.godot`.

## Referência às issues atribuídas
- **Próxima na fila:** [#7](https://github.com/Hir0-0/Mushi-prototype/issues/7) — `[Ciclo 5] Estados do Mundo (Relógio por Ações + Distritos Normal/Corrompida) e Localização Híbrida (5 idiomas)`.
- **Futuro (Ciclo 6):** [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) — `[Mobile/UX] Joystick virtual visual dinâmico e botões touch no HUD`.

## O que NÃO fazer neste ciclo
- Não editar arquivos enquanto a janela do Bug Fix estiver aberta.
