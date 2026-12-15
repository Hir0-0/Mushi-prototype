# REFERENCES.md (v2 — Canon Final) — Referências Justificadas, Arquitetura Real & Direção Sonora — MUSHI

> **Documento-alvo:** `docs/design/REFERENCES.md`
> **Versão:** 2.0 Oficial (alinhada a `CANON_MASTER.md` — incorpora *Silent Hill f*, *Sulfur* e *Ovates of the Wheel* mantendo as 4 referências arquitetônicas reais pesquisadas e a direção sonora).

---

## 1. Matriz de Referências Oficiais do Projeto

| Referência | Eixo Principal | O que Pegamos Emprestado | Por que Só Funciona Assim em *MUSHI* |
| :--- | :--- | :--- | :--- |
| ***Silent Hill f*** | **Atmosfera, Level Design & Monstros** | Horror orgânico de beleza grotesca, arquitetura urbana tomada por flora parasita e anatomia monstruosa perturbadora. | Traduz a visão da **Rainha Emily** e da consciência da Terra: a transformação de Ashpine em colmeia é fascinante e repulsiva (*body horror* na excelência). |
| ***Sulfur*** | **Combate em Tempo Real** | Tiroteio em primeira pessoa ágil, responsivo e visceral, peso de armas analógicas, recarga manual sob tensão e leitura rápida de alvos. | Substitui turnos/AP travados por combate dinâmico que exige movimentação, mira precisa em hexoplacas/olhos compostos e uso imediato de *phármakon*. |
| ***Shroom and Gloom*** | **Estilo Visual Fúngico & Billboards** | Sprites billboard 2D expressivos em ambientes 3D de 1ª pessoa, paletas úmidas contrastadas com bioluminescência fúngica. | Dá identidade própria às Minas Abandonadas, aos casulos e às colônias de *Athropodaceae Insectaria* com escopo viável para 1 Diretor. |
| ***Ovates of the Wheel*** | **Estilo Visual Low-Poly / Pixel Art** | Geometria *low-poly* sombria, texturização *pixel art* nítida, iluminação dramática em bolsões e atmosfera *noir* opressiva. | Ancora a *pólis* decadente dos anos 1980 (Motel, Delegacia, Bar, Drive-in fechado) no *soft-tech* analógico. |
| ***Disco Elysium*** | **12 Skills & Diálogos** | Vozes mentais com checagens passivas e testes ativos que comentam, ajudam ou sabotam a investigação. | Materializa o PTSD (`15→0`), o efeito *Letes* do álcool e a contaminação de **Actéon** (`< 50%`) em Ashpine. |
| ***Signalis* & *Silent Hill 2*** | **UI Diegética** | Exploração limpa quase sem HUD, menus táteis analógicos e feedback visual integrado ao universo. | Sustenta o **Caderno do Detetive** unificado e elimina painéis de debug (`UI_UX_SPEC.md`). |
| ***Ma* (Okano) & *Dark Academia*** | **Espaço-Tempo & Trilha Sonora** | *Yohaku* (vazio da neblina e pausa sonora), *engawa* (Motel/Bar), *sandô* (subida às minas), *tarashikomi* e cordas graves com pausas abruptas. | Une o silêncio investigativo ao choque do combate em tempo real e à contagem `15→0`. |

---

## 2. Referências Arquitetônicas Reais (Ancoragem dos Locais de Ashpine)

| Referência Real | O que Pegamos Emprestado | Aplicação Concreta em Ashpine |
| :--- | :--- | :--- |
| **Roslyn, Washington** *(Cascade Mountains)* | Cidade mineira/madeireira com fachadas *false-front* de alturas alternadas, toldos sobre calçada elevada e postes de madeira. | Quebra paredes retas na Rua Principal / Praça Central e ancora o passado minerador de 100 anos. |
| ***The Brick Saloon* (Roslyn, WA) & *Logger Bars* do PNW** | Balcão longo de nogueira, *back-bar* com espelho escurecido, lambri até `1.1m`, vigas no teto e cúpulas pendentes baixas. | Cria bolsões de luz âmbar `#E09F3E` cercados por cantos escuros no **Bar Local**. |
| ***Northern State Hospital* Farm Buildings (WA) & Galpões anos 50–80** | Telhado em duas águas com tesouras expostas, chapa corrugada enferrujada, divisória de meia-parede + vidro quadriculado e ralo central. | Estrutura o **Galpão da Cooperativa** e o **Pátio Industrial Abandonado** com linhas de visão reais em 1ª pessoa. |
| ***Hoh Rain Forest* (Olympic National Park, WA)** | *Sitka Spruce* gigantes sumindo na neblina, ***nurse logs*** cobertos de musgo e tapete de *sword ferns*. | Modela o **Bosque** e a **Floresta** como mata temperada úmida (não selva tropical), com cobertura tática real no combate *Sulfur*. |

---

## 3. Direção Sonora (*Digital Storytelling* + *Ma*)

* **Trilha Base:** *Dark academia* clássica (violoncelo grave sustentado, piano melancólico, cordas em tonalidade menor).
* **Silêncio *Yohaku*:** Recuo súbito para vento/respiração em viradas dramáticas, entrada do Xerife e durante a **contagem `15→0`** de PTSD.
* **Diegese Anos 1980:** Rádio AM 91.4 chiando, telefone de disco, fita cassete, sino da porta do bar, clique metálico de lanterna e recarga manual do `.38`.
* **Áudio Adaptativo:** Abaixo de `50%` Sanidade surgem zumbidos de asas e estática; em combate tempo real, estalos de quitina indicam flanqueamento e disparos atraem castas da região.

---

## 4. Prompts de Conceito Atualizados (Concept Art / Lookdev)

1. **Rua de Ashpine & Motel (Noite / Normal — *Ovates of the Wheel* + *Silent Hill f*):**
   > *"First-person late 1980s isolated mountain logging and coal town street at night, retro PS1 low-poly 3D aesthetic inspired by Ovates of the Wheel with crisp pixel art textures and 4x4 dithering, thick cold fog, wet cracked asphalt, warm amber tungsten light spilling from a roadside motel hub, melancholic noir atmosphere, no modern tech."*
2. **Floresta & Minas Abandonadas (Noite / Corrompida — *Silent Hill f* + *Shroom and Gloom*):**
   > *"Overgrown Carboniferous fungal infestation swallowing abandoned 1980s coal mine structures at night, aesthetic blending Silent Hill f grotesque floral body horror and Shroom and Gloom retro pixel art textures, pulsing cocoons, pale bioluminescent mushrooms, low green hyperoxygenated mist, first-person flashlight beam revealing insectoid compound eyes."*
3. **Combate em Tempo Real (Visão FPS — *Sulfur* + *Body Horror*):**
   > *"First-person retro low-poly horror shooter view inspired by Sulfur, worn 1980s .38 revolver aiming at an insectoid-humanoid Stage 3 mutant 2D pixel-art billboard with ruptured skin, chitinous hexaplates and glowing compound eyes in green mountain fog, visceral gore (#6B1D24) and fungal spores in the air."*

---

## 5. Bibliografia Base

* **BULFINCH, Thomas.** *O Livro de Ouro da Mitologia (A Idade da Fábula)*. 26ª ed. Rio de Janeiro: Ediouro.
* **OKANO, Michiko.** *Ma – a estética do "entre"*. São Paulo: UNIFESP / Annablume.
* **GONÇALVES, Diogo Augusto.** *Digital Storytelling*. São Paulo: Centro Universitário Belas Artes de São Paulo, 2023.
* **SANTOS, Gabriel Miranda Cata Preta.** *Game Design Document Narrativo: MUSHI*. São Paulo: Centro Universitário Belas Artes de São Paulo, 2026.
