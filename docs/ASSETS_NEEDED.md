# Assets Necessários e Mapa de Placeholders — Mushi Prototype

Este arquivo é a versão legível do manifesto [`assets_manifest.json`](../assets_manifest.json) e acompanha todos os **placeholders** em uso no repositório, seu status de sincronização com o Google Drive e o backlog de **assets finais** alinhado à direção de arte oficial ([`docs/design/ART_DIRECTION.md`](design/ART_DIRECTION.md), §§1–2).

- **Última sincronização:** `2026-12-09T17:19:00Z`
- **Pasta no Google Drive (`MUSHI/`):** https://drive.google.com/drive/folders/1h78D4Xch9V_UzVK98rirPQ54RfTCjMDf
- **Guia de sincronização:** [`docs/ASSETS_SYNC.md`](ASSETS_SYNC.md)
- **Direção de arte oficial:** [`docs/design/ART_DIRECTION.md`](design/ART_DIRECTION.md)

---

## Padrão Técnico Oficial (Pixel Art Retrô + Billboards 2D)

Conforme [`docs/design/ART_DIRECTION.md`](design/ART_DIRECTION.md) (§§1–2), todas as metas antigas de `1024×1024 PBR` e modelos 3D de personagens/inimigos foram substituídas pelo padrão retrô oficial:

- **Filtragem obrigatória:** `Nearest-Neighbor` / `Point` (nunca linear ou mipmaps borrados) + *dithering* ordenado **Bayer 4×4** em gradientes de luz e neblina.
- **Ambiente tileable (`128x128` px):** pisos, paredes, tetos, portas, asfalto rachado, madeira do bar, cascas e folhagem em pixel art com técnica ***tarashikomi*** (manchas orgânicas irregulares de umidade/esporos, sem decalques circulares repetitivos).
- **Props analógicos & ícones (`64x64` px):** equipamentos de campo, insumos cotidianos, reagentes/compostos *Phármakon*, provas físicas e ícones de inventário / 12 skills contaminadas.
- **Personagens, NPCs & inimigos (Sprites Billboard 2D Pixel Art — `256x256` px ou dedicados):** sprites 2D orientados para a câmera em 1ª pessoa com estágios de metamorfose (0–4) e **camadas emissivas dedicadas** para **olhos compostos** e **glândulas de extração** sob a lanterna.
- **Ícone do projeto (`project_icon`):** `512x512` PNG alinhado à estética pixel art/noir anos 1980.
- **UI Analógica Anos 1980:** proibido HUD sci-fi ou minimalista moderno; usar estética de fichas policiais, mostradores analógicos, rótulos datilografados, papel pautado, polaroids, alfinetes e barbante.

---

## 1. Manifesto de Placeholders Catalogados (Arquivos em Disco)

Estes são os **5 arquivos de placeholder** atualmente existentes em `assets/placeholders/` e sincronizados com o Google Drive. Para substituir qualquer um deles, envie o arquivo final com o **mesmo nome** para a pasta correspondente em `02_FINAL/`.

| ID | Categoria | Status | Formato | Dimensões finais esperadas | Caminho no Repo | Caminho no Drive (`02_FINAL`) | Onde é usado | Notas (placeholder atual + padrão oficial `ART_DIRECTION.md`) |
|---|---|---|---|---|---|---|---|---|
| `floor_grid` | `environment` | `placeholder` | `png` | `128x128` | `assets/placeholders/floor_grid.png` | `02_FINAL/environment/floor_grid.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` | Placeholder 64x64 (grade cinza-esverdeada). Esperado: pixel art tileable `128x128`, `Nearest-Neighbor`/`Point` + Bayer 4×4, piso úmido/madeira anos 1980 com manchas *tarashikomi* e esporos. |
| `wall_grid` | `environment` | `placeholder` | `png` | `128x128` | `assets/placeholders/wall_grid.png` | `02_FINAL/environment/wall_grid.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` | Placeholder 64x64 (grade azul-acinzentada). Esperado: pixel art tileable `128x128`, `Nearest-Neighbor`/`Point` + Bayer 4×4, concreto/papel de parede anos 1980 deteriorado com manchas *tarashikomi*. |
| `ceiling_grid` | `environment` | `placeholder` | `png` | `128x128` | `assets/placeholders/ceiling_grid.png` | `02_FINAL/environment/ceiling_grid.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` | Placeholder 64x64 (grade grafite escuro). Esperado: pixel art tileable `128x128`, `Nearest-Neighbor`/`Point` + Bayer 4×4, teto com infiltrações e filamentos miceliais *tarashikomi*. |
| `door_marker` | `environment` | `placeholder` | `png` | `128x128` | `assets/placeholders/door_marker.png` | `02_FINAL/environment/door_marker.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` | Placeholder 64x64 (retângulo marrom indicando porta, projetado via `uv1_triplanar`). Esperado: pixel art `128x128`, `Nearest-Neighbor`/`Point` + Bayer 4×4, porta analógica de madeira/metal anos 1980 com batente. |
| `project_icon` | `ui` | `placeholder` | `png` | `512x512` | `assets/placeholders/project_icon.png` | `02_FINAL/ui/project_icon.png` | `project.godot` | Placeholder 64x64. Esperado: ícone oficial do jogo `512x512` PNG alinhado à estética pixel art/noir anos 1980 (`Nearest-Neighbor`, sem blur). |

### Resumo por Categoria (Manifesto)

| Categoria | Total | `placeholder` | `ready` | `integrating` | `integrated` |
|---|---|---|---|---|---|
| `character` | 0 | 0 | 0 | 0 | 0 |
| `environment` | 4 | 4 | 0 | 0 | 0 |
| `ui` | 1 | 1 | 0 | 0 | 0 |
| `audio` | 0 | 0 | 0 | 0 | 0 |
| `fonts` | 0 | 0 | 0 | 0 | 0 |
| `vfx` | 0 | 0 | 0 | 0 | 0 |
| **Total** | **5** | **5** | **0** | **0** | **0** |

---

## 2. Placeholders Procedurais (Sem Arquivo em `assets/`) — Ciclos 1, 2, 3 e 4

Os elementos abaixo ainda são construídos 100% via código pelo chat **Engenheiro** (não possuem arquivo de placeholder em `assets/`). Assim que o chat **Engenheiro** introduzir arquivos placeholder para eles, rode `update_manifest` no chat de Assets para catalogá-los e enviá-los ao Drive.

| Elemento Procedural | Onde é usado | Descrição atual | Asset final esperado (`ART_DIRECTION.md`) |
|---|---|---|---|
| Barras estilizadas via `StyleBoxFlat` | `ui/game_hud.gd` | Retângulos coloridos (HP vermelho, Stamina verde, Sanidade roxo, AP dourado) | UI analógica anos 1980 (fichas policiais, mostradores analógicos, rótulos datilografados, ícones `64x64` px) |
| Mira central `ColorRect` 6x6 | `ui/game_hud.gd` | Quadrado branco centralizado | Retículo dinâmico pixel art (`Nearest-Neighbor`): ponto discreto de inspeção vs. mira FPS limpa do `Revólver .38` (sem *vertex jitter*) |
| Caixas 3D `BodyHitbox` + `WeakPointHitbox` | `systems/combat/enemy_target_3d.gd` | Tronco colorido + cubo laranja emissivo no topo + `Label3D` | **Sprites billboard 2D pixel art** (`256x256` px ou dedicados) dos arquétipos infectados com **camadas emissivas** para olhos compostos e glândulas de extração |
| Barra de ações via `Button` padrão | `ui/combat_hud.gd` | Botões textuais de ação (`[1]..[4]` e `Passar Turno`) | Barra tática analógica anos 1980 de **Equipamentos + Compostos *Phármakon*** com ícones `64x64` px, custo de AP/Stamina e SFX analógicos |
| Caixas 3D `InvestigableObject3D` + `Label3D` | `systems/investigation/investigable_object_3d.gd` | Blocos coloridos com emissão leve representando pistas, pontos de coleta/loot e NPCs | Props pixel art (`64x64` px) de provas/espécimes + **sprites billboard 2D pixel art** (`256x256` px ou dedicados) e retratos noir dos NPCs |
| Painéis de Diálogo, 12 Skills e Dedução | `ui/investigation_hud.gd` | Painéis `StyleBoxFlat` e botões textuais com `FOCUS_NONE` | Diário/Quadro de Dedução em papel pautado, polaroids, recortes de jornal, alfinetes e barbante (`256x256` px) + 12 ícones (`64x64` px) das skills contaminadas + retratos pixel art |
| Salas procedurais 3D + Painéis de Inventário/Mapa | `systems/roguelike/procedural_room_builder.gd`, `ui/roguelike_hud.gd` | Salas low-poly com tint por `RoomType`, portas com `Label3D` e painéis textuais de Inventário/Mapa | Texturas pixel art tileable `128x128` px por bioma/distrito (com manchas *tarashikomi*), ícones `64x64` px de equipamentos/insumos/*Phármakon* e mapa analógico em papel |

---

## 3. Packs Gratuitos Recomendados (itch.io / CC0) para Prototipagem Rápida

Caso queira enriquecer os protótipos antes da arte autoral (enviando os arquivos desejados em `02_FINAL/` respeitando as resoluções retrô e filtragem `Nearest-Neighbor`):

- **Texturas retrô / low-poly:** *Kenney Prototype Textures* (CC0 — https://kenney.nl/assets/prototype-textures) adaptadas para `128x128` pixel art (`Nearest-Neighbor`)
- **Ícones de UI/HUD:** *Kenney Game Icons* (CC0 — https://kenney.nl/assets/game-icons) em `64x64` px
- **Áudio placeholder (passos, UI, ambiente):** *Kenney Impact & Interface Sounds* (CC0)

---

## 4. Backlog de Assets Alinhado ao Ciclo Criativo 0

> Referências: [`docs/design/ART_DIRECTION.md`](design/ART_DIRECTION.md), [`docs/design/GAMEPLAY.md`](design/GAMEPLAY.md) e [`docs/design/ITEMS_AND_SYNTHESIS.md`](design/ITEMS_AND_SYNTHESIS.md).

### 4.1 Combate 1vN, Equipamentos Analógicos & Compostos *Phármakon* (Substitui Deck/Cartas)
- **Sprites billboard 2D pixel art (`256x256` px ou dedicados + camadas emissivas):**
  - 4 arquétipos inimigos: *Operário / Morador Mutante (Mirmidões)*, *Tecelã da Rede (Aracne)*, *Hospedeiro de Enxame (Aristeu & Proteu)* e *Vigia do Subsolo (Hesperia / Averno)* — com leitura clara de **Placas Quitinosas**, **Olhos Compostos** e **Glândulas de Extração** sob a lanterna.
- **Ícones & props analógicos (`64x64` px, `Nearest-Neighbor`):**
  - 5 Equipamentos de campo: `Lanterna Analógica (Pilha D)`, `Barra de Ferro Enferrujada`, `Kit de Extração de Esporos`, `Gravador de Fita Portátil` e `Revólver .38` (+ sprite em 1º plano do `.38` na mira FPS).
  - 5 Insumos cotidianos: `Pano & Carvão Ativado`, `Café Forte & Ervas Secas`, `Pilhas D & Frascos de Vidro`, `Ácido de Bateria`, `Água Filtrada & Bandagens`.
  - 7 Espécimes/reagentes brutos: `Esporo Pálido Comum`, `Água Turva dos Poços`, `Flora Bioluminescente Noturna`, `Filamento Micelial Condutor`, `Resina de Colmeia Alterada`, `Icor Quitinoso`, `Esporo Primordial da Cratera`.
  - 6 Compostos *Phármakon*: `Filtro Respiratório ("Ramo de Ouro")`, `Antídoto Estabilizador`, `Tônico de Lúcido Despertar`, `Soro Corrosivo de Quitina`, `Isca de Ressonância`, `Soro Reverso (Protótipo)` + `Uísque` (*Anti-Phármakon*).
- **SFX analógicos (OGG/WAV):** clique de lanterna, disparo e recarga do `.38`, impacto contundente em quitina, seringa/extração de esporos, frasco corrosivo/fumaça ácida, pulso de isca de ressonância e zumbido de enxame.

### 4.2 Investigação, 12 Skills Mentais Contaminadas & NPCs
- **12 ícones (`64x64` px, `Nearest-Neighbor`) das skills contaminadas:**
  - **Intelecto:** `Rastro de Micélio`, `Taxonomia da Praga`, `Memória de Cinza`.
  - **Psique:** `Faro de Matilha`, `Zumbido de Colmeia`, `Voz de Distintivo`.
  - **Físico:** `Fôlego de Subsolo`, `Couraça e Osso`, `Sede Química`.
  - **Motor:** `Reflexo de Lanterna`, `Mão Cirúrgica`, `Passo de Sombra`.
- **Provas Físicas Analógicas (`64x64` px prop/ícone + `256x256` px legível no Quadro de Dedução):**
  - `Carta Amassada de Emily`, `Molho de Chaves (COOPERATIVA)`, `3 Registros da Cooperativa`, `Fichas dos Desaparecidos`, `Livro de Hóspedes do Pinecrest Motel`, `Prontuários do Posto Médico`, `Rolos de Fita da Central`, `Gravação da Entrevista de Emily` e `Cartão Perfurado da Hesperia`.
- **NPCs em Sprites Billboard 2D Pixel Art (`256x256` px ou dedicados) + Retratos Noir Pixel Art:**
  - Elenco recorrente (estágios de metamorfose 0–4 + camadas emissivas quando infectados) e NPCs cotidianos do Distrito 1 (Bar *The Rusty Lantern*, `Delgado's General Store`, *Pinecrest Motel*, Posto Médico e Posto da Estrada).

### 4.3 UI Analógica Anos 1980, Estados do Mundo (Ciclo 5) & Polimento (Ciclo 6)
- **UI Analógica Anos 1980 (`Nearest-Neighbor`, sem estética sci-fi/minimalista):**
  - Molduras de fichas policiais, mostradores analógicos e tipografia datilografada para `GameHUD` e `CombatHUD`.
  - Papel pautado gasto, fotografias polaroid, recortes de jornal, alfinetes e barbante para o Quadro de Dedução (`InvestigationHUD`) e Inventário/Mapa (`RoguelikeHUD`).
  - Camadas de feedback de **Sanidade**: granulação analógica, manchas úmidas *tarashikomi* nas bordas e tipografia tremida (`Sanidade < 50%`); vinheta pulsante cardíaca e rabiscos nervosos (`Sanidade < 30%`).
- **Texturas Tileable de Ambiente (`128x128` px, `Nearest-Neighbor` + Bayer 4×4 + *tarashikomi*):**
  - Conjuntos por distrito e pelos 4 estados visuais da matriz 2×2 (**Dia/Noite × Normal/Corrompida**): concreto/ardósia da Pólis, madeira do Bar/Motel, asfalto rachado, cipós/raízes/fungos bioluminescentes da invasão Carbonífera e módulos procedurais do Vale/Hesperia/Subsolo.
- **Ambiente sonoro dinâmico (OGG/WAV):** paisagem sonora Normal vs. Corrompida (Dia/Noite), rádio AM/estática, chuva/vento na serra, zumbido de asas (`Sanidade < 50%`) e batimento cardíaco/distorção (`Sanidade < 30%`).
