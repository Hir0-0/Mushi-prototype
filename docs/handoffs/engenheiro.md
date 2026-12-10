# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-10 (Blueprint da Demo MVP — Frentes A `#9` e B `#10`)*

## Tarefa atual e próxima tarefa
- **Status atual:** **Preparado para a Demo MVP Jogável ("Uma Noite em Ashpine" — Vertical Slice Ato 1)**, fatiada em 2 frentes sequenciais de engenharia (executando 1 por vez, com hardening Bug Fix entre elas):
  1. **Próxima entrega — Frente A — Issue [#9](https://github.com/Hir0-0/Mushi-prototype/issues/9):** `[Demo MVP — Frente A] 4 Salas-Âncora Reais, InteractiveDoor3D, Lanterna [F], Headbob, Puzzle 84-07-TK e Fluxo Ato 1`.
  2. **Entrega seguinte (após Frente A + Bug Fix) — Frente B — Issue [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10):** `[Demo MVP — Frente B] Redesign UI/UX Analógica 1980, Retículo Dinâmico, Caderno do Detetive Unificado e Viewmodels 2D`.

## Contexto importante que você precisa saber
- **4 novos fixes do Bug Fix pós-Ciclo 5 na `main` (`1d65a40` → `d3f4d88`) — faça `git pull origin main` antes de planejar:**
  - `1d65a40` — hardening de `world_state` v4 (Hub Ato 1, seeds e warning futuros).
  - `17fc02a` — fail-closed em `advance_blocks <= 0`, fechamento do Bar no Hub corrompido e sync de ala procedural.
  - `9211aac` — `LocalizationManager.load_all` transacional e limpeza do `TranslationServer` ao destruir.
  - `d3f4d88` — guarda de troca de idioma em combate/diálogo, unregister L10N ao sair e refresh do `GameHUD` no quick-load v4.
- **Documentos oficiais obrigatórios de leitura para a Frente A (`#9`):**
  - `docs/design/DEMO_MVP_ARCHITECTURE_AND_ROOMS.md` (especificação completa!)
  - `docs/design/ROOMS/` (`rua_principal_hub.md`, `bar_local.md`, `galpao_cooperativa.md`, `trilha_encosta.md`)
  - `docs/design/DIALOGUES/` (`bar_local.md`, `npc_cotidianos_hub.md`, `radio_am_e_telefone.md`)
  - `docs/design/DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md` + `assets_manifest.json` (para alinhar exatamente os `repo_path` dos hooks opcionais de texturas `128×128` `Nearest-Neighbor`, billboards `256×256` e áudios `.ogg`).
- **Pontos críticos de atenção REA na Frente A (`#9`):**
  1. **`InteractiveDoor3D`:** batente recuado `0.25m × 1.3m × 2.3m`, folha + maçaneta + arandela opcional (sem `Label3D` flutuante), 5 estados (`OPEN_INTRA`, `OPEN_INTER`, `LOCKED_KEY`, `LOCKED_MIASMA`, `LOCKED_CLOSED`), interação via `InteractionCaster` (`[E]`) com corte *yohaku* (`0.35s`/`0.45s`).
  2. **4 Salas-Âncora Reais (`ashpine_main_street`, `rusty_lantern_bar`, `coop_archive_shed`, `hillside_trail`):** eliminar cubo 12×12 e `OmniLight3D` branca central; usar bolsões `SpotLight3D` âmbar + `AmbientLight` baixa (`0.15–0.28`), mobília/silhueta real e rampa `+4.0m` na Trilha.
  3. **Game Feel:** Lanterna na mão (`SpotLight3D` acoplada à câmera com *sway* leve `0.06s`, liga/desliga em `[F]`), *headbob* sutil (`±0.035m`, desligado na mira FPS do `.38`), corte *yohaku* e ganchos de áudio por superfície (`asphalt`, `wood`, `concrete`, `mud`) degradando silenciosamente se `.ogg` ainda não existir em disco.
  4. **Preservação de Regressão (Ciclos 1–5 + `#6`):** manter `test_room` e `secondary_room` registradas no `SceneRouter` e propor explicitamente na proposta técnica como lidar com a cena inicial da Demo (`ashpine_main_street`) e a transição da tecla `Tab` sem quebrar as 25 suítes de testes existentes!

## Restrições específicas deste ciclo
- **Fluxo obrigatório REA:** NÃO implementar antes de apresentar a **proposta de plano técnico** da Frente A (`#9`) e receber aprovação do Diretor/PO.
- **Separar Frente A (`#9`) de Frente B (`#10`):** na Frente A, foque na arquitetura 3D das 4 salas, `InteractiveDoor3D`, Lanterna `[F]`, *headbob*, corte *yohaku*, lógica do puzzle `84-07-TK` e fluxo completo Ato 1; deixe o redesign visual completo do `DetectiveNotebookUI`, retículo `16×16`, viewmodels 2D e shader Bayer 4×4 para a Frente B (`#10`)!
- **CI e Regressão:** suíte GUT headless completa verde (0 falhas, 0 nós órfãos).

## Referência às issues atribuídas
- **Próxima (1ª):** [#9](https://github.com/Hir0-0/Mushi-prototype/issues/9) — `[Demo MVP — Frente A] 4 Salas-Âncora Reais, InteractiveDoor3D, Lanterna [F], Headbob, Puzzle 84-07-TK e Fluxo Ato 1`.
- **Seguinte (2ª):** [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10) — `[Demo MVP — Frente B] Redesign UI/UX Analógica 1980, Retículo Dinâmico, Caderno do Detetive Unificado e Viewmodels 2D`.
- **Futuro (Ciclo 6):** [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4) — `[Mobile/UX] Joystick virtual visual dinâmico e botões touch no HUD`.

## O que NÃO fazer neste ciclo
- Não misturar o escopo da Frente B (`#10`) dentro da Frente A (`#9`).
- Não editar `project.godot`, `docs/design/*`, `assets_manifest.json`, `assets/placeholders/*`, `docs/ASSETS_NEEDED.md` nem `docs/PO_*` / `docs/handoffs/*`.
