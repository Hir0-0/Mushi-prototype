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

## Demo MVP & Alinhamento Canon Master v4 — Vertical Slice Ato 1 *(Prioridade Atual)*
- [x] **Frente C Visuais (`Issue #11` Partes 1–2 — Assets):** Pasta `weapons/` no Drive, manifesto v2.1.0 (46 entradas) e **26/26 PNGs pixel art finais + 5/5 legados** integrados em `assets/final/` e `assets/placeholders/` (`ffd9ec8`, `1572ed7`).
- [x] **Frente A (`Issue #9` — Engenheiro):** Portas físicas interativas (`InteractiveDoor3D`, migrando `Tab` para o Diário nas salas Demo), 4 salas-âncora 3D reais (`ashpine_main_street`, `rusty_lantern_bar`, `coop_archive_shed`, `hillside_trail` em `district_4`), 16 PNGs finais `NEAREST`, iluminação em bolsões `SpotLight3D`, Lanterna na mão (`[F]`), *headbob*, corte *yohaku*, hooks silenciosos de áudio, puzzle inicial e fluxo do Ato 1 (`bf41649`).
- [x] **Patch 1 Canon v4 (`Issue #12` — Engenheiro):** Dados, lore e textos do roteiro v4 (`DIALOGUES/demo_ato1_completo.md`), migração do cadeado `84-07-TK` → **`74-09-13`** (3 discos numéricos), itens de ritual (chiclete/café 2,5 colheres), `.38` (`2+4` balas), dedução de 3 pistas (`deduction_mines_origin`), efeito *Letes* e paridade L10N nos 5 idiomas.
- [x] **Patch 2 Canon v4 / Frente B (`Issue #10` — Engenheiro):** Refatoração de `systems/combat/` de turnos/AP para **Combate Tempo Real estilo *Sulfur*** (tiro/recarga manual `[R]`, corpo a corpo, esquiva com Stamina, `[Q]` *Phármakon*, extração segurando `[E]`, contagem PTSD `[C]` `15→0`, *gore* `#6B1D24`) + **Redesign UI/UX v2.0** (sem AP, zero `Label3D`/barra debug, Retículo `80×16`, Viewmodels `vm_*`, Caderno do Detetive 4 abas, diálogos com retratos `por_*` e shader Bayer 4×4).
- [x] **Patch 3 Canon v4 (`Issue #13` — Engenheiro):** **Tempo Híbrido** (tick tempo real pausável em `WorldClock` + saltos em blocos), Cena 1 no Sedã, novos interiores **Motel Hub (Quarto 4 + Minigame 1 Filtro)** e **Delegacia (3 rotas *immersive sim*)**, **Minigame 2 (Galões)** no Bar e evolução da trilha para **Entrada das Minas Abandonadas** (vagonetas + Infectado Estágio 3 + Casulo pulsando).
- [ ] **Frente C Áudio (`Issue #11` Parte 3 — Assets):** Integração dos 15 áudios CC0 `.ogg` em `assets/final/audio/` e fechamento de `#11`.

---

## Ciclo 6 — Polimento Final, Mobile UX e Expansão Ato 2–3
- [ ] Refinamento dos controles touch (joystick visual dinâmico, botões de ação e mira mobile — Issue `#4`).
- [ ] Expansão dos 15 locais restantes de Ashpine (Atos 2–3), módulos procedurais de bioma (Minas/Floresta/Pátio Industrial) e 4 Finais.
- [ ] Verificação de performance para exportação PC e Android.
