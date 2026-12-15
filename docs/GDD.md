# GDD — MUSHI (working title)

> **Alinhamento Canônico (Canon Master v4 — `807ba07`):** Este GDD consolida os pilares oficiais do projeto a partir da fonte única de verdade em [`docs/design/CANON_MASTER.md`](design/CANON_MASTER.md) e dos documentos em [`docs/design/`](design/CREATIVE_CYCLES.md) (`NARRATIVE_BIBLE.md`, `ENREDO_3_ATOS_COMPLETO.md`, `CHARACTERS.md`, `GAMEPLAY.md`, `ITEMS_AND_SYNTHESIS.md`, `LEVEL_DESIGN.md`, `ART_DIRECTION.md`, `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`, `UI_UX_SPEC.md`).

## 1. Fantasia central
Um ex-detetive de 35 anos (**John Mercer**), afastado há **10 anos** por conduta inapropriada (caso da menina de 9 anos na capital), lidando com **PTSD** (contagem regressiva `15→0`), alcoolismo, chiclete no lugar do cigarro e café com exatamente **2 colheres e meia de açúcar**, chega a **Ashpine** — cidade montanhesa isolada de tecnologia *soft-tech* anos 1980 (sem internet), marcada por 100 anos de mineração de carvão e pelo fechamento do cinema drive-in. Nas ruínas da mineradora, a **Hesperia Agroquímica** despertou o fungo pré-Carbonífero ***Athropodaceae Insectaria*** (esporos psicoativos, flora hiperoxigenada, **Ciclo Clínico de 3 Dias + Casulo** e sociedade de colmeia com *body horror* e *gore* `#6B1D24`). John investiga os desaparecimentos procurando **Emily Vance** — sem saber que ela já se tornou a **Rainha da Colmeia**.

## 2. Loop principal
Explorar em 1ª pessoa (**Tempo Híbrido**: tempo real na exploração, pausado em diálogos/leitura/quadro, saltos em blocos por viagem/estabelecimento/minigame) → investigar cenas com **12 skills mentais** e **Quadro de Dedução Manual** → conquistar confiança comunitária *immersive sim* (conversas, ajuda cotidiana e **minigames táteis**) → coletar/extrair espécimes e sintetizar ***phármakon*** na Bancada do Hub → enfrentar infectados em **combate FPS em tempo real estilo *Sulfur*** (sem turnos e sem AP) → retornar ao **Motel da Beira de Estrada (*Hub Principal*)** para descansar, revisar o quadro e avançar nos 3 Atos.

## 3. Loop secundário
Gerenciar inventário persistente, lidar com crises de **PTSD (`15→0` vs. Álcool *Letes*)**, resolver puzzles analógicos/mecânicos (`74-09-13`), construir confiança comunitária via **minigames táteis de coleta/*crafting*** (ex.: Vedação do Filtro de Carvão no Motel e Triagem de Galões no Bar) e operar os dois sistemas biológicos temáticos:
- **Coleta e Extração de Campo / Combate (`GAMEPLAY.md`):** colheita ambiental e extração ativa em tempo real segurando `[E]` com `Kit de Extração` em hospedeiros atordoados (`Mão Cirúrgica`).
- **Síntese de *Phármakon* (`ITEMS_AND_SYNTHESIS.md` v3):** preparo de filtros (`Filtro "Ramo de Ouro"`), tônicos (`Tônico de Lúcido Despertar`), antídotos (`Antídoto Estabilizador`) e compostos de combate (`Soro Corrosivo de Quitina`, `Isca de Ressonância`) com escassez competitiva e custo colateral obrigatório.

## 4. Estrutura de progressão
Campanha contínua em **3 Atos e 4 Finais** (estilo *Silent Hill*), **sem runs**, com save persistente (`SaveManager` com migração versionada). Arquitetura espacial híbrida (`LEVEL_DESIGN.md` v5.1):
- **20 Locais Oficiais de Ashpine** com **Motel da Beira de Estrada (Quarto 4)** como *Hub Principal* e salas-âncora autorais para hubs, espaços dramáticos e puzzles.
- **Zonas Mutáveis Procedurais (`systems/roguelike/`):** aplicadas nas Minas Abandonadas, Floresta e Pátio Industrial em estado **Corrompida** (geração determinística por seed + encontros/loot).
- Confiança comunitária *immersive sim* (determinando ajuda, atalhos e sobrevivência nos finais), evolução das 12 skills, equipamentos analógicos e provas físicas persistentes.

## 5. Pilares de gameplay

### 5.1 Investigação (*Disco Elysium*-like)
- Coleta de pistas em 1ª pessoa, interrogatórios com provas físicas, **checagens passivas** e **testes ativos** das **12 skills mentais contaminadas** (4 pilares × 3 skills — IDs canônicos estáveis em `systems/investigation/`):
  - **Intelecto (*O Cálculo na Ruína*):** Rastro de Micélio (`mycelium_trail`), Taxonomia da Praga (`plague_taxonomy`), Memória de Cinza (`ash_memory`)
  - **Psique (*O Espelho da Culpa*):** Faro de Matilha (`pack_scent`), Zumbido de Colmeia (`hive_hum`), Voz de Distintivo (`badge_voice`)
  - **Físico (*A Carne no Limiar*):** Fôlego de Subsolo (`subsoil_breath`), Couraça e Osso (`carapace_and_bone`), Sede Química (`chemical_thirst`)
  - **Motor (*O Gesto e a Retícula*):** Reflexo de Lanterna (`lantern_reflex`), Mão Cirúrgica (`surgical_hand`), Passo de Sombra (`shadow_step`)
- **Quadro de Dedução Manual (sem *auto-solve*):** cruza 2 ou 3 provas físicas manualmente; beber álcool (*Anti-Phármakon* / *Letes*) dá estabilidade imediata mas apaga 1–2 conexões recentes, enquanto a **Contagem PTSD (`15→0`)** preserva 100% da memória.

### 5.2 Combate Tempo Real estilo *Sulfur* (SEM turnos e SEM AP)
- **Combate FPS 100% em tempo real** (sem turnos, sem AP e sem grid), mantendo tela contínua entre exploração e perigo (`UI_UX_SPEC.md` v2.0).
- Furtividade (lanterna `[F]` apagada), diálogo e iscas evitam encontros, mas há **combates obrigatórios dinâmicos** em tempo real.
- **Recursos de Combate:** **HP** + **Stamina** (esquiva lateral/*strafe*, corrida e corpo a corpo com regeneração contínua) + **Sanidade** (`50% / 30%`) + **munição escassa com recarga manual `[R]`** (`.38` com 2 balas no Carro + 4 cartuchos na Delegacia).
- **Barra Rápida *Sulfur*:** `[1]` `.38` · `[2]` Lanterna (`[F]`) · `[3]` Barra de Ferro · `[4]` Kit de Extração (`Segurar [E]` em alvo atordoado) · `[Q]` Arremesso/uso rápido de *Phármakon* (`Soro Corrosivo`, `Isca de Ressonância`, `Tônico`) · `[C]` Segurar para Contagem PTSD `15→0`.
- **Carapaça, Exposição & *Gore* (`#6B1D24`):** Balístico, Contundente, Corrosivo (dissolvendo hexoplacas), Ressonância e Foto-exposição (revelando olhos compostos e glândulas), com impacto visceral e *gore* localizado.

### 5.3 Sanidade & PTSD (Limiares Unificados)
- **`≥ 50%` (Lúcido):** 12 skills confiáveis, mira FPS estável, extração normal.
- **`30% – 49%` (Contaminado / *Actéon*):** skills passam a mentir/superdiagnosticar (`[ACTÉON]`), mancha *tarashikomi* na UI, tremor na mira FPS e risco elevado na extração.
- **`< 30%` (Colapso):** vinheta cardíaca, alucinações severas, eventos críticos e risco de conclusões falsas.
- **PTSD (`[C]` `15→0`) vs. Uísque (*Letes*):** `15→0` consome segundos em *yohaku* sonoro e estabiliza sem apagar pistas; Uísque dá alívio imediato mas apaga 1–2 conexões no quadro.

### 5.4 Exploração, Tempo Híbrido e Estados do Mundo
- Exploração 100% em 1ª pessoa com **Portas Físicas Interativas (`InteractiveDoor3D`)**, corte *yohaku* (`0.35s`/`0.45s`), Lanterna (`[F]`), *headbob* e 3 rotas *immersive sim* em pontos-chave (ex.: Delegacia).
- **Tempo Híbrido:** relógio corre em tempo real durante a exploração (`DIA 1 · 17:45`), **pausa** durante diálogos, leitura de provas, Caderno do Detetive e minigames, e **salta em blocos** ao trocar de região, entrar em estabelecimentos, descansar ou concluir minigames.
- **Estado `NORMAL` → `WARNING` (Rádio AM 91.4) → `CORROMPIDA`** independente por distrito/região, com Matriz Visual 2×2 de paletas hex e *distance fog*.

### 5.5 Narrativa (3 Atos & 4 Finais — `ENREDO_3_ATOS_COMPLETO.md`)
- **Fim do Ato 1 (Vertical Slice):** primeiro infectado encontrado no **Estágio 3** (ruptura física pré-casulo) na Entrada das Minas Abandonadas + *cliffhanger* do casulo pulsando.
- **Fim do Ato 2:** descoberta de que **Emily está viva** e é a **Rainha da Colmeia**.
- **4 Finais no Ato 3:** (1) Salvar Emily / Colmeia Gigante; (2) Salvar a Cidade e o Mundo / Deixar Emily Morrer; (3) Sacrifício Simbiótico de John; (4) Colapso Total (sem ajudar a comunidade). John termina **ambíguo — nem monstro, nem humano**.

## 6. Plataformas & Localização
PC (Windows/Linux/macOS) e mobile (Android/iOS), input unificado (`UnifiedInput`) e **Localização Híbrida** em 5 idiomas (`pt-BR`, `en`, `fr`, `jp`, `es`): CSV (`res://locales/ui_strings.csv` → `TranslationServer`) + JSON por idioma (`res://locales/<lang>/narrative.json`) com fallback fail-closed `[MISSING:key]`.

## 7. Direção de Arte & Pipeline de Assets (`ART_DIRECTION.md` v2)
Estética oficial: ***Silent Hill f*** (atmosfera, *body horror*, *gore* `#6B1D24`) × ***Sulfur*** (combate FPS visceral em tempo real) × ***Shroom and Gloom*** / ***Ovates of the Wheel*** (cenários 3D low-poly retrô + texturas pixel art `128×128` `Nearest-Neighbor` + *dithering* Bayer 4×4 + **sprites billboard 2D `256×256`** + retratos `128×128` + viewmodels `256×256`). Manifesto [`assets_manifest.json`](../assets_manifest.json) e [`docs/ASSETS_NEEDED.md`](ASSETS_NEEDED.md) mantidos pelo chat **Implementador de Assets** (26/26 visuais da Demo já integrados em `res://assets/final/`).

## 8. Fluxo de trabalho (chats coordenados pelo PO)
1. **PO:** coordena prioridades, issues, backlog, docs-mestre e handoffs.
2. **Design / Criativo:** mantém a bíblia canônica e especificações em `docs/design/`.
3. **Engenheiro:** implementa mecânicas seguindo REA e GUT headless.
4. **Implementador de Assets:** mantém manifesto/Drive e integra assets finais.
5. **Bug Fix:** audita, corrige bugs e executa rodadas de hardening com testes de regressão.