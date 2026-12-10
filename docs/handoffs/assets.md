# Handoff — Chat Assets

*Atualizado pelo PO em 2026-12-10 (Demo MVP — Frente C `Issue #11`)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Pronto para executar a Frente C — Parte 1 (`Issue #11`)** assim que o Diretor disparar (100% sequencial, sem concorrência).
- **Tarefa atual (Prioridade Alta — Issue [#11](https://github.com/Hir0-0/Mushi-prototype/issues/11)):**
  - Fazer `git pull origin main` (`fcc1d4f` + handoffs de PO, CI verde) e ler `docs/design/DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`.
  - **Passo 1 — Google Drive (`MUSHI/`):** criar subpasta faltante `weapons/` dentro de `01_PLACEHOLDERS/` e `02_FINAL/` (para os 4 viewmodels de 1ª pessoa do Lote 4: `vm_flashlight.png`, `vm_crowbar.png`, `vm_revolver_38.png`, `vm_extraction_kit.png`) e registrar os novos IDs de pasta em `docs/ASSETS_SYNC.md`.
  - **Passo 2 — Manifesto e Docs (`assets_manifest.json` + `docs/ASSETS_NEEDED.md`):** catalogar o pacote fechado da Demo MVP com `repo_path`, `drive_final`, `format`, `dimensions` e `notes` exatas:
    - **Lote 1 (9 texturas `128×128` `Nearest-Neighbor` em `02_FINAL/environment/`):** `env_asphalt_wet.png`, `env_wood_bar_floor.png`, `env_wood_bar_wall.png`, `env_concrete_coop_floor.png`, `env_corrugated_metal_wall.png`, `env_forest_mud_roots.png`, `env_bark_pine_moss.png`, `env_door_wood_analog.png`, `env_door_metal_coop.png` (mantendo compatibilidade/transição com os 4 placeholders antigos `floor_grid`, `wall_grid`, `ceiling_grid`, `door_marker` até as salas da Frente A entrarem).
    - **Lote 2 (7 billboards 2D `256×256`):** `spr_martha_bar.png`, `spr_clara_bar.png`, `spr_sheriff_graves.png`, `spr_npc_sam_store.png`, `spr_enemy_worker_stage3.png` (`02_FINAL/character/`) e `spr_fern_sword_cross.png`, `spr_flora_night_biolum.png` (`02_FINAL/environment/`).
    - **Lote 3 (4 retratos noir `128×128` em `02_FINAL/ui/`):** `por_john_mercer.png`, `por_martha.png`, `por_clara.png`, `por_sheriff_graves.png`.
    - **Lote 4 (4 viewmodels `256×256` em `02_FINAL/weapons/`):** `vm_flashlight.png`, `vm_crowbar.png`, `vm_revolver_38.png`, `vm_extraction_kit.png`.
    - **Lote 5 (2 bases de UI em `02_FINAL/ui/`):** `ui_notebook_paper.png` (`256×256`) e `ui_reticle_sheet.png` (`80×16` ou `64×64` — padronizar claramente na nota para validação).
    - **Lote Áudio (`.ogg` CC0 em `02_FINAL/audio/`):** catalogar todos os arquivos listados na §8 de `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md` (14 `.ogg` + opcional `sfx_step_concrete.ogg` para cobrir as 4 superfícies de `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md` §5.3).
  - **Passo 3 — Sincronizar Drive (`sync`):** subir `assets_manifest.json`, `status_report.md` e `README.md` atualizados em `MUSHI/00_MANIFEST/`.
- **Próxima tarefa (Parte 2 — após o Diretor gerar/subir os arquivos):** rodar `check_ready` / `integrate_all` integrando os lotes de `MUSHI/02_FINAL/` com GUT headless verde.

## Restrições específicas deste ciclo
- **Regra de teste verde:** rodar GUT headless antes de pedir aprovação de commit.
- **Padronizar `repo_path` determinísticos** (ex.: `assets/demo/<categoria>/<arquivo>` ou `assets/final/...` — documentar claramente no manifesto para o Engenheiro consumir na Frente A `#9` e Frente B `#10`).
- **Commit:** aguardar `"aprovado"` explícito do Diretor antes de commitar na `main`. (Deixar a Issue `#11` aberta até a integração dos lotes finais, ou registrar Parte 1 concluída via comentário na issue.)

## Referência às issues atribuídas
- **Ativa:** [#11](https://github.com/Hir0-0/Mushi-prototype/issues/11) — `[Demo MVP — Frente C] Expandir Manifesto, ASSETS_NEEDED.md e Google Drive para Pacote Fechado da Demo (26 Visuais + 12 Áudios CC0)`.

## O que NÃO fazer neste ciclo
- Não alterar scripts de jogo (`systems/`, `scripts/`, `scenes/`, `ui/`), `project.godot`, `docs/design/*` nem docs de PO (`docs/PO_*`, `docs/handoffs/*`, `docs/GDD.md`, `docs/ROADMAP.md`).
