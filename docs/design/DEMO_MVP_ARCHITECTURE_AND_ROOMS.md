# DEMO_MVP_ARCHITECTURE_AND_ROOMS.md — Blueprint 3D, Portas Interativas & Fluxo da Demo MVP — MUSHI

> **Documento-alvo:** `docs/design/DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`
> **Objetivo:** Eliminar definitivamente o visual de *"cubo 12×12 com porta decorativa"* e especificar a **Demo MVP Jogável do Ato 1 (15–20 min)** nas **4 salas-âncora reais**, ancoradas em referências arquitetônicas concretas do mundo real e alinhadas ao padrão PS1/N64 low-poly + pixel art + sprites billboard (`ART_DIRECTION.md`).

---

## 1. Critério de Sucesso da Demo MVP ("Uma Noite em Ashpine")

A Demo MVP fecha o arco jogável completo do Ato 1 sem um único cubo de teste nem atalho de debug:
1. **Início (`ashpine_main_street` — Noite 1 / `DUSK`):** John chega a pé perto do sedã quebrado sob chuva fina e neblina fria. Vê as fachadas *false-front*, o letreiro âmbar do *Pinecrest Motel*, a janela acesa do Bar *The Rusty Lantern* e o Trator abandonado.
2. **Interrogatório & Hub (`rusty_lantern_bar`):** Abre a **porta física com sino**, interroga Martha e Clara (sprites billboard), ouve a Rádio AM 91.4, sofre a entrada do Xerife Graves e coleta o `Molho de Chaves (COOPERATIVA)`. Pode descansar no Bar ou no *Pinecrest Motel* para explorar o comércio de Dia.
3. **Investigação & Puzzle (`coop_archive_shed`):** Abre a **porta física trancada** com a chave (`+1 bloco`), explora o galpão com lanterna, coleta `Barra de Ferro` e `Kit de Extração`, resolve o puzzle **`84-07-TK`** e obtém as `Fichas dos Desaparecidos`.
4. **Clímax & Encerramento da Demo (`hillside_trail`):** Retorna ao Hub (pega o `.38` no sedã / confronta Martha / liga para o Cap. Miller), cruza o portão físico da Trilha da Encosta, enfrenta o **1º Operário Mutante** (combate 1ª pessoa + Lanterna + Barra de Ferro / `.38` + Extração Ativa) e alcança a **Barreira de Miasma** no topo — disparando a tela de encerramento elegante da Demo (*"Fim do Ato 1 — Para atravessar a névoa, você precisará do Ramo de Ouro"*).

---

## 2. Contrato de Portas Físicas Interativas (Fim do `Tab` de Debug)

> **Regra para o Engenheiro:** Na Demo MVP, **toda transição entre salas ocorre por portas, portões ou passagens físicas 3D** inspecionadas com `InteractionCaster` (`≤ 3.5m`–`4.5m`). A tecla `Tab` deixa de trocar sala e passa a abrir o **Caderno do Detetive**.

### 2.1 Anatomia Mínima de uma Porta (`InteractiveDoor3D`)
Nunca mais usar um retângulo plano colado na parede (`NorthDoorMarker`). Toda porta possui:
* **Batente 3D recuado** (`profundidade 0.25m`, largura `1.3m`, altura `2.3m`) criando sombra real na parede.
* **Folha de porta com textura `128×128`** (`env_door_wood_analog.png` ou `env_door_metal_coop.png`) + **maçaneta/barra metálica** + placa/etiqueta sutil acima do batente (sem `Label3D` flutuante).
* **Ponto de luz de orientação (quando aplicável):** arandela âmbar discreta acima da porta do Bar/Motel para leitura na neblina.

### 2.2 Estados da Porta & Feedback

| Estado | Comportamento ao Mirar (Retículo) | Ao Pressionar `[E]` |
| :--- | :--- | :--- |
| **`OPEN_INTRA`** *(mesmo distrito)* | Ícone de Porta + `[E] Entrar — The Rusty Lantern` | Som da porta/sino → corte seco *yohaku* (`0.35s` tela preta) → spawn voltado para o interior (`0 blocos`). |
| **`OPEN_INTER`** *(troca de distrito)* | Ícone de Porta + `[E] Ir ao Galpão da Cooperativa (+1 Bloco)` | Som de portão/passos → corte *yohaku* (`0.45s`) → avança `+1 bloco` no `WorldClock` → carrega destino. |
| **`LOCKED_KEY`** *(exige item)* | Ícone de Cadeado + `[E] Trancada — Requer Chave da Cooperativa` | Som metálico de tranca emperrada + breve linha de texto no rodapé (se possuir o item no inventário, destranca automaticamente com som de chave girando!). |
| **`LOCKED_MIASMA`** *(gating)* | Ícone de Alerta + `Miasma espesso — Impossível avançar sem Filtro` | Tosse seca, vinheta verde breve (`-5 Sanidade`) e recuo suave de câmera. |
| **`LOCKED_CLOSED`** *(horário/evento)* | Ícone de Cadeado + `Fechado à noite` (ex.: Mercearia à noite) | Som de batida seca na madeira + 1 linha curta diegética. |

---

## 3. Regra de Ouro de Arquitetura PS1 Real (Por que Deixa de Parecer Cubo)

Baseado na análise real de ambientes PS1 (*Silent Hill*, *Signalis*, *Silent Interiors*): **o que mata o "cubo genérico" não é excesso de polígonos — é silhueta + iluminação em bolsões + textura coesa**:
1. **Quebrar sempre o plano reto:** toda sala tem **rodapé (`0.18m`)**, **pilares/vigas salientes (`0.25m`)**, **janelas recuadas com batente** e **teto não-monolítico** (vigas de madeira no Bar, telhado inclinado em duas águas no Galpão, céu/neblina aberta na Rua e na Trilha).
2. **Proibido `OmniLight3D` branca no centro do teto:** substituir por **bolsões de luz** (`SpotLight3D` âmbar `#E09F3E` com queda curta nas lâmpadas pendentes e postes) cercados por **escuridão/neblina real** (`AmbientLight` baixa `0.15`–`0.28`), obrigando o jogador a usar a **Lanterna Analógica na mão (`SpotLight3D` acoplada à câmera, liga/desliga em `[F]` com clique sonoro)**.
3. **Zero `Label3D` flutuante sobre objetos/NPCs:** o cenário comunica por silhueta, luz e materiais; o nome só aparece em texto discreto sob o retículo quando o jogador olha diretamente para o alvo dentro do alcance.

---

## 4. Especificação Arquitetônica Real das 4 Salas-Âncora

### 4.1 Sala 1 — Rua Principal (`ashpine_main_street`)
* **Referência Real Pesquisada:** **Roslyn, Washington** (cidade mineira/madeireira histórica nas Montanhas Cascade — fachadas *false-front* de madeira e tijolo de 1 a 2 andares com alturas alternadas, varandas cobertas/toldos sobre calçada elevada contra chuva constante, postes de madeira com fios aéreos cruzando a rua).
* **Geometria & Quebra de Silhueta (`44m × 18m`, exterior sem teto):**
  * **Pista central (`12m` larg.):** asfalto molhado rachado (`env_asphalt_wet.png`) com meio-fio elevado (`+0.16m`) formando as duas calçadas de `3m`.
  * **Lado Norte — 4 Fachadas com Alturas Variadas (nunca um paredão plano!):**
    1. *Pinecrest Motel* (`10m larg. × 4.2m alt.`): varanda recuada (`1.5m`) sustentada por 3 postes de madeira + placa luminosa vertical âmbar/vermelha + **Porta Interativa `[D1]`** (Quarto 4 / Recepção).
    2. *The Rusty Lantern* (`10m larg. × 5.4m alt.` — *false-front* mais alto): janela frontal larga com emissão quente `#E09F3E` + toldo inclinado de zinco + **Porta Interativa `[D2]`** (`OPEN_INTRA → rusty_lantern_bar`).
    3. *Delgado's General Store* (`9m larg. × 4.6m alt.`): vitrine baixa emoldurada + placa horizontal pintada + **Porta Interativa `[D3]`** (`OPEN_INTRA` de Dia / `LOCKED_CLOSED` à Noite).
    4. *Posto Médico da Serra* (`9m larg. × 3.8m alt.`): cruz discreta fosca na parede + escada de 2 degraus + **Porta Interativa `[D4]`** (atendimento clínico).
  * **Lado Sul:** parede baixa de contenção + 3 postes de madeira inclinados com `SpotLight3D` âmbar voltado para baixo + fios escuros cruzando a rua + cabine de **Telefone Público** + muro de pinheiros billboard (`256×256`) sumindo na neblina.
  * **Extremo Oeste (`x = -20m`):** cobertura simples do **Posto da Estrada** + **Sedã de John** (blocos low-poly reconhecíveis com capô aberto e faróis apagados) + sprite billboard de **Roy Dawson** (de Dia).
  * **Centro da Pista (`x = 2m, z = 1m`):** **Trator Abandonado** (chassi + 4 rodas desiguais + cabine aberta + tufos billboard de samambaia/micélio no motor) atuando como marco visual e cobertura de combate.
  * **Saídas Físicas Interativas:**
    * **Portão Norte (entre Bar e Mercearia):** `OPEN_INTER` / `LOCKED_KEY` → `coop_archive_shed` (`+1 bloco`).
    * **Cerca/Trilha Leste (`x = +21m`):** `OPEN_INTER` → `hillside_trail` (`+1 bloco`, barrada pelo Xerife na Noite/Normal antes das Fichas).
* **Áudio & Superfície:** Passos em **asfalto molhado** + chuva fina contínua + vento distante.

---

### 4.2 Sala 2 — Bar Local *The Rusty Lantern* (`rusty_lantern_bar`)
* **Referência Real Pesquisada:** ***The Brick Saloon* (Roslyn, WA, est. 1889)** e **logger bars / roadhouses do Pacific Northwest** (*Toby's Tavern*, Coupeville WA) — interior longo de madeira escura, balcão de nogueira, *back-bar* com prateleiras de garrafas e espelho escurecido, lambri (*wainscoting*) até `1.1m`, teto com vigas de madeira expostas e cúpulas metálicas pendentes baixas.
* **Geometria & Quebra de Silhueta (`12m × 10m × 3.4m`):**
  * **Paredes em 2 faixas:** base de madeira escura até `1.1m` + parede superior envelhecida (`env_wood_bar_wall.png`) com 4 pilares verticais salientes (`0.2m`).
  * **Teto:** 4 vigas longitudinais de madeira escura (`0.25m × 0.3m`) com **3 luminárias pendentes** descendo até `2.25m` (cúpula cônica low-poly + `SpotLight3D` âmbar `#E09F3E`, deixando os cantos em penumbra real).
  * **Parede Sul (Entrada):** **Porta Interativa com sino** (`OPEN_INTRA → ashpine_main_street`) + **janelão frontal de `4m`** com cortina meia-altura mostrando a neblina e o poste externo (efeito *Engawa*).
  * **Centro-Norte — Balcão em L (`6.5m` compr. × `1.05m` alt. × `0.85m` prof.):**
    * 5 banquetas redondas baixas na frente; garrafa de **Uísque (*Letes*)** sobre o tampo; **Rádio AM 91.4** (caixa marrom com dial emissivo âmbar `#E09F3E`) e **Telefone de Disco** na ponta Leste (`1.2m` separados entre si).
    * Atrás do balcão: **back-bar** de `2.4m` de altura com prateleiras e garrafas (silhuetas low-poly/billboard) onde ficam os sprites billboard de **Martha Kowalski** (centro) e **Clara Kowalski** (direita).
  * **Canto Sudoeste:** 2 mesas de madeira com 4 cadeiras + mesa de **Henry Oakes** (Dia/Normal) com 2 potes de mel.
  * **Parede Norte-Oeste:** **Porta Interativa dos Fundos** abrindo para alcova contígua (`4m × 4m`) contendo a **Bancada Improvisada de Síntese 1** (frascos, bico/fogareiro, bloco de fórmulas) e a **Cama de Descanso Voluntário** (avança `Dia ↔ Noite`).
* **Áudio & Superfície:** Passos em **madeira rangente**, sino metálico na entrada, chiado quente do rádio AM e chuva abafada na vidraça.

---

### 4.3 Sala 3 — Galpão de Arquivos da Cooperativa (`coop_archive_shed`)
* **Referência Real Pesquisada:** **Prédios agrícolas do *Northern State Hospital* (Sedro-Woolley, WA)** e **galpões rurais de grãos/insumos dos anos 1950–80** — paredes de chapa metálica corrugada enferrujada, telhado inclinado em duas águas com tesouras de madeira/aço expostas, piso de concreto rachado com ralo central, portão corrediço de carga e escritório interno fechado por divisória de meia-parede + vidro quadriculado industrial.
* **Geometria & Quebra de Silhueta (`18m × 14m`, altura `3.2m` nas laterais subindo para `5.2m` na cumeeira):**
  * **Teto em duas águas + 4 tesouras estruturais expostas** cruzando o vão no alto + **3 janelas altas (*clerestory*)** na lateral Leste jogando fachos frios oblíquos (Dia) ou breu total (Noite).
  * **Paredes:** chapa corrugada (`env_corrugated_metal_wall.png`) com manchas úmidas *tarashikomi* perto do chão; portão corrediço metálico emperrado na parede Norte.
  * **Divisória do Escritório (Quadrante Sudeste, `6m × 7m`):** meia-parede de madeira (`1.1m`) + moldura metálica escura com **painéis de vidro sujo semitransparente** até `2.6m` + vão de porta sem folha (dando visão direta entre o escritório e a doca Norte!).
  * **Mobiliário & Pontos de Interesse (Puzzle `84-07-TK`):**
    * **Doca Norte:** 3 tambores metálicos (1 tombado vazando lama verde escorrendo até a **grade do ralo central `[I4]`**), **Manifesto de Carga (`07`)** sobre tambor, **Bancada de Ferramentas** com a **`Barra de Ferro Enferrujada`** (brilho metálico sob lanterna).
    * **Recepção Oeste:** mesa comprida de triagem com pilhas de jornais (**Jornal da Perfuração — `84`**) e armário metálico aberto com o **`Kit de Extração de Esporos`**.
    * **Escritório de Arquivos:** escrivaninha com xícara mofada e **Livro de Ponto (`TK` — Tomasz Kowalski)** + **Arquivo Metálico Verde-Oliva de 4 Gavetas** com **Cadeado Interativo `84-07-TK`** (abre tela diegética simples de 3 discos → entrega `Fichas dos Desaparecidos` + `Mapa Rural`).
  * **Porta Sul:** **Porta Interativa de volta à Rua Principal** (`OPEN_INTER → ashpine_main_street`, `+1 bloco`).
* **Áudio & Superfície:** Passos ecoando em **concreto úmido**, goteira lenta no ralo metálico e vento vibrando as chapas de zinco (silêncio *yohaku*).

---

### 4.4 Sala 4 — Trilha da Encosta (`hillside_trail`)
* **Referência Real Pesquisada:** ***Hoh Rain Forest* (Olympic National Park, Washington — *Hall of Mosses* / *Hoh River Trail*)** — floresta temperada úmida com gigantescos *Sitka Spruce* / *Douglas Fir* verticais, ***nurse logs*** (troncos caídos massivos cobertos de musgo que servem de cobertura natural), tapete denso de ***sword ferns* (samambaias espada)** e neblina baixa entre troncos.
* **Geometria & Quebra de Silhueta (`56m` sinuoso, desnível real `+4.0m` do Sul ao Norte, sem teto):**
  * **Terreno em rampa orgânica (fim do chão plano!):** caminho de terra úmida e raízes (`env_forest_mud_roots.png`) serpenteando suavemente em "S" largo entre taludes laterais baixos (`+1.2m` a `+2.0m`), criando barreiras naturais sem paredes invisíveis artificiais.
  * **Corredor Vertical de Pinheiros (efeito *Shôrin-zu Byôbu*):** 18–24 troncos low-poly (cilindros de 6–7 lados com casca musgosa `env_bark_pine_moss.png`, `10m–14m` de altura) sumindo na neblina + **billboards cruzados (`X-planes`) de samambaias *sword ferns*** (`spr_fern_sword_cross.png`) margeando toda a trilha.
  * **3 Trechos com Ritmo *Sandô*:**
    1. **Base (`0–16m`, elevação `0 → +1.0m`):** fim do asfalto, placa de madeira, cerca de arame arrombada (`obj_trail_fence`), foco de `Esporo Pálido` e **Passagem Sul de Retorno** (`OPEN_INTER → ashpine_main_street`, `+1 bloco`).
    2. **Clareira dos Postes Quebrados (`16–42m`, arena `14m × 16m`, elevação `+1.0 → +2.5m`):** 2 postes de telefone inclinados com fios pendentes, **`Nurse Log` caído (`3.5m × 0.9m` alt.)** como cobertura tática de combate em 1ª pessoa, mochila de morador, foco de **`Flora Bioluminescente Noturna`** (`spr_flora_night_biolum.png`, emissiva `#9ED9B6` só em Noite/Corrompida) e spawn do **1º Operário Mutante** (sprite billboard `256×256` com olhos emissivos `#E6F7B2` a `12m` na neblina).
    3. **Gargalo de Miasma (`42–56m`, `6m` larg., elevação `+2.5 → +4.0m`):** estreitamento entre paredões de raízes, placa enferrujada da **Hesperia Agroquímica**, nuvem densa esverdeada de partículas/fog e **Barreira de Miasma (`LOCKED_MIASMA`)** que encerra a Demo MVP (ou abre o Ato 2 se o jogador tiver sintetizado o `Filtro "Ramo de Ouro"`).
* **Áudio & Superfície:** Passos em **terra/lama úmida**, vento nas copas altas, estalos sutis de madeira e zumbido baixo aproximando-se na clareira.

---

## 5. Checklist de Game Feel Obrigatório para a Demo MVP

Para matar a sensação de "câmera flutuando em protótipo" nos primeiros 5 segundos:
1. **Lanterna na Mão (`[F]`):** `SpotLight3D` acoplada à câmera com atraso suave (*sway* leve de `0.06s`) + som de clique metálico ao ligar/desligar.
2. ***Headbob* Sutil:** oscilação senoidal leve (`±0.035m` vertical) sincronizada aos passos (desligada durante mira FPS do `.38` e reduzida em opção de acessibilidade).
3. **Passos por Material:** 4 bancos curtos de som (`asphalt`, `wood`, `concrete`, `mud`) disparados pelo passo.
4. **Pós-processamento Retrô Leve:** shader de *dithering* Bayer 4×4 sutil + granulação analógica leve + vinheta reativa à Sanidade (`< 50%` e `< 30%`).
5. **Corte *Yohaku* em Portas:** fade preto curto (`0.35s` intra / `0.45s` inter-distrito) acompanhado do som da porta — nunca teleporte seco instantâneo.
