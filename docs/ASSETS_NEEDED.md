# Assets Necessários e Mapa de Placeholders — Mushi Prototype

Este arquivo é a versão legível do manifesto [`assets_manifest.json`](../assets_manifest.json) e acompanha todos os **placeholders** em uso no repositório, seu status de sincronização com o Google Drive e o backlog de **assets finais** necessários para o fluxo do chat **"Engenheiro de Assets"**.

- **Última sincronização:** `2026-12-08T19:18:30Z`
- **Pasta no Google Drive (`MUSHI/`):** https://drive.google.com/drive/folders/1h78D4Xch9V_UzVK98rirPQ54RfTCjMDf
- **Guia de sincronização:** [`docs/ASSETS_SYNC.md`](ASSETS_SYNC.md)

---

## 1. Manifesto de Placeholders Catalogados (Arquivos em Disco)

Estes são os **5 arquivos de placeholder** atualmente existentes em `assets/placeholders/` e sincronizados com o Google Drive. Para substituir qualquer um deles, envie o arquivo final com o **mesmo nome** para a pasta correspondente em `02_FINAL/`.

| ID | Categoria | Status | Formato | Dimensões finais esperadas | Caminho no Repo | Caminho no Drive (`02_FINAL`) | Onde é usado | Notas (placeholder atual + esperado) |
|---|---|---|---|---|---|---|---|---|
| `floor_grid` | `environment` | `placeholder` | `png` | `1024x1024` | `assets/placeholders/floor_grid.png` | `02_FINAL/environment/floor_grid.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` | Placeholder 64x64 (grade cinza-esverdeada). Esperado: textura PBR de piso úmido/madeira com esporos fúngicos (tileable 1024x1024). |
| `wall_grid` | `environment` | `placeholder` | `png` | `1024x1024` | `assets/placeholders/wall_grid.png` | `02_FINAL/environment/wall_grid.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` | Placeholder 64x64 (grade azul-acinzentada). Esperado: textura PBR de parede de concreto/papel de parede deteriorado (tileable 1024x1024). |
| `ceiling_grid` | `environment` | `placeholder` | `png` | `1024x1024` | `assets/placeholders/ceiling_grid.png` | `02_FINAL/environment/ceiling_grid.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` | Placeholder 64x64 (grade grafite escuro). Esperado: textura PBR de teto com infiltrações e micélio (tileable 1024x1024). |
| `door_marker` | `environment` | `placeholder` | `png` | `1024x1024` | `assets/placeholders/door_marker.png` | `02_FINAL/environment/door_marker.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` | Placeholder 64x64 (retângulo marrom indicando porta Norte, projetado via `uv1_triplanar`). Esperado: textura 1024x1024 de porta de madeira/metal com batente. |
| `project_icon` | `ui` | `placeholder` | `png` | `512x512` | `assets/placeholders/project_icon.png` | `02_FINAL/ui/project_icon.png` | `project.godot` | Placeholder 64x64. Esperado: ícone oficial do jogo (512x512 PNG). |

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

| Elemento Procedural | Onde é usado | Descrição atual | Asset final esperado |
|---|---|---|---|
| Barras estilizadas via `StyleBoxFlat` | `ui/game_hud.gd` | Retângulos coloridos (HP vermelho, Stamina verde, Sanidade roxo, AP dourado) | Tema de UI definitivo (ícones das 4 barras, moldura noir/orgânica, fonte tipográfica) |
| Mira central `ColorRect` 6x6 | `ui/game_hud.gd` | Quadrado branco centralizado | Sprite de retículo dinâmico (exploração vs mira FPS de combate) |
| Caixas 3D `BodyHitbox` + `WeakPointHitbox` | `systems/combat/enemy_target_3d.gd` | Tronco colorido + cubo laranja emissivo no topo + `Label3D` | Modelos 3D/sprites dos infectados insetoides (*Operário Esporulado*, *Carapaça Espreitadora*) com ponto fraco anatômico |
| Botões de carta/ação via `Button` padrão | `ui/combat_hud.gd` | Barra textual de ações (`[1]..[4]` e `Passar Turno`) | Cartas ilustradas com ícones elementais, custo de AP/Stamina e SFX de clique/disparo |
| Caixas 3D `InvestigableObject3D` + `Label3D` | `systems/investigation/investigable_object_3d.gd` | Blocos coloridos com emissão leve representando pistas (*Amostra de Micélio*, *Bilhete Rasgado*), baús de suprimentos e NPC (*Sobrevivente Assustado*) | Modelos 3D/sprites de objetos investigáveis, caixas de loot e modelo/retrato do NPC sobrevivente |
| Painéis de Diálogo, 12 Skills e Dedução | `ui/investigation_hud.gd` | Painéis `StyleBoxFlat` e botões textuais com `FOCUS_NONE` | Layout ilustrado de diário noir, 12 ícones das skills mentais e retratos de diálogo |
| Salas procedurais 3D + Painéis de Inventário/Mapa | `systems/roguelike/procedural_room_builder.gd`, `ui/roguelike_hud.gd` | Salas com variação cromática por `RoomType`, portas com `Label3D` e painéis textuais de Inventário/Mapa | Módulos arquitetônicos temáticos por bioma/sala, ícones dos itens do inventário e minimapa ilustrado |

---

## 3. Packs Gratuitos Recomendados (itch.io / CC0) para Prototipagem Rápida

Caso queira enriquecer os protótipos antes da arte autoral (enviando os arquivos desejados em `02_FINAL/` com os nomes do manifesto):

- **Texturas de prototipagem 3D**: *Kenney Prototype Textures* (CC0 — https://kenney.nl/assets/prototype-textures)
- **Ícones de UI/HUD**: *Kenney Game Icons* (CC0 — https://kenney.nl/assets/game-icons)
- **Áudio placeholder (passos, UI, ambiente)**: *Kenney Impact & Interface Sounds* (CC0)

---

## 4. Backlog de Assets para Próximos Ciclos

### Ciclo 2 (Combate Stub — pendências visuais/sonoras)
- Sprites/modelos placeholder de inimigo insetoide (corpo + destaque visual de ponto fraco).
- Efeito sonoro de disparo, acerto crítico em ponto fraco e troca de turno.
- Cartas/ícones de habilidades básicas.

### Ciclo 3 (Investigação & 12 Skills)
- 12 ícones para as skills mentais (Intelecto, Psique, Físico, Motor).
- Objetos 3D/sprites de pistas investigáveis (documento, amostra fúngica, fotografia).
- Retratos placeholder do protagonista e de 1–2 NPCs sobreviventes.

### Ciclo 4+ (Procedural & Polimento)
- Módulos arquitetônicos de salas metroidvania (corredores, portas, móveis).
- Ambiente sonoro dinâmico (cidade normal vs cidade corrompida, baixa sanidade).
