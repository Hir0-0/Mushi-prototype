# DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md — Pacote Fechado de Assets da Demo MVP & Prompts Prontos para Gemini — MUSHI

> **Documento-alvo:** `docs/design/DEMO_ASSETS_PACK_AND_GEMINI_PROMPTS.md`
> **Objetivo:** Fechar um **pacote mínimo de 26 assets visuais + 12 arquivos de áudio CC0** para tornar a Demo MVP (4 salas-âncora do Ato 1) 100% jogável com visual coeso — acompanhado de **prompts prontos para o Gemini** travados na mesma paleta hex e técnica pixel art para evitar aparência de "colcha de retalhos de IA".

---

## 1. Como Evitar "AI Slop" ao Gerar Assets no Gemini (Fluxo Obrigatório)

O erro #1 ao gerar assets de jogo com IA é cada imagem sair com um estilo de pixel, contorno e iluminação diferentes. Siga **sempre** este protocolo de 3 passos:

1. **Use SEMPRE o Prefixo de Estilo Travado (Seção 2)** no topo de cada prompt.
2. **Peça fundo sólido magenta `#FF00FF`** em todos os sprites billboard, retratos recortados, folhagens e viewmodels de 1ª pessoa (nunca peça "fundo transparente" direto à IA — ela costuma desenhar quadriculado falso!).
3. **Pós-processamento rápido (30s por imagem antes de subir em `MUSHI/02_FINAL/`):**
   * Remova o fundo `#FF00FF` (varinha mágica tolerância `15` no Aseprite / GIMP / Photopea).
   * Redimensione para a resolução exata da tabela usando **obrigatoriamente `Nearest-Neighbor` / Vizinho Mais Próximo** (NUNCA bicúbico/bilinear, senão borra os pixels!).
   * Salve como `.png` com o **nome exato** listado abaixo e suba na pasta correspondente de `MUSHI/02_FINAL/` no Google Drive para o chat de Assets integrar.

---

## 2. Prefixo Mestre de Estilo (Cole no Topo de Todo Prompt no Gemini)

### Prefixo A — Para Texturas de Ambiente Tileable (`128×128`)
```text
STYLE LOCK: Retro PS1/N64 era low-resolution pixel art game texture, crisp nearest-neighbor hard pixels, NO anti-aliasing, NO smooth gradients, NO photorealism, NO 3D render lighting, NO perspective distortion. Flat orthographic top-down/front-on view, seamlessly tileable on all 4 edges, ordered 4x4 Bayer dithering for shadows and surface wear. Strictly muted 1980s Pacific Northwest melancholic horror palette (slate gray #4B5259, damp concrete #787E82, washed dark wood #594639, pine #283830, sickly moss #4D6632, rust #6E3B2B, deep shadow #0B0F10). Subtle organic tarashikomi damp/fungal stains with irregular wet edges.
```

### Prefixo B — Para Sprites Billboard, Folhagem, Viewmodels & Ícones (`256×256` / `64×64`)
```text
STYLE LOCK: Retro PS1 horror / Shroom and Gloom inspired 2D pixel art game sprite, crisp hard pixel clusters, dark muted pixel outline (#141216), ordered 4x4 Bayer dithering, NO anti-aliasing, NO blur, NO anime style, NO modern glossy vector shading. Strictly isolated centered on a flat solid pure magenta background (#FF00FF) with ZERO drop shadow on the background and ZERO checkerboard pattern. Strictly muted 1980s Pacific Northwest melancholic noir palette (slate #4B5259, worn brown #5A3E2B, amber #E09F3E, damp moss #4D6632, pale chitin #C8F2D6, dark chitin #262129).
```

---

## 3. Lote 1 — 9 Texturas Tileable de Ambiente (`128×128` px → `02_FINAL/environment/`)

> *Nota para o chat Assets:* Os 4 IDs já existentes no manifesto (`floor_grid`, `wall_grid`, `ceiling_grid`, `door_marker`) podem mapear diretamente para os primeiros 4 arquivos abaixo na fase de transição, enquanto os demais entram como novos slots das 4 salas-âncora.

| # | Arquivo Final (`02_FINAL/environment/`) | Onde Entra na Demo | Prompt Pronto para o Gemini *(anexar Prefixo A no topo)* |
| :-: | :--- | :--- | :--- |
| 1 | `env_asphalt_wet.png` | Rua Principal (pista) | `Seamless tileable wet cracked 1980s mountain town asphalt road texture, dark damp slate tones (#222730, #4B5259), subtle rain sheen pixels, thin cracks with faint pale greenish fungal moss (#4D6632) creeping through seams, flat orthographic view.` |
| 2 | `env_wood_bar_floor.png` *(ou `floor_grid.png`)* | Bar Local (piso) | `Seamless tileable aged dark wooden floorboards for a 1980s Pacific Northwest roadhouse dive bar, horizontal worn planks (#594639, #3B2D24), subtle nail heads, damp tarashikomi water stains near seams, flat orthographic view.` |
| 3 | `env_wood_bar_wall.png` *(ou `wall_grid.png`)* | Bar Local (paredes) | `Seamless tileable 1980s dive bar interior wall texture: lower half dark scratched wood wainscoting panels (#594639), upper half faded tobacco-stained vintage wallpaper (#787E82, #8A7E42) with subtle organic damp fungal stains near the molding, flat front-on view.` |
| 4 | `env_concrete_coop_floor.png` *(ou `ceiling_grid.png` variante)* | Cooperativa (piso & concreto urbano) | `Seamless tileable cracked industrial concrete floor for an old rural agricultural cooperative warehouse, damp gray tones (#4B5259, #787E82), oil grime and faint greenish chemical runoff tarashikomi stains (#4D6632), flat orthographic view.` |
| 5 | `env_corrugated_metal_wall.png` | Cooperativa (paredes de chapa) | `Seamless tileable weathered vertical corrugated galvanized steel sheet wall for a 1980s rural farm warehouse, dull slate metal (#4B5259, #787E82) with streaks of wet rust (#6E3B2B) and dark damp moss along bottom seams, flat front-on view.` |
| 6 | `env_forest_mud_roots.png` | Trilha da Encosta (solo) | `Seamless tileable damp temperate rainforest trail ground inspired by Hoh Rain Forest, dark wet mud (#3A2E25), tangled twisted tree roots (#594639), fallen pine needles and faint pale fungal mycelium threads (#6B8068), flat orthographic top-down view.` |
| 7 | `env_bark_pine_moss.png` | Trilha da Encosta (troncos & nurse logs) | `Seamless tileable Pacific Northwest Sitka spruce tree bark heavily draped in damp olive-green moss (#283830, #4D6632) and small pale fungal shelf caps (#9ED9B6), rough vertical ridges, flat front-on view.` |
| 8 | `env_door_wood_analog.png` *(ou `door_marker.png`)* | Portas do Bar, Motel e Mercearia | `Single front-facing 1980s weathered heavy wooden entrance door inside a dark wood frame, small frosted glass top pane glowing faintly warm amber (#E09F3E), worn brass handle on right side, damp paint peeling at bottom edge, flat orthographic front view, centered filling the square canvas.` |
| 9 | `env_door_metal_coop.png` | Porta da Cooperativa & Delegacia | `Single front-facing rusted heavy industrial steel door for a 1980s agricultural warehouse, dull slate blue-gray metal (#4B5259) with rust streaks (#6E3B2B), heavy steel padlock hasp and scratched stencil markings, flat orthographic front view, centered filling the square canvas.` |

---

## 4. Lote 2 — 7 Sprites Billboard 2D (`256×256` px → `02_FINAL/character/` e `02_FINAL/environment/`)

| # | Arquivo Final | Papel na Demo | Prompt Pronto para o Gemini *(anexar Prefixo B no topo)* |
| :-: | :--- | :--- | :--- |
| 10 | `spr_martha_bar.png` | **Martha Kowalski** (Dona do Bar) | `Full-body front-facing 2D pixel art billboard sprite of a tired 50-year-old 1980s rural female bartender standing behind a counter, worn flannel shirt under a stained dark apron, holding a damp bar rag, stern anxious expression, muted earthy browns and grays (#594639, #787E82), centered on flat #FF00FF magenta background.` |
| 11 | `spr_clara_bar.png` | **Clara Kowalski** (Filha — Estágio 1) | `Full-body front-facing 2D pixel art billboard sprite of a nervous 19-year-old 1980s small-town woman in an oversized faded knitted sweater with long sleeves pulled down over her wrists, dark circles under tired eyes, pale muted olive and denim colors, hugging herself subtly, centered on flat #FF00FF magenta background.` |
| 12 | `spr_sheriff_graves.png` | **Xerife Arthur Graves** (Estágio 1) | `Full-body front-facing 2D pixel art billboard sprite of a stern 1980s rural county sheriff in a tan-gray uniform jacket, dark campaign hat casting shadow over eyes, leather utility belt, holding a rumpled handkerchief near his chest, rigid defensive posture, centered on flat #FF00FF magenta background.` |
| 13 | `spr_npc_sam_store.png` | **Sam Delgado** (Mercearia — base cotidiana) | `Full-body front-facing 2D pixel art billboard sprite of a weary 1980s general store owner wearing a faded green canvas shop apron over a plaid shirt, thin frame, standing with hands resting on apron pockets, muted slate and olive palette, centered on flat #FF00FF magenta background.` |
| 14 | `spr_enemy_worker_stage3.png` | **Operário Mutante** (1º Combate — Estágio 3) | `Full-body front-facing 2D pixel art horror creature sprite inspired by Shroom and Gloom and Silent Hill: former 1980s agricultural worker mid-metamorphosis into a humanoid insectoid, tattered blue-gray denim overalls torn by asymmetric pale chitinous plates (#262129, #6B8068), elongated segmented forearms, hunched eerie human silhouette, glowing pale yellow-green compound eyes (#E6F7B2) and a faint bioluminescent resin gland (#9ED9B6) visible at the upper shoulder/neck weak point, centered on flat #FF00FF magenta background.` |
| 15 | `spr_fern_sword_cross.png` | **Samambaias *Sword Ferns*** (Trilha — X-planes) | `2D pixel art game foliage clump of Pacific Northwest sword ferns mixed with damp dark moss and two tiny pale fungal stalks, cold moody forest greens (#283830, #4D6632), crisp silhouette for 3D billboard foliage planes, centered on flat #FF00FF magenta background.` |
| 16 | `spr_flora_night_biolum.png` | **`Flora Bioluminescente Noturna`** (Coleta exclusiva) | `2D pixel art botanical horror plant sprite: eerie Carboniferous night-blooming fungal flower with translucent pale jade-mint glowing petals (#9ED9B6, #C8F2D6) rising from dark mossy roots (#283830), haunting delicate silhouette, centered on flat #FF00FF magenta background.` |

---

## 5. Lote 3 — 4 Retratos Noir de Diálogo (`128×128` px → `02_FINAL/ui/`)

| # | Arquivo Final | Personagem | Prompt Pronto para o Gemini *(anexar Prefixo B no topo, trocar fundo para escuro `#14171A`)* |
| :-: | :--- | :--- | :--- |
| 17 | `por_john_mercer.png` | **John Mercer** | `Square close-up pixel art character portrait (head and shoulders) of a gaunt 35-year-old 1980s former detective in a worn brown trench coat collar (#5A3E2B), heavy stubble, exhausted haunted eyes, dramatic amber side lighting (#E09F3E) against deep noir shadow background (#14171A), inspired by Disco Elysium and PS1 horror portraits, crisp Bayer 4x4 dithering.` |
| 18 | `por_martha.png` | **Martha Kowalski** | `Square close-up pixel art character portrait of a stern worried 50-year-old woman with tied-back graying hair, warm dim bar amber lighting (#E09F3E) on one cheek, deep shadows (#14171A), tired guarded eyes, crisp PS1 noir pixel art with Bayer 4x4 dithering.` |
| 19 | `por_clara.png` | **Clara Kowalski** | `Square close-up pixel art character portrait of a frightened 19-year-old woman with wide dilated pupils, pale face, faint shadows under eyes, cool greenish-gray rim light (#6B8068) mixed with warm amber (#E09F3E), dark background (#14171A), crisp PS1 horror pixel art.` |
| 20 | `por_sheriff_graves.png` | **Xerife Arthur Graves** | `Square close-up pixel art character portrait of a weathered 52-year-old rural sheriff under the brim of a dark hat, deep frown lines, tense suspicious eyes in shadow, cold gray light (#787E82) against dark background (#14171A), crisp PS1 noir pixel art.` |

---

## 6. Lote 4 — 4 Viewmodels de 1ª Pessoa (`256×256` px → `02_FINAL/weapons/`)

> *Composição obrigatória:* mão/antebraço do sobretudo marrom de John (`#5A3E2B`) entrando pelo **canto inferior direito**, apontando em perspectiva 1ª pessoa para o centro-superior esquerdo!

| # | Arquivo Final | Equipamento | Prompt Pronto para o Gemini *(anexar Prefixo B no topo)* |
| :-: | :--- | :--- | :--- |
| 21 | `vm_flashlight.png` | **Lanterna Analógica (Pilha D)** | `First-person FPS viewmodel pixel art sprite entering from bottom-right corner: gloved detective hand with worn brown trench coat cuff (#5A3E2B) gripping a heavy 1980s ribbed black-and-steel D-cell flashlight aimed forward-left, faint warm amber glass lens (#E09F3E), crisp PS1/Doom style pixel art on solid #FF00FF magenta background.` |
| 22 | `vm_crowbar.png` | **Barra de Ferro Enferrujada** | `First-person FPS viewmodel pixel art sprite entering from bottom-right corner: worn brown trench coat sleeve (#5A3E2B) and rugged hand gripping a rusted dark iron crowbar (#4B5259, #6E3B2B) held ready at a diagonal angle, crisp retro FPS pixel art on solid #FF00FF magenta background.` |
| 23 | `vm_revolver_38.png` | **Revólver .38** | `First-person FPS viewmodel pixel art sprite entering from bottom-right corner: rugged detective hand with brown coat cuff (#5A3E2B) aiming a classic 1980s snub-nose .38 revolver with dull blued steel barrel (#222730, #4B5259) and worn walnut grip (#594639), crisp retro FPS pixel art on solid #FF00FF magenta background.` |
| 24 | `vm_extraction_kit.png` | **Kit de Extração de Esporos** | `First-person FPS viewmodel pixel art sprite entering from bottom-right corner: detective hand holding an analog 1980s steel-and-glass biological extraction syringe with a narrow brass plunger and empty glass vial tube (#C8F2D6 highlight), crisp retro FPS pixel art on solid #FF00FF magenta background.` |

---

## 7. Lote 5 — 2 Bases de UI Analógica (`256×256` / `64×64` → `02_FINAL/ui/`)

| # | Arquivo Final | Uso no `UI_UX_SPEC.md` | Prompt Pronto para o Gemini |
| :-: | :--- | :--- | :--- |
| 25 | `ui_notebook_paper.png` (`256×256`) | Fundo do **Caderno do Detetive** | `Seamless tileable aged 1980s detective notebook ruled paper texture in crisp pixel art, muted warm cream-beige (#E6DEC8, #CBBFA4), faint horizontal blue-gray ruled lines, subtle coffee ring and tiny dark olive damp edge stains, NO blur, flat orthographic top-down view.` |
| 26 | `ui_reticle_sheet.png` (`64×64` ou 5 ícones `16×16`) | **Retículo Dinâmico** (5 estados) | `Horizontal sprite strip of 5 minimal 16x16 pixel art UI crosshair icons on solid #FF00FF magenta background, pure off-white (#E6DEC8) with 1px dark outline (#14171A): 1) tiny dot, 2) tiny door outline, 3) tiny padlock, 4) tiny eye/magnifying glass, 5) clean open 4-tick FPS aim cross.` |

---

## 8. Pacote Mínimo de Áudio CC0 (10 SFX + 2 Ambiências → `02_FINAL/audio/`)

*(Como o Gemini foca em imagem, buscar estes 12 arquivos curtos CC0 no **Freesound.org** ou **Kenney Impact/Interface Sounds**, exportando em `.ogg` mono/estéreo leve):*

1. `amb_rain_fog_loop.ogg` — chuva fina + vento baixo na serra (Rua Principal / Trilha).
2. `amb_bar_radio_static_loop.ogg` — chiado quente de rádio AM + chuva abafada na janela (Bar Local).
3. `mus_dark_academia_cello_loop.ogg` — tema minimalista lento de violoncelo grave/piano melancólico (pausa em *yohaku*).
4. `sfx_door_bar_bell.ogg` — porta de madeira + sino metálico seco.
5. `sfx_door_locked_rattle.ogg` — maçaneta emperrada / cadeado trancado.
6. `sfx_door_unlock_key.ogg` — chave girando + clique de cadeado (`74-09-13`).
7. `sfx_flashlight_click.ogg` — clique mecânico pesado de lanterna de pilha D.
8. `sfx_step_asphalt.ogg` / `sfx_step_wood.ogg` / `sfx_step_concrete.ogg` / `sfx_step_mud.ogg` — 4 variações curtas de passo por superfície.
9. `sfx_revolver_38_shot.ogg` + `sfx_crowbar_chitin_hit.ogg` — disparo seco de `.38` e impacto surdo em quitina.
10. `sfx_extraction_syringe.ogg` + `sfx_swarm_buzz_low.ogg` — sucção de seringa de vidro e zumbido grave em `Sanidade < 50%`.
