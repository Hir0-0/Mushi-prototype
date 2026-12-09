# Handoff — Chat Assets

*Atualizado pelo PO em 2026-12-09 (pós-Ciclo Criativo 0 — Issue `#8` pronta)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Pronto para executar a Issue [#8](https://github.com/Hir0-0/Mushi-prototype/issues/8) agora (em paralelo com o Engenheiro, sem colisão de arquivos).**
  - CI `GUT Headless Tests` na `main` está **verde** (`cc797c6`, run `48356070767`).
- **Tarefa atual (Prioridade Alta — Issue `#8`):**
  - Fazer `git pull origin main` e ler `docs/design/ART_DIRECTION.md` (§§1–2) e `docs/design/CREATIVE_CYCLES.md`.
  - Atualizar `assets_manifest.json` e `docs/ASSETS_NEEDED.md` substituindo a especificação antiga (`1024×1024 PBR` / modelos 3D) pelo padrão oficial travado:
    - **Filtragem obrigatória:** `Nearest-Neighbor` / `Point` (sem blur) + *dithering* Bayer 4×4.
    - **Texturas tileable de ambiente (`floor_grid`, `wall_grid`, `ceiling_grid`, `door_marker`):** atualizar `dimensions` de `1024x1024` para **`128x128`** (pixel art retrô tileable, *tarashikomi* orgânico em manchas/esporos).
    - **Props analógicos & ícones (inventário, 12 skills contaminadas, reagentes *Phármakon*):** **`64x64`** px.
    - **Personagens, NPCs e inimigos:** **sprites billboard 2D pixel art** (`256x256` ou dedicados com camadas emissivas para olhos compostos e glândulas de extração) — substituindo menções antigas a modelos 3D.
    - **`project_icon`:** manter `512x512` PNG alinhado à estética pixel art/noir anos 1980.
    - Atualizar a Seção 4 de `docs/ASSETS_NEEDED.md` (Equipamentos + *Phármakon* no lugar de cartas, 12 skills contaminadas, UI analógica anos 1980).
  - Rodar `sync` para atualizar `MUSHI/00_MANIFEST/` (`assets_manifest.json`, `status_report.md`, `README.md`) no Google Drive com as novas dimensões esperadas antes de receber arquivos em `02_FINAL/`.

## Contexto importante que você precisa saber
- O chat **Engenheiro** foi orientado a **não editar** `docs/ASSETS_NEEDED.md` nem `assets_manifest.json` enquanto você conclui `#8`, garantindo zero conflito de merge.
- O chat **Bug Fix** está em standby.

## Restrições específicas deste ciclo
- **Regra de teste verde:** rodar suíte GUT headless para garantir 0 regressões antes de pedir aprovação de commit.
- **Não alterar arquivos PNG placeholder existentes em disco** nesta issue (apenas especificação/dimensões esperadas no manifesto, `docs/ASSETS_NEEDED.md` e sincronização de `MUSHI/00_MANIFEST/` no Drive).
- **Commit:** aguardar `"aprovado"` explícito do Diretor antes de commitar na `main`, e fechar a Issue `#8` após o push.

## Referência às issues atribuídas
- **Ativa:** [#8](https://github.com/Hir0-0/Mushi-prototype/issues/8) — `[Assets] Alinhar manifesto, ASSETS_NEEDED.md e Drive para Pixel Art Retrô (nearest-neighbor 128x128/64x64) + Billboards 2D`.

## O que NÃO fazer neste ciclo
- Não alterar scripts de jogo (`systems/`, `scripts/`, `scenes/`, `ui/`), `project.godot` nem docs de PO (`docs/PO_*`, `docs/handoffs/*`, `docs/GDD.md`, `docs/ROADMAP.md`).
- Não integrar arquivos de `02_FINAL/` nesta tarefa (a menos que o Diretor solicite explicitamente após atualizar as regras de dimensão).
