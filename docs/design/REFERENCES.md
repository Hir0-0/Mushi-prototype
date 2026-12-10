# REFERENCES.md — Referências Justificadas, Direção Sonora & Prompts de Estudo — MUSHI

> **Documento-alvo:** `docs/design/REFERENCES.md`
> **Versão:** 1.0 Oficial (sem duplicar paletas hex nem especificações técnicas de `ART_DIRECTION.md`)
> **Regra Anti-Slop (Princípio 2):** Nenhuma referência entra "porque é legal". Cada entrada responde *o que pegamos emprestado*, *por que só funciona assim em MUSHI* e *qual clichê evitar*.

---

## 1. Referências Visuais, Espaciais e de Jogo

| Referência | O que Pegamos Emprestado | Por que Só Funciona Assim em *MUSHI* | Clichê a Evitar |
| :--- | :--- | :--- | :--- |
| ***Shroom and Gloom*** | **Sprites billboard 2D** expressivos habitando espaços 3D em **1ª pessoa** sob clima fúngico-sombrio. | Permite produzir 12 personagens + 4 NPCs cotidianos + 5 estágios de metamorfose com 1 Diretor e transforma o encontro na neblina em silhueta recortada perturbadora. | Evitar sprites "colados" sem sombra de contato ou sem iluminação coerente com a lanterna. |
| ***Silent Hill* (PS1/PS2)** | *Distance fog* agressivo por camadas, cidade isolada úmida, postes incandescentes e terror psicológico ligado à culpa. | Espelha o **efeito Letes** (memória apagada) e a cegueira institucional da *pólis* sob o Xerife Graves: John só enxerga o próximo limiar iluminado. | Evitar neblina cinza estática; alternar cinza-frio (Normal) para verde-mefítico baixo (Corrompida). |
| ***Silver Pines*** | Arquitetura de **cidade metroidvania conectada** com gating por ferramentas/chaves e retorno a distritos transformados. | Sustenta o vaivém investigativo entre Hub (Bar/Motel/Mercearia), Cooperativa, Vale e Hesperia enquanto os distritos decaem. | Evitar backtracking vazio: retornar a um distrito precisa mudar estado, NPCs, espécimes ou ameaças. |
| ***Green Hell*** | Dossel fechado, umidade constante, vegetação estrangulando estruturas e leitura tátil do solo hostil. | Materializa o projeto Carbonífero de Emily invadindo Ashpine: o mato bloqueia atalhos e abriga `Flora Noturna` e focos de extração. | Evitar verde tropical vibrante; manter paleta fria, úmida e melancólica de serra montanhesa. |
| ***Disco Elysium*** | **Vozes internas mentais** que comentam pistas, interrompem interrogatórios e podem **trair o protagonista**. | Em *MUSHI*, as 12 vozes não são só personalidade — elas são **contaminadas pelo fungo/sanidade (`< 50%`)**, transformando o próprio intelecto de John na matilha de Actéon. | Evitar parágrafos longos demais ou humor cínico fora de tom; manter registro noir seco e econômico. |
| ***Shôrin-zu Byôbu* (Tôhaku Hasegawa — *Ma*)** | Paisagem construída pelo vazio da neblina (*yohaku*), invertendo figura e fundo em gradações tonais. | Faz o nevoeiro retrô funcionar como dramaturgia ativa e respiro contemplativo, não apenas truque de performance. | Evitar corredores vazios sem marcação de escala ou pista sonora. |
| ***Tarashikomi* (Sôtatsu Tawaraya — *Ma*)** | Gota/mancha mais escura aplicada sobre superfície ainda úmida, gerando bordas orgânicas imprevisíveis. | Traduzido em *pixel art* para manchas de esporos, infiltrações nos poços e umidade nas paredes — servindo como pista ambiental legível. | Evitar manchas circulares simétricas ou genéricas de sujeira. |
| **Arquitetura *Engawa* e *Sandô* (*Ma* / Tadao Ando)** | Zonas intermediárias interno/externo (*engawa*) e percursos propositalmente lentos de transição (*sandô*). | O Bar e a varanda do Motel funcionam como *engawa*; a Trilha da Encosta desacelera o passo como *sandô* antes do submundo. | Evitar áreas de transição sem função mecânica ou tensão sensorial. |
| **Quadros Vazios do Mangá** *(Okano)* | Cortes abruptos para silêncio/vazio (tela preta breve com som ambiente isolado). | Usado em viradas dramáticas (ex.: chegar à porta da casa de Emily, corredor final antes da Cratera) e cortes *yohaku* em portas (`0.35s`). | Evitar *fade-to-black* demorado que quebre o fluxo investigativo. |

### 1.1 Referências Arquitetônicas Reais (4 Salas-Âncora da Demo MVP)

| Referência Real | O que Pegamos Emprestado | Por que Só Funciona Assim em *MUSHI* | Clichê a Evitar |
| :--- | :--- | :--- | :--- |
| **Roslyn, Washington** *(Cascade Mountains)* | Fachadas *false-front* de 1–2 andares em alturas variadas, toldos de madeira sobre calçada elevada e postes com fios aéreos. | Quebra o "paredão reto" da Rua Principal (`ashpine_main_street`) e ancora Ashpine numa cidade madeireira/mineira real e úmida dos anos 1980. | Evitar cidade genérica moderna ou "vila fantasma" de faroeste seco. |
| ***The Brick Saloon* (Roslyn, WA) & *Logger Bars* do PNW** | Balcão longo de nogueira, *back-bar* com espelho escurecido, lambri até `1.1m`, vigas de madeira e cúpulas pendentes baixas. | Substitui o "cubo com luz branca no centro" por bolsões de luz âmbar `#E09F3E` cercados por cantos escuros no *The Rusty Lantern*. | Evitar pub irlandês estereotipado ou neon exagerado de anos 80 *synthwave*. |
| ***Northern State Hospital* Farm Buildings (WA) & Galpões de Grãos anos 50–80** | Telhado inclinado em duas águas com tesouras expostas, chapa metálica corrugada enferrujada, divisória de meia-parede + vidro quadriculado e ralo central de concreto. | Dá leitura espacial real ao `coop_archive_shed` e permite enxergar a doca Norte através do vidro sujo do escritório em 1ª pessoa. | Evitar armazém genérico cheio de caixas de madeira empilhadas sem propósito narrativo. |
| ***Hoh Rain Forest* (Olympic National Park, WA)** | *Sitka Spruce* gigantes sumindo na neblina, ***nurse logs*** (troncos caídos cobertos de musgo) e tapete denso de *sword ferns* (samambaias espada). | Transforma a `hillside_trail` em floresta temperada fria e úmida (não selva tropical), usando *nurse logs* como cobertura tática real no 1º combate. | Evitar chão plano ou vegetação tropical saturada. |
| ***Signalis* & *Silent Hill 2* (UI Diegética)** | Tela de exploração quase sem HUD, menus táteis analógicos e feedback visual integrado ao universo. | Sustenta o **Caderno do Detetive** unificado e elimina o aspecto de "painel cinza de debug" (`UI_UX_SPEC.md`). | Evitar interfaces sci-fi minimalistas ou telas cheias de barras/atalhos fixos. |

---

## 2. Direção Sonora e Musical (*Digital Storytelling* + *Ma*)

Ancorada nas **funções narrativas da trilha musical** (Gorbman / Gonçalves) e no **áudio adaptativo** (Meneguette):

| Camada | Referência / Princípio | Aplicação Concreta em *MUSHI* |
| :--- | :--- | :--- |
| **Trilha Base** | *Dark academia* clássica (violoncelo sustentado, cordas graves, piano melancólico em tonalidade menor). | Sustenta a melancolia investigativa na Rua Principal e recua nos momentos de *yohaku*. |
| **Silêncio *Yohaku*** | Pausa abrupta após nota grave (Okano). | Na entrada do Xerife Graves no Bar ou no corredor final da Cratera, a música cai para uma única nota grave ou silêncio total, deixando vento, chuva e respiração. |
| **Áudio Diegético Anos 1980** | Rádio AM chiando, telefone de disco, fita cassete rebobinando, sino metálico de porta. | O rádio AM transmite em tempo real os alertas de Nora Bell; o sino do bar e da mercearia marca a presença física da *pólis*. |
| **Áudio Adaptativo (Sanidade & Enxame)** | Paisagem sonora reativa por estado. | Em **Sanidade < 50%**, zumbido de asas e estática de fita infiltram o ambiente; em combate, estalos de quitina indicam direção do enxame; disparos `.38` elevam o alerta acústico do distrito. |

---

## 3. Prompts de Estudo Conceitual (Alinhados a 1ª Pessoa + Billboard + Low-Poly Pixel Art)

Para pranchas de *lookdev* e alinhamento com o pipeline de Assets:

1. **Rua Principal (Noite / Normal — 1ª Pessoa, *Silent Hill* + *Engawa*):**
   > *"First-person perspective looking down a late 1980s isolated mountain town main street at night, PS1 retro low-poly 3D buildings with crisp 128x128 nearest-neighbor pixel art textures and subtle 4x4 dithering, thick cold gray fog hiding distant mountain ridges, wet cracked asphalt, abandoned rusted tractor with pale moss, warm amber incandescent light spilling from a wooden bar window and a small roadside motel sign, melancholic noir atmosphere, no modern electronics."*
2. **Trilha da Encosta (Noite / Corrompida — 1ª Pessoa + Billboard Insetoide):**
   > *"First-person view holding an analog flashlight beam along an overgrown 1980s mountain forest trail at night, retro low-poly 3D environment with crisp pixel art textures, humid Carboniferous ferns and fungal vines swallowing wooden utility poles, dense low-lying toxic greenish mist, pale bioluminescent mushrooms glowing softly, a haunting 2D pixel-art billboard humanoid insectoid creature in tattered work overalls standing in the mist with faint glowing compound eyes."*
3. **Interior do Bar *The Rusty Lantern* (1ª Pessoa — Hub Analógico):**
   > *"First-person view inside a dim smoky 1980s mountain town bar, retro low-poly 3D room with sharp pixel art textures, warm amber tungsten hanging lamps, worn wooden counter, rotary telephone, glowing AM radio dial, glass bottles and paper ledgers, a tired middle-aged female bartender rendered as an expressive 2D pixel-art billboard sprite behind the counter, quiet dark academia noir tension."*
4. **Espécime / Povo Inseto (Sprite Sheet / Billboard Estágio 3 — *Mirmidões*):**
   > *"2D pixel art character sprite sheet on neutral transparent background, crisp nearest-neighbor pixels, former 1980s rural worker in stage-3 fungal-insectoid metamorphosis, asymmetric pale chitinous plates over tattered overalls, elongated segmented arms, faint yellowish compound eyes and dorsal resin gland, melancholic body horror style inspired by Shroom and Gloom and retro PS1 horror."*

---

## 4. Bibliografia & Fontes Primárias

* **BULFINCH, Thomas.** *O Livro de Ouro da Mitologia (A Idade da Fábula)*. 26ª ed. Rio de Janeiro: Ediouro.
* **OKANO, Michiko.** *Ma – a estética do "entre"*. São Paulo: UNIFESP / Annablume.
* **GONÇALVES, Diogo Augusto.** *Digital Storytelling*. São Paulo: Centro Universitário Belas Artes de São Paulo, 2023.
* **SANTOS, Gabriel Miranda Cata Preta.** *Game Design Document Narrativo: MUSHI*. São Paulo: Centro Universitário Belas Artes de São Paulo, 2026.
