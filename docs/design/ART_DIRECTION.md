# ART_DIRECTION.md — Direção de Arte Oficial — MUSHI

> **Documento-alvo:** `docs/design/ART_DIRECTION.md`
> **Versão:** 1.0 Oficial — **Alinhada ao que já foi construído em Godot (1ª pessoa FPS + cenários 3D low-poly pixel art + sprites billboard pixel art)**
> **Nota:** Referências de obras, justificativas ("o que pegamos emprestado") e prompts de estudo vivem em `REFERENCES.md` (sem duplicação).

---

## 1. Tese Estética: *Pólis* Anos 1980 Sufocada por Floresta Carbonífera

A direção visual traduz o conflito central de *MUSHI* — **cidade montanhesa analógica devorada por um fungo fóssil que transforma concreto em floresta e gente em inseto** — pela fricção controlada de três camadas:

1. **Cenários 3D Low-Poly Retrô com Texturas Pixel Art (PS1/N64 Tardia):** Arquitetura ortogonal enxuta e vegetação volumétrica simples revestidas por texturas *pixel art* (`64×64` / `128×128`) em filtro **`Nearest-Neighbor` (sem blur)** + *dithering* ordenado Bayer 4×4 nas sombras e na transição da neblina.
2. **Personagens, NPCs & Inimigos em Sprites Billboard Pixel Art (*Shroom and Gloom*):** Todos os NPCs e infectados são **sprites 2D pixel art em billboard** (orientados para a câmera em 1ª pessoa) com quadros expressivos de silhueta, estágios de metamorfose (0–4) e camadas emissivas dedicadas para **olhos compostos** e **glândulas de extração** sob a lanterna.
   * *Por que funciona:* Mantém viabilidade real de produção para 1 Diretor (sem rigging/skinning 3D caro de 16 personagens + monstros) e cria um efeito de estranheza tátil — figuras humanas/insetoides recortadas emergindo da neblina 3D.
3. **Nevoeiro *Silent Hill* + Invasão *Green Hell* + Vazio *Ma*:** O *distance fog* do 3D retrô atua como parede narrativa e *yohaku* (espaço negativo ativo); conforme o distrito vira **Corrompida**, *meshes* e *billboards* orgânicos de raízes, cipós e fungos bioluminescentes rompem as quinas de 90° da cidade.

---

## 2. Regras Técnicas de Produção (Godot & Pipeline de Assets)

> **Impacto direto para o PO / Chat de Assets (`docs/ASSETS_NEEDED.md`):** As metas antigas de `1024×1024 PBR` para `floor_grid`, `wall_grid`, `ceiling_grid` e `door_marker` devem ser **atualizadas** para o padrão retrô abaixo antes da produção de arte final em `02_FINAL/`.

* **Filtragem de textura:** `Nearest` / `Point` (nunca linear/mipmaps borrados); *dithering* Bayer 4×4 nos gradientes de luz e neblina.
* **Resolução (Texel Density consistente):**
  * **`64×64` px:** props analógicos pequenos (fitas cassete, frascos *phármakon*, chaves, pilhas, garrafas) e ícones de inventário/12 skills.
  * **`128×128` px (tileable):** pisos, paredes, tetos, portas, asfalto rachado, madeira do bar, cascas e folhagem.
  * **`256×256` px (ou sprites dedicados):** sprites billboard de NPCs/inimigos (altura padronizada para leitura limpa em 1ª pessoa) e elementos legíveis do **Quadro de Dedução Manual**.
* **Técnica *Tarashikomi* em Pixel Art:** Manchas de umidade, vazamento químico e colônias de esporos devem ter bordas orgânicas irregulares (tons escuros sobrepostos à base úmida) — proibido decalque circular repetitivo de "sujeira genérica".
* **Mira FPS limpa:** Se o projeto usar *vertex jitter* retrô leve no ambiente, ele é **obrigatoriamente desligado** durante o *zoom* da mira FPS do `Revólver .38`, garantindo leitura cirúrgica de **Placas Quitinosas**, **Olhos Compostos** e **Glândulas**.

---

## 3. Paletas Oficiais & Iluminação (4 Estados do Ciclo 5)

| Estado Visual | Paleta Hex Oficial | Iluminação & Distance Fog | Leitura de Gameplay |
| :--- | :--- | :--- | :--- |
| **Dia / Normal** *(Pólis Fria)* | Ardósia `#4B5259` · Concreto `#787E82` · Madeira `#594639` · Pinheiro `#283830` · Névoa `#BCC4C7` | Neblina branco-acinzentada (~18m); luz difusa fria sem sombras duras. | Leitura nítida de placas, fachadas e arquivos; olhos compostos não refletem; `Flora Noturna` fechada. |
| **Noite / Normal** *(Limiar Engawa)* | Azul-noturno `#161E2B` · Asfalto `#222730` · Âmbar `#E09F3E` · Sobretudo `#5A3E2B` · Névoa `#424E59` | Neblina fria (~10m); cones incandescentes quentes no Bar, Motel e postes. | Luz âmbar guia o jogador aos hubs seguros; lanterna passa a ser necessária fora dos postes. |
| **Dia / Corrompida** *(Agros em Invasão)* | Musgo ácido `#4D6632` · Ocre doente `#8A7E42` · Ferrugem `#6E3B2B` · Cinza-verde `#536154` · Névoa `#6B8068` | Neblina baixa esverdeada (~10m); partículas orgânicas em fachos de sol pálido. | Cipós e manchas *tarashikomi* tomam quinas e ruas; poços exalam vapor constante; Sanidade cai sem filtro. |
| **Noite / Corrompida** *(Averno / Carbonífero)* | Preto-abissal `#0B0F10` · Verde-mefítico `#2B4F38` · Bioluminescência `#9ED9B6` / `#C8F2D6` · Quitina `#262129` · Reflexo ocular `#E6F7B2` | Neblina tóxica rente ao chão (~6m); breu total fora da lanterna exceto bioluminescência. | `Flora Noturna` acende; olhos compostos e glândulas refletem o feixe da lanterna; **Sanidade < 50%** gera falsos brilhos (*Saturação Cromática*). |

---

## 4. Linguagem de Formas, Câmera 1ª Pessoa & UI Diegética

### 4.1 Contraste de Formas (*Pólis* vs. *Inseto*)
* **Pólis (Humano/Analógico):** Ângulos retos de 90°, arquivadores metálicos, postes alinhados, balcões de madeira, letreiros de motel.
* **Agros / Povo Inseto (Mutação):** Diagonais assimétricas, carapaça segmentada, membros alongados e arcos tensos de filamentos miceliais (*Aracne*).

### 4.2 Câmera (100% 1ª Pessoa Contínua)
* **Exploração & Investigação:** 1ª pessoa livre (`PlayerController` já implementado), com atenção à escala vertical (torres da Hesperia, postes altos e dossel sufocante reforçando o isolamento de John).
* **Diálogos:** Permanecem em **1ª pessoa** olhando para o sprite billboard do NPC + **retrato ilustrado em pixel art** no painel de diálogo noir (com leve inclinação de câmera / vinheta pulsante quando **Sanidade < 50%** e uma skill contaminada intervém).
* **Combate & Mira FPS:** Câmera em 1ª pessoa com aproximação de mira ao disparar o `.38` (`2 AP`), evidenciando a arma em primeiro plano contra o sprite billboard do infectado iluminado pela lanterna, com destaque tátil na zona anatômica atingida.

### 4.3 UI Analógica Anos 1980 (Substituição dos `StyleBoxFlat` do HUD)
* **Proibido HUD sci-fi ou clean minimalista moderno.**
* **HUD de Exploração/Combate (`GameHUD` / `CombatHUD`):** Molduras sóbrias inspiradas em fichas policiais, mostradores analógicos e rótulos datilografados; retículo dinâmico discreto (ponto de inspeção vs. mira de precisão).
* **Inventário, Mapa & Quadro de Dedução (`InvestigationHUD` / `RoguelikeHUD`):** Papel pautado gasto, fotografias polaroid, recortes de jornal, alfinetes e barbante.
* **Feedback Visual de Sanidade:**
  * `Sanidade < 50%`: granulação analógica mais intensa, manchas úmidas *tarashikomi* nas bordas do bloco de notas, tipografia tremida nas falas contaminadas das 12 skills e pequenos falsos destaques cromáticos.
  * `Sanidade < 30%`: vinheta pulsante no ritmo cardíaco, distorção de áudio e rabiscos nervosos sobrepondo anotações.
