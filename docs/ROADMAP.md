# Roadmap de Implementação — Mushi Prototype

Este roadmap detalha a evolução incremental por ciclos a partir do [GDD](GDD.md) e dos documentos oficiais de design em [`docs/design/`](design/CREATIVE_CYCLES.md).
Cada ciclo segue o fluxo REA: **proposta de plano → aprovação do PO → implementação → GUT headless (novo + regressão) → aprovação explícita → commit na `main` → atualização de docs e issues**.

---

## Ciclo 1 — MVP Base Jogável *(Concluído)*
- [x] Projeto Godot 4.7.2 configurado (`project.godot`, estrutura de pastas, `.gitignore`).
- [x] Personagem FPS (`PlayerController`) construído via código com WASD, mouse look e colisão.
- [x] Cômodo fechado de teste e sala secundária (`TestRoomBuilder`) + roteador de cenas (`SceneRouter`).
- [x] HUD básico responsivo (`GameHUD`) exibindo HP, Stamina, Sanidade e AP.
- [x] Abstração de input unificado (`UnifiedInput`) para teclado/mouse + touch.
- [x] Save multi-slot stub em JSON (`SaveManager` + `SaveSlotData`) com validação estrita.
- [x] GUT 9.7.1 (`godot_4_7`) configurado + 5 suítes de testes headless.
- [x] GitHub Actions executando GUT headless automaticamente.
- [x] Documentação base (`ARCHITECTURE.md`, `ROADMAP.md`, `ASSETS_NEEDED.md`, `SETUP_MCP.md`).

---

## Ciclo 2 — Combate Stub (1vN por AP + Mira FPS) *(Concluído)*
- [x] Máquina de estados de turno em `systems/combat/` (turno do jogador vs múltiplos inimigos).
- [x] Consumo e recarga de AP, Stamina e efeitos básicos de queda de Sanidade em combate.
- [x] Mira FPS com raycast em alvos placeholder e detecção de pontos fracos (multiplicador de dano).
- [x] Ações não-FPS básicas (usar item stub, habilidade de carta stub, passar turno).
- [x] UI de combate em `ui/` acoplada via sinais (sem quebrar contratos do Ciclo 1).
- [x] Testes GUT de fluxo de turno, gasto de AP, pontos fracos e regressão do Ciclo 1.

---

## Ciclo 3 — Investigação, 12 Skills Mentais e Diálogo Stub *(Concluído)*
- [x] Modelo das 12 skills mentais (Intelecto, Psique, Físico, Motor) em `systems/investigation/`.
- [x] Objetos investigáveis clicáveis/interagíveis na cena (raycast em camada isolada + botão contextual).
- [x] Coleta de pistas e quadro simples de dedução (combinar 2 pistas, corretas e incorretas).
- [x] Motor básico de diálogo ramificado com testes de skill em `systems/dialogue/`.
- [x] Persistência de pistas e progresso de skills integrada ao `SaveSlotData` (migração fail-closed `v1 → v2` via `SaveSchemaMigrator` — Issue #5).
- [x] Testes GUT de rolagem/checagem de skills, coleta/combinação de pistas, diálogos e migração v1→v2.

---

## Ciclo 4 — Geração Procedural (Roguelike Leve) e Inventário *(Concluído)*
- [x] Gerador procedural de salas conectadas (layout metroidvania com seed determinística e verificação BFS) em `systems/roguelike/`.
- [x] Encontros periódicos determinísticos (`EncounterDirector`) e tabela de loot procedural (`LootTable`).
- [x] Sistema de inventário persistente (`InventoryManager`: uso no mundo, combinação `A+B`, uso encapsulado em combate via `CombatManager` e hook em `DialogueEngine`).
- [x] Migração fail-closed `v1 → v2 → v3` em `SaveSchemaMigrator` + quick-load transacional e `RoguelikeHUD` (`I`/`M`).
- [x] Testes GUT de determinismo por seed, conectividade do grafo de salas, inventário e regressão completa.

---

## Alinhamento Criativo — Combate *Phármakon*, Carapaça & 12 Skills Contaminadas *(Issue `#6` — Concluído)*
- [x] Substituir deck/cartas genéricas por **Barra de Equipamentos Analógicos + Compostos *Phármakon*** (`GAMEPLAY.md` §7.2).
- [x] Substituir fraqueza elemental genérica por **Sistema de Carapaça & Exposição** (Balístico, Contundente, Corrosivo, Ressonância, Foto-exposição) + extração ativa em alvo atordoado (`GAMEPLAY.md` §§3.2, 7.3).
- [x] Integrar **Stamina** ao combate livre em 1ª pessoa (sem grid) para reposicionamento (com acumulador decimal), golpes contundentes e extração.
- [x] Unificar limiares de **Sanidade** (`≥ 50%` Lúcido / `30%–49%` Contaminado *Actéon* / `< 30%` Colapso `-1 AP` — `GAMEPLAY.md` §2) via `SanityRules`.
- [x] Renomear as **12 skills mentais** para os nomes oficiais contaminados (`GAMEPLAY.md` §5), preservando retrocompatibilidade de saves `v1/v2/v3` via `LEGACY_SKILL_ALIASES`.
- [x] Testes GUT cobrindo Carapaça/Exposição, Stamina, limiares `50%/30%`, 12 skills contaminadas e regressão dos Ciclos 1–4.

---

## Ciclo 5 — Estados do Mundo (Relógio + Distritos) e Localização Híbrida *(Issue `#7` — Concluído)*
- [x] **Relógio por Ações/Transições** (4 blocos: `Manhã`/`Tarde` = `DIA`, `Anoitecer`/`Madrugada` = `NOITE`, `0 blocos` intra-distrito/investigação, `+1 bloco` inter-distrito/combate/bancada/ala procedural + descanso voluntário no Bar Local / *Pinecrest Motel* — `CYCLE5_PACING_AND_L10N.md` §1).
- [x] **Estado `NORMAL` → `WARNING` → `CORROMPIDA` independente por distrito** (6 distritos, trava anti-frustração de 1 ciclo noturno com boletim Rádio AM, matriz 2×2 de paletas hex e *distance fog* de `ART_DIRECTION.md` §3).
- [x] Integração das zonas mutáveis de distritos em estado `CORROMPIDA` com o gerador procedural do Ciclo 4 (`systems/roguelike/` — `LEVEL_DESIGN.md` §4), preservando `test_room` e `secondary_room`.
- [x] Pipeline de **Localização Híbrida** nos 5 idiomas (`pt-BR`, `en`, `fr`, `jp`, `es`): CSV dinâmico (`res://locales/ui_strings.csv` → `TranslationServer`) com 100% das chaves-base + JSON por idioma (`res://locales/<lang>/narrative.json`) + fallback fail-closed + seletor em tempo real no `WorldHUD`.
- [x] Persistência retrocompatível `v1 → v2 → v3 → v4` em `SaveSchemaMigrator`/`SaveSlotData` + testes GUT cobrindo relógio, corrupção por distrito, matriz 2×2, 100% de paridade nos 5 idiomas e regressão integral.

---

## Demo MVP Jogável — "Uma Noite em Ashpine" *(Vertical Slice Ato 1 — Prioridade Atual)*
- [x] **Frente A (`Issue #9` — Engenheiro):** Portas físicas interativas (`InteractiveDoor3D`, migrando `Tab` para o Diário nas salas Demo), 4 salas-âncora 3D reais (`ashpine_main_street`, `rusty_lantern_bar`, `coop_archive_shed`, `hillside_trail` em `district_4`), 16 PNGs finais `NEAREST`, iluminação em bolsões `SpotLight3D`, Lanterna na mão (`[F]`), *headbob*, corte *yohaku*, hooks silenciosos de áudio, puzzle `84-07-TK` e fluxo completo do Ato 1 até a Barreira de Miasma (`DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`).
- [ ] **Frente B (`Issue #10` — Engenheiro):** Redesign UI/UX anos 1980 — remoção de `Label3D` flutuantes e barra fixa de debug, Retículo Central Dinâmico (`16×16`), `GameHUD` minimalista, Caderno do Detetive unificado (4 abas em papel pautado), diálogo noir com retrato, `CombatHUD` com cápsulas de AP + viewmodels 2D, overlay tátil `84-07-TK` e shader Bayer 4×4 + vinheta de Sanidade (`UI_UX_SPEC.md`).
- [ ] **Frente C (`Issue #11` — Assets):** Criação da pasta `weapons/` no Drive, expansão de `assets_manifest.json` + `docs/ASSETS_NEEDED.md` + `docs/ASSETS_SYNC.md` para o pacote fechado da Demo (26 visuais pixel art + áudios CC0) e integração incremental a partir de `MUSHI/02_FINAL/` (`DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`).

---

## Ciclo 6 — Polimento Final, Mobile UX e Expansão Ato 2–3
- [ ] Refinamento dos controles touch (joystick visual dinâmico, botões de ação e mira mobile — Issue `#4`).
- [ ] Refinamento de efeitos visuais/sonoros de baixa Sanidade (`< 50%` *Actéon* e `< 30%` Colapso — `ART_DIRECTION.md` §4.3).
- [ ] Expansão de módulos procedurais de bioma e salas-âncora dos Atos 2–3 (pós-Ciclo Criativo 2).
- [ ] Verificação de performance para exportação PC e Android.
