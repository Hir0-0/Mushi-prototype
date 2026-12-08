# Handoff — Chat Assets

*Atualizado pelo PO em 2026-12-07 (início do Ciclo 4)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby / Pronto para integração.**
  - O ciclo de Bug Fix pós-Ciclo 3 terminou em `9326118` com **CI `GUT Headless Tests` verde** (run `47903931271`).
  - Nenhum novo arquivo de placeholder foi adicionado em `assets/placeholders/` nem em `assets_manifest.json`.
- **Próxima tarefa:**
  - Assim que o Diretor subir arquivos finais em `MUSHI/02_FINAL/` no Google Drive **e** o CI na `main` estiver verde: rodar `check_ready`, validar e integrar seguindo `docs/ASSETS_SYNC.md`.
  - Ao final do **Ciclo 4 (`#3`)**: rodar `update_manifest` somente se o Engenheiro introduzir novos arquivos de placeholder em `assets/placeholders/`.

## Contexto importante que você precisa saber
- **5 placeholders catalogados em disco** (`status: placeholder`): `floor_grid`, `wall_grid`, `ceiling_grid`, `door_marker` (`1024x1024`) e `project_icon` (`512x512`).
- **6 grupos procedurais sem arquivo em `assets/`** (`docs/ASSETS_NEEDED.md` §2): barras `GameHUD`, mira central, `EnemyTarget3D`, botões `CombatHUD`, `InvestigableObject3D` e painéis `InvestigationHUD`. O Ciclo 4 tende a adicionar placeholders procedurais para módulos de sala/inventário.

## Restrições específicas deste ciclo
- **Regra de teste verde:** nunca integrar assets sem CI e suíte GUT headless verdes.
- **Serialização:** não editar `project.godot` sem coordenação prévia com o PO durante o Ciclo 4.
- **Commit:** aguardar `"aprovado"` explícito do Diretor antes de commitar.

## Referência às issues atribuídas
- Nenhuma issue aberta com label `asset` no momento.

## O que NÃO fazer neste ciclo
- Não alterar lógica de jogo, scripts de sistemas (`systems/`, `scripts/`, `scenes/main.gd`), contratos públicos nem docs de PO (`docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`, `docs/handoffs/*`).
