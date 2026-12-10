# Assets Necessários e Mapa de Placeholders — Mushi Prototype

Este arquivo é a versão legível do manifesto [`assets_manifest.json`](../assets_manifest.json) (`v2.1.0`) e acompanha:
- os **5 placeholders legados** em disco (`assets/placeholders/`) — **todos os 5 já substituídos por arte final pixel art** (4 espelhados do Lote 1 + ícone oficial `project_icon.png` `512×512`);
- o **pacote mínimo fechado da Demo MVP ("Uma Noite em Ashpine")**: **26/26 assets visuais pixel art integrados** (Lotes 1 a 5) + **15 áudios CC0 `.ogg` pendentes** (14 obrigatórios da §8 + 1 opcional `sfx_step_concrete.ogg` cobrindo as 4 superfícies da §5.3 de `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`);
- o **contrato determinístico de `repo_path`** para consumo pelo chat Engenheiro nas Frentes A (`#9`) e B (`#10`).

- **Última sincronização:** `2026-12-10T18:19:16Z`
- **Pasta no Google Drive (`MUSHI/`):** https://drive.google.com/drive/folders/1h78D4Xch9V_UzVK98rirPQ54RfTCjMDf
- **Backup dos originais Gemini (`03_REFERENCE/raw_gemini_demo_mvp/`):** `1eAm2_Fn4n2nrrSxAOmEVd35VEKAWc46l`
- **Guia de sincronização:** [`docs/ASSETS_SYNC.md`](ASSETS_SYNC.md)
- **Direção de arte oficial:** [`docs/design/ART_DIRECTION.md`](design/ART_DIRECTION.md)
- **Prompts travados & especificação do pacote Demo MVP:** [`docs/design/DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`](design/DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md)

---

## Padrão Técnico Oficial & Contrato Determinístico de `repo_path`

Conforme [`docs/design/ART_DIRECTION.md`](design/ART_DIRECTION.md) (§§1–2) e [`docs/design/DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`](design/DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md):

- **Filtragem obrigatória:** `Nearest-Neighbor` / `Point` (nunca linear ou mipmaps borrados) + *dithering* ordenado **Bayer 4×4** em gradientes de luz e neblina.
- **Pós-processamento aplicado nos 27 PNGs finais:** todos convertidos de JPEG `2048×2048` para PNG `Nearest-Neighbor`, com remoção de fundo `#FF00FF` + limpeza de halo magenta (*despill*) nos 11 sprites/viewmodels, crop justo no batente em `env_door_wood_analog.png` e montagem pixel-perfect `80×16` (`5×16×16`) em `ui_reticle_sheet.png`.
- **Contrato determinístico de `repo_path` para as Frentes A (`#9`) e B (`#10`):**
  - Todos os assets finais da Demo MVP seguem o espelho 1:1 com o Google Drive:
    - `res://assets/final/environment/<arquivo>.png` ← `02_FINAL/environment/` (**11/11 integrados**)
    - `res://assets/final/character/<arquivo>.png` ← `02_FINAL/character/` (**5/5 integrados**)
    - `res://assets/final/ui/<arquivo>.png` ← `02_FINAL/ui/` (**6/6 integrados**)
    - `res://assets/final/weapons/<arquivo>.png` ← `02_FINAL/weapons/` (**4/4 integrados**)
    - `res://assets/final/audio/<arquivo>.ogg` ← `02_FINAL/audio/` (**0/15 — pendentes**)
  - Os scripts de jogo devem carregar com `ResourceLoader.exists("res://assets/final/...")` (os 26 PNGs já estão em disco; os `.ogg` continuam com fallback silencioso até chegarem).

### Resumo Geral do Manifesto (`v2.1.0`)

| Categoria | Total | `placeholder` | `pending` | `ready` | `integrating` | `integrated` |
|---|---:|---:|---:|---:|---:|---:|
| `environment` | 15 | 0 | 0 | 0 | 0 | 15 |
| `character` | 5 | 0 | 0 | 0 | 0 | 5 |
| `ui` | 7 | 0 | 0 | 0 | 0 | 7 |
| `weapons` | 4 | 0 | 0 | 0 | 0 | 4 |
| `audio` | 15 | 0 | 15 *(14 obg. + 1 opc.)* | 0 | 0 | 0 |
| `fonts` | 0 | 0 | 0 | 0 | 0 | 0 |
| `vfx` | 0 | 0 | 0 | 0 | 0 | 0 |
| **Total** | **46** | **0** | **15** | **0** | **0** | **31** |

---

## 1. Placeholders Legados Substituídos em Disco (`assets/placeholders/`)

Os **5 arquivos legados** em `assets/placeholders/` foram atualizados com arte final pixel art (preservando os mesmos caminhos consumidos por `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` e `project.godot`). Os originais `64×64` permanecem arquivados em `MUSHI/01_PLACEHOLDERS/` no Drive para referência/rollback.

| ID | Categoria | Status | Formato | Dimensões | `repo_path` | Origem em `02_FINAL` | Onde é usado |
|---|---|---|---|---|---|---|---|
| `floor_grid` | `environment` | `integrated` | `png` | `128x128` | `assets/placeholders/floor_grid.png` | `02_FINAL/environment/env_wood_bar_floor.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` |
| `wall_grid` | `environment` | `integrated` | `png` | `128x128` | `assets/placeholders/wall_grid.png` | `02_FINAL/environment/env_wood_bar_wall.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` |
| `ceiling_grid` | `environment` | `integrated` | `png` | `128x128` | `assets/placeholders/ceiling_grid.png` | `02_FINAL/environment/env_concrete_coop_floor.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` |
| `door_marker` | `environment` | `integrated` | `png` | `128x128` | `assets/placeholders/door_marker.png` | `02_FINAL/environment/env_door_wood_analog.png` | `levels/test_room_builder.gd`, `systems/roguelike/procedural_room_builder.gd` |
| `project_icon` | `ui` | `integrated` | `png` | `512x512` | `assets/placeholders/project_icon.png` | `02_FINAL/ui/project_icon.png` | `project.godot` |

---

## 2. Pacote Fechado da Demo MVP — 26 Assets Visuais Integrados (Lotes 1 a 5)

### 2.1 Lote 1 — 9 Texturas Tileable de Ambiente (`128x128` PNG, `Nearest-Neighbor`)

| # | ID | Status | Dimensões | `repo_path` | `drive_final` | Onde Entra na Demo | Notas |
|---:|---|---|---|---|---|---|---|
| 1 | `env_asphalt_wet` | `integrated` | `128x128` | `assets/final/environment/env_asphalt_wet.png` | `02_FINAL/environment/env_asphalt_wet.png` | `ashpine_main_street` (pista) | Asfalto molhado rachado + musgo fúngico. |
| 2 | `env_wood_bar_floor` | `integrated` | `128x128` | `assets/final/environment/env_wood_bar_floor.png` | `02_FINAL/environment/env_wood_bar_floor.png` | `rusty_lantern_bar` (piso) | Tábuas de madeira escura + *tarashikomi*. Espelhado em `floor_grid.png`. |
| 3 | `env_wood_bar_wall` | `integrated` | `128x128` | `assets/final/environment/env_wood_bar_wall.png` | `02_FINAL/environment/env_wood_bar_wall.png` | `rusty_lantern_bar` (paredes) | Lambri escuro + papel de parede vintage manchado. Espelhado em `wall_grid.png`. |
| 4 | `env_concrete_coop_floor` | `integrated` | `128x128` | `assets/final/environment/env_concrete_coop_floor.png` | `02_FINAL/environment/env_concrete_coop_floor.png` | `coop_archive_shed` (piso & concreto urbano) | Concreto industrial rachado + escorrimento químico. Espelhado em `ceiling_grid.png`. |
| 5 | `env_corrugated_metal_wall` | `integrated` | `128x128` | `assets/final/environment/env_corrugated_metal_wall.png` | `02_FINAL/environment/env_corrugated_metal_wall.png` | `coop_archive_shed` (paredes) | Chapa galvanizada corrugada vertical com ferrugem e musgo na base. |
| 6 | `env_forest_mud_roots` | `integrated` | `128x128` | `assets/final/environment/env_forest_mud_roots.png` | `02_FINAL/environment/env_forest_mud_roots.png` | `hillside_trail` (solo) | Lama escura, raízes, agulhas de pinheiro e filamentos miceliais. |
| 7 | `env_bark_pine_moss` | `integrated` | `128x128` | `assets/final/environment/env_bark_pine_moss.png` | `02_FINAL/environment/env_bark_pine_moss.png` | `hillside_trail` (troncos & *nurse logs*) | Casca de *Sitka spruce* com musgo verde-oliva e fungos de prateleira. |
| 8 | `env_door_wood_analog` | `integrated` | `128x128` | `assets/final/environment/env_door_wood_analog.png` | `02_FINAL/environment/env_door_wood_analog.png` | `InteractiveDoor3D` (Bar, Motel, Mercearia) | Crop justo no batente + vidro âmbar + maçaneta de latão. Espelhado em `door_marker.png`. |
| 9 | `env_door_metal_coop` | `integrated` | `128x128` | `assets/final/environment/env_door_metal_coop.png` | `02_FINAL/environment/env_door_metal_coop.png` | `InteractiveDoor3D` (Cooperativa & Delegacia) | Porta de aço industrial enferrujado (`01`) com ferrolho de cadeado. |

### 2.2 Lote 2 — 7 Sprites Billboard 2D (`256x256` PNG RGBA, `Nearest-Neighbor`, Alpha limpo)

| # | ID | Categoria | Status | Dimensões | `repo_path` | `drive_final` | Papel na Demo |
|---:|---|---|---|---|---|---|---|
| 10 | `spr_martha_bar` | `character` | `integrated` | `256x256` | `assets/final/character/spr_martha_bar.png` | `02_FINAL/character/spr_martha_bar.png` | **Martha Kowalski** (Dona do Bar — `rusty_lantern_bar`) |
| 11 | `spr_clara_bar` | `character` | `integrated` | `256x256` | `assets/final/character/spr_clara_bar.png` | `02_FINAL/character/spr_clara_bar.png` | **Clara Kowalski** (Filha — Estágio 1 — `rusty_lantern_bar`) |
| 12 | `spr_sheriff_graves` | `character` | `integrated` | `256x256` | `assets/final/character/spr_sheriff_graves.png` | `02_FINAL/character/spr_sheriff_graves.png` | **Xerife Arthur Graves** (Estágio 1 — `ashpine_main_street` / `rusty_lantern_bar`) |
| 13 | `spr_npc_sam_store` | `character` | `integrated` | `256x256` | `assets/final/character/spr_npc_sam_store.png` | `02_FINAL/character/spr_npc_sam_store.png` | **Sam Delgado** (Mercearia — base cotidiana) |
| 14 | `spr_enemy_worker_stage3` | `character` | `integrated` | `256x256` | `assets/final/character/spr_enemy_worker_stage3.png` | `02_FINAL/character/spr_enemy_worker_stage3.png` | **Operário Mutante** (1º Combate — Estágio 3 — `hillside_trail`) |
| 15 | `spr_fern_sword_cross` | `environment` | `integrated` | `256x256` | `assets/final/environment/spr_fern_sword_cross.png` | `02_FINAL/environment/spr_fern_sword_cross.png` | **Samambaias *Sword Ferns*** (X-planes — `hillside_trail` / trator) |
| 16 | `spr_flora_night_biolum` | `environment` | `integrated` | `256x256` | `assets/final/environment/spr_flora_night_biolum.png` | `02_FINAL/environment/spr_flora_night_biolum.png` | **`Flora Bioluminescente Noturna`** (Coleta exclusiva — `hillside_trail`) |

### 2.3 Lote 3 — 4 Retratos Noir de Diálogo (`128x128` PNG, `Nearest-Neighbor`, fundo `#14171A`)

| # | ID | Categoria | Status | Dimensões | `repo_path` | `drive_final` | Personagem |
|---:|---|---|---|---|---|---|---|
| 17 | `por_john_mercer` | `ui` | `integrated` | `128x128` | `assets/final/ui/por_john_mercer.png` | `02_FINAL/ui/por_john_mercer.png` | **John Mercer** |
| 18 | `por_martha` | `ui` | `integrated` | `128x128` | `assets/final/ui/por_martha.png` | `02_FINAL/ui/por_martha.png` | **Martha Kowalski** |
| 19 | `por_clara` | `ui` | `integrated` | `128x128` | `assets/final/ui/por_clara.png` | `02_FINAL/ui/por_clara.png` | **Clara Kowalski** |
| 20 | `por_sheriff_graves` | `ui` | `integrated` | `128x128` | `assets/final/ui/por_sheriff_graves.png` | `02_FINAL/ui/por_sheriff_graves.png` | **Xerife Arthur Graves** |

### 2.4 Lote 4 — 4 Viewmodels de 1ª Pessoa (`256x256` PNG RGBA, `Nearest-Neighbor`, Alpha limpo)

| # | ID | Categoria | Status | Dimensões | `repo_path` | `drive_final` | Equipamento |
|---:|---|---|---|---|---|---|---|
| 21 | `vm_flashlight` | `weapons` | `integrated` | `256x256` | `assets/final/weapons/vm_flashlight.png` | `02_FINAL/weapons/vm_flashlight.png` | **Lanterna Analógica (Pilha D)** |
| 22 | `vm_crowbar` | `weapons` | `integrated` | `256x256` | `assets/final/weapons/vm_crowbar.png` | `02_FINAL/weapons/vm_crowbar.png` | **Barra de Ferro Enferrujada** |
| 23 | `vm_revolver_38` | `weapons` | `integrated` | `256x256` | `assets/final/weapons/vm_revolver_38.png` | `02_FINAL/weapons/vm_revolver_38.png` | **Revólver .38** |
| 24 | `vm_extraction_kit` | `weapons` | `integrated` | `256x256` | `assets/final/weapons/vm_extraction_kit.png` | `02_FINAL/weapons/vm_extraction_kit.png` | **Kit de Extração de Esporos** |

### 2.5 Lote 5 — 2 Bases de UI Analógica (`ui/`, PNG `Nearest-Neighbor`)

| # | ID | Categoria | Status | Dimensões | `repo_path` | `drive_final` | Uso (`UI_UX_SPEC.md`) |
|---:|---|---|---|---|---|---|---|
| 25 | `ui_notebook_paper` | `ui` | `integrated` | `256x256` | `assets/final/ui/ui_notebook_paper.png` | `02_FINAL/ui/ui_notebook_paper.png` | Fundo tileable do **Caderno do Detetive** (`#E6DEC8` / `#CBBFA4`, linhas pautadas, anel de café). |
| 26 | `ui_reticle_sheet` | `ui` | `integrated` | `80x16` | `assets/final/ui/ui_reticle_sheet.png` | `02_FINAL/ui/ui_reticle_sheet.png` | **Retículo Dinâmico** (strip horizontal pixel-perfect `5×16x16`: ponto, porta, cadeado, olho, cruz FPS `.38`). |

---

## 3. Pacote Mínimo de Áudio CC0 — Pendente (`.ogg` → `assets/final/audio/`)

> **Nota sobre contagem exata:** O título da §8 de `DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md` menciona "12 arquivos", porém seus 10 grupos enumeram explicitamente **14 arquivos `.ogg` obrigatórios**. Além disso, incluímos **1 arquivo opcional** (`sfx_step_concrete.ogg`) para cobrir integralmente as **4 superfícies** de passos (`asphalt`, `wood`, `concrete`, `mud`) da §5.3 de `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md` (caso ausente, fallback seguro para `sfx_step_asphalt.ogg`).

| # | Grupo §8 | ID | Status | Obrigatório? | Tipo | `repo_path` | `drive_final` | Uso na Demo MVP |
|---:|---|---|---|---|---|---|---|---|
| 1 | 1 | `amb_rain_fog_loop` | `pending` | Sim | Loop ambiente | `assets/final/audio/amb_rain_fog_loop.ogg` | `02_FINAL/audio/amb_rain_fog_loop.ogg` | Chuva fina + vento baixo (`ashpine_main_street`, `hillside_trail`) |
| 2 | 2 | `amb_bar_radio_static_loop` | `pending` | Sim | Loop ambiente | `assets/final/audio/amb_bar_radio_static_loop.ogg` | `02_FINAL/audio/amb_bar_radio_static_loop.ogg` | Chiado quente de rádio AM + chuva abafada (`rusty_lantern_bar`) |
| 3 | 3 | `mus_dark_academia_cello_loop` | `pending` | Sim | Loop música | `assets/final/audio/mus_dark_academia_cello_loop.ogg` | `02_FINAL/audio/mus_dark_academia_cello_loop.ogg` | Tema minimalista lento de violoncelo/piano (*yohaku*) |
| 4 | 4 | `sfx_door_bar_bell` | `pending` | Sim | SFX one-shot | `assets/final/audio/sfx_door_bar_bell.ogg` | `02_FINAL/audio/sfx_door_bar_bell.ogg` | Porta de madeira + sino metálico seco (Bar) |
| 5 | 5 | `sfx_door_locked_rattle` | `pending` | Sim | SFX one-shot | `assets/final/audio/sfx_door_locked_rattle.ogg` | `02_FINAL/audio/sfx_door_locked_rattle.ogg` | Maçaneta emperrada / cadeado trancado (`LOCKED_KEY`, `LOCKED_CLOSED`) |
| 6 | 6 | `sfx_door_unlock_key` | `pending` | Sim | SFX one-shot | `assets/final/audio/sfx_door_unlock_key.ogg` | `02_FINAL/audio/sfx_door_unlock_key.ogg` | Chave girando + clique de cadeado (`84-07-TK`) |
| 7 | 7 | `sfx_flashlight_click` | `pending` | Sim | SFX one-shot | `assets/final/audio/sfx_flashlight_click.ogg` | `02_FINAL/audio/sfx_flashlight_click.ogg` | Clique mecânico pesado da Lanterna Analógica `[F]` |
| 8 | 8 | `sfx_step_asphalt` | `pending` | Sim | SFX passo (`asphalt`) | `assets/final/audio/sfx_step_asphalt.ogg` | `02_FINAL/audio/sfx_step_asphalt.ogg` | Passos em asfalto molhado (`ashpine_main_street`) |
| 9 | 8 | `sfx_step_wood` | `pending` | Sim | SFX passo (`wood`) | `assets/final/audio/sfx_step_wood.ogg` | `02_FINAL/audio/sfx_step_wood.ogg` | Passos em madeira rangente (`rusty_lantern_bar`) |
| 10 | 8 | `sfx_step_mud` | `pending` | Sim | SFX passo (`mud`) | `assets/final/audio/sfx_step_mud.ogg` | `02_FINAL/audio/sfx_step_mud.ogg` | Passos em terra/lama úmida (`hillside_trail`) |
| 11 | 8 *(§5.3)* | `sfx_step_concrete` | `pending` | **Opcional** | SFX passo (`concrete`) | `assets/final/audio/sfx_step_concrete.ogg` | `02_FINAL/audio/sfx_step_concrete.ogg` | Passos em concreto úmido (`coop_archive_shed`; fallback `sfx_step_asphalt.ogg`) |
| 12 | 9 | `sfx_revolver_38_shot` | `pending` | Sim | SFX one-shot | `assets/final/audio/sfx_revolver_38_shot.ogg` | `02_FINAL/audio/sfx_revolver_38_shot.ogg` | Disparo seco do Revólver `.38` |
| 13 | 9 | `sfx_crowbar_chitin_hit` | `pending` | Sim | SFX one-shot | `assets/final/audio/sfx_crowbar_chitin_hit.ogg` | `02_FINAL/audio/sfx_crowbar_chitin_hit.ogg` | Impacto surdo da Barra de Ferro em quitina |
| 14 | 10 | `sfx_extraction_syringe` | `pending` | Sim | SFX one-shot | `assets/final/audio/sfx_extraction_syringe.ogg` | `02_FINAL/audio/sfx_extraction_syringe.ogg` | Sucção de seringa de vidro (Kit de Extração) |
| 15 | 10 | `sfx_swarm_buzz_low` | `pending` | Sim | Loop SFX | `assets/final/audio/sfx_swarm_buzz_low.ogg` | `02_FINAL/audio/sfx_swarm_buzz_low.ogg` | Zumbido grave em `Sanidade < 50%` e clareira do Operário Mutante |

---

## 4. Fontes CC0 Recomendadas para Áudio (Próxima Entrega)

- **Áudio CC0 (`.ogg` da §3):** *Freesound.org* (filtro licença `CC0`) e *Kenney Impact & Interface Sounds* (CC0 — https://kenney.nl/assets/impact-sounds / https://kenney.nl/assets/interface-sounds).

---

## 5. Backlog Pós-Demo MVP (Atos 2–3 — Ciclo Criativo 0)

> Referências: [`docs/design/ART_DIRECTION.md`](design/ART_DIRECTION.md), [`docs/design/GAMEPLAY.md`](design/GAMEPLAY.md) e [`docs/design/ITEMS_AND_SYNTHESIS.md`](design/ITEMS_AND_SYNTHESIS.md).

- **Outros 3 arquétipos inimigos (`256x256` billboard + camadas emissivas):** *Tecelã da Rede (Aracne)*, *Hospedeiro de Enxame (Aristeu & Proteu)* e *Vigia do Subsolo (Hesperia / Averno)*.
- **Ícones & props analógicos (`64x64` px, `Nearest-Neighbor`):** 5 Equipamentos (incl. `Gravador de Fita Portátil`), 5 Insumos cotidianos, 7 Espécimes/reagentes brutos, 6 Compostos *Phármakon* + `Uísque`, 12 ícones das skills mentais contaminadas e 9 provas físicas analógicas (`64x64` + `256x256`).
- **Tipografia & Camadas extras (`fonts/`, `vfx/`):** 1 fonte datilografada CC0 (`Special Elite` / `Courier Prime`) + 1 fonte legível com cobertura `pt-BR`/`en`/`fr`/`es`/`jp`; texturas de biomas dos Distritos 2–6 (Ato 2/3) e variantes de matriz 2×2 (**Dia/Noite × Normal/Corrompida**).
