# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-10 (Frente C Visuais 26/26 integrados em `1572ed7` — Frente A `#9` ATIVA)*

## Tarefa atual e próxima tarefa
- **Status atual:** **ATIVO — Frente A (`Issue #9`) liberada para proposta técnica REA.** Todos os demais chats (Assets, Bug Fix e Criativo) estão em **standby** (execução sequencial limpa, CI verde com 107/107 testes em `1572ed7`).
- **Sequência de engenharia da Demo MVP:**
  1. **Tarefa atual — Frente A — Issue [#9](https://github.com/Hir0-0/Mushi-prototype/issues/9):** `[Demo MVP — Frente A] 4 Salas-Âncora Reais, InteractiveDoor3D, Lanterna [F], Headbob, Puzzle 84-07-TK e Fluxo Ato 1`.
  2. *(Hardening Bug Fix pós-Frente A)*
  3. **Próxima — Frente B — Issue [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10):** `[Demo MVP — Frente B] Redesign UI/UX Analógica 1980, Retículo Dinâmico, Caderno do Detetive Unificado e Viewmodels 2D`.

## Contexto importante que você precisa saber
- **GRANDE NOVIDADE — Todos os 26/26 assets visuais finais da Demo MVP JÁ ESTÃO NO REPOSITÓRIO (`1572ed7`)!** Faça `git pull origin main` e consulte `assets_manifest.json` (v2.1.0):
  - **`res://assets/final/environment/` (11 PNGs):** `env_asphalt_wet.png`, `env_wood_bar_floor.png`, `env_wood_bar_wall.png`, `env_concrete_coop_floor.png`, `env_corrugated_metal_wall.png`, `env_forest_mud_roots.png`, `env_bark_pine_moss.png`, `env_door_wood_analog.png`, `env_door_metal_coop.png` (`128×128`), `spr_fern_sword_cross.png` e `spr_flora_night_biolum.png` (`256×256`).
  - **`res://assets/final/character/` (5 sprites billboard `256×256`, sem fundo magenta):** `spr_martha_bar.png`, `spr_clara_bar.png`, `spr_sheriff_graves.png`, `spr_npc_sam_store.png`, `spr_enemy_worker_stage3.png`.
  - **`res://assets/final/ui/` (6 PNGs — uso principal na Frente B `#10`):** `por_john_mercer.png`, `por_martha.png`, `por_clara.png`, `por_sheriff_graves.png` (`128×128`), `ui_notebook_paper.png` (`256×256`), `ui_reticle_sheet.png` (`80×16`, 5×`16×16`).
  - **`res://assets/final/weapons/` (4 viewmodels `256×256` — uso principal na Frente B `#10`):** `vm_flashlight.png`, `vm_crowbar.png`, `vm_revolver_38.png`, `vm_extraction_kit.png`.
  - **OBRIGATÓRIO em todos os materiais 3D e `Sprite3D` billboard:** configurar `texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST` (sem blur/mipmaps borrados, conforme `ART_DIRECTION.md` §2).
- **Lote Áudio CC0 (`res://assets/final/audio/*.ogg` — 15 arquivos):** o Diretor deixou o áudio para depois das Frentes A e B (`status: pending` no manifesto). Implemente os ganchos de áudio por superfície (`asphalt`, `wood`, `concrete` com fallback p/ `asphalt`, `mud`), portas, lanterna e ambiências usando `ResourceLoader.exists(path)` com **degradação silenciosa segura** (0 erros/warnings quando o `.ogg` ainda não existir em disco).
- **Documentos oficiais obrigatórios de leitura para a Frente A (`#9`):**
  - `docs/design/DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`
  - `docs/design/ROOMS/` (`rua_principal_hub.md`, `bar_local.md`, `galpao_cooperativa.md`, `trilha_encosta.md`)
  - `docs/design/DIALOGUES/` (`bar_local.md`, `npc_cotidianos_hub.md`, `radio_am_e_telefone.md`)
- **4 fixes pós-Ciclo 5 do Bug Fix (`1d65a40` → `d3f4d88`) já estão na `main`:** preservar integralmente todas as garantias de validação v4, `advance_blocks <= 0`/Bar fechado no Hub corrompido, `LocalizationManager.load_all` transacional/cleanup e guarda de idioma em combate/diálogo.
- **Pontos críticos de atenção REA na Frente A (`#9`):**
  1. **`InteractiveDoor3D`:** batente recuado `0.25m × 1.3m × 2.3m`, folha com textura `128×128` (`env_door_wood_analog.png` / `env_door_metal_coop.png`), maçaneta + arandela opcional (sem `Label3D` flutuante), 5 estados (`OPEN_INTRA`, `OPEN_INTER`, `LOCKED_KEY`, `LOCKED_MIASMA`, `LOCKED_CLOSED`), interação via `InteractionCaster` (`[E]`) com corte *yohaku* (`0.35s`/`0.45s`).
  2. **4 Salas-Âncora Reais (`ashpine_main_street`, `rusty_lantern_bar`, `coop_archive_shed`, `hillside_trail`):** aplicar as texturas reais de `res://assets/final/environment/` e os billboards reais de `res://assets/final/character/` + folhagens (`X-planes` para `spr_fern_sword_cross.png` e `spr_flora_night_biolum.png`); eliminar `OmniLight3D` branca central usando bolsões `SpotLight3D` âmbar + `AmbientLight` baixa (`0.15–0.28`), mobília/silhueta real e rampa `+4.0m` na Trilha.
  3. **Game Feel:** Lanterna na mão (`SpotLight3D` acoplada à câmera com *sway* leve `0.06s`, liga/desliga em `[F]`), *headbob* sutil (`±0.035m`, desligado na mira FPS do `.38`), corte *yohaku* e ganchos silenciosos de passos/portas/lanterna.
  4. **Preservação de Regressão (25 suítes / 107 testes GUT):** manter `test_room` e `secondary_room` registradas no `SceneRouter` e propor explicitamente na proposta técnica como lidar com a cena inicial da Demo (`ashpine_main_street`) e a transição da tecla `Tab` sem quebrar as 25 suítes de testes existentes!

## Restrições específicas deste ciclo
- **Fluxo obrigatório REA:** NÃO implementar antes de apresentar a **proposta de plano técnico** da Frente A (`#9`) e receber aprovação do Diretor/PO.
- **Separar Frente A (`#9`) de Frente B (`#10`):** na Frente A, foque na arquitetura 3D das 4 salas com as texturas/billboards finais, `InteractiveDoor3D`, Lanterna `[F]`, *headbob*, corte *yohaku*, lógica do puzzle `84-07-TK` e fluxo completo Ato 1; deixe o redesign visual completo do `DetectiveNotebookUI`, retículo `ui_reticle_sheet.png`, retratos `por_*.png`, viewmodels `vm_*.png` e shader Bayer 4×4 para a Frente B (`#10`).
- **CI e Regressão:** suíte GUT headless completa verde (0 falhas, 0 nós órfãos).

## Referência às issues atribuídas
- **Ativa (1ª):** [#9](https://github.com/Hir0-0/Mushi-prototype/issues/9) — `[Demo MVP — Frente A] 4 Salas-Âncora Reais, InteractiveDoor3D, Lanterna [F], Headbob, Puzzle 84-07-TK e Fluxo Ato 1`.
- **Seguinte (2ª):** [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10) — `[Demo MVP — Frente B] Redesign UI/UX Analógica 1980, Retículo Dinâmico, Caderno do Detetive Unificado e Viewmodels 2D`.
- **Futuro (Ciclo 6):** [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) — `[Mobile/UX] Joystick virtual visual dinâmico e botões touch no HUD`.

## O que NÃO fazer neste ciclo
- Não misturar o redesign visual da Frente B (`#10`) dentro da Frente A (`#9`).
- Não editar `project.godot`, `docs/design/*`, `assets/final/*`, `assets_manifest.json`, `docs/ASSETS_NEEDED.md` nem `docs/PO_*` / `docs/handoffs/*`.
