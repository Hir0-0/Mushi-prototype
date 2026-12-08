# Roadmap de Implementação — Mushi Prototype

Este roadmap detalha a evolução incremental por ciclos a partir do [GDD](GDD.md).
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

## Ciclo 5 — Localização Híbrida (pt-BR, en, fr, jp, es) e Estados do Mundo
- [ ] Pipeline CSV para strings de UI (Godot TranslationServer) + JSON por idioma para diálogos/pistas.
- [ ] Seletor de idioma em tempo real preservando contrato do HUD.
- [ ] Ciclo dia/noite e estado da cidade ("normal" vs "corrompida").
- [ ] Testes GUT verificando cobertura de chaves nos 5 idiomas e fallback seguro.

---

## Ciclo 6 — Polimento, Mobile UX e Integração de Assets Finais
- [ ] Refinamento dos controles touch (joystick visual dinâmico, botões de ação e mira mobile).
- [ ] Efeitos visuais/sonoros de baixa Sanidade.
- [ ] Substituição dos placeholders listados em `docs/ASSETS_NEEDED.md` (via chat Implementador de Assets).
- [ ] Verificação de performance para exportação PC e Android.
