# Handoff — Chat Assets

*Atualizado pelo PO em 2026-12-09 (pós-Issue `#8` concluída — standby)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby.** Issue [#8](https://github.com/Hir0-0/Mushi-prototype/issues/8) concluída e fechada (`b7d5f1c`, CI verde `48361421390`, `MUSHI/00_MANIFEST/` sincronizado no Google Drive com padrão retrô `nearest-neighbor` `128×128`/`64×64` + sprites billboard 2D).
- **Próxima tarefa:**
  - Quando o Diretor subir arquivos finais no padrão retrô em `MUSHI/02_FINAL/` no Google Drive (e com CI verde na `main`): rodar `check_ready` / `integrate_all` seguindo `docs/ASSETS_SYNC.md`.
  - Após ciclos futuros do Engenheiro (`#7` Ciclo 5 / Ciclo 6): rodar `update_manifest` somente se novos arquivos placeholder forem adicionados em `assets/placeholders/`.

## Contexto importante que você precisa saber
- O chat **Bug Fix** está em janela de hardening pós-`#6`; após isso o **Engenheiro** seguirá para o **Ciclo 5 (`#7`)**.
- Todos os 5 placeholders em disco continuam com status `placeholder` no manifesto atualizado (`floor_grid`, `wall_grid`, `ceiling_grid`, `door_marker` esperados em `128x128` pixel art; `project_icon` em `512x512`).

## Restrições específicas deste ciclo
- **Regra de teste verde:** nunca integrar assets sem CI e suíte GUT headless verdes.
- **Commit:** aguardar `"aprovado"` explícito do Diretor antes de commitar.

## Referência às issues atribuídas
- Nenhuma issue `asset` aberta no momento.

## O que NÃO fazer neste ciclo
- Não alterar scripts de jogo (`systems/`, `scripts/`, `scenes/`, `ui/`), `project.godot` nem docs de PO (`docs/PO_*`, `docs/handoffs/*`).
