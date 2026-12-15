# ART_DIRECTION.md (v2 — Canon Final) — Direção de Arte, *Body Horror* & Estética — MUSHI

> **Documento-alvo:** `docs/design/ART_DIRECTION.md`
> **Versão:** 2.0 Oficial (alinhada a `CANON_MASTER.md` — *Silent Hill f* × *Sulfur* × *Shroom and Gloom* × *Ovates of the Wheel*; preserva o padrão técnico já integrado na `main` com 26 assets em `assets/final/`: cenários low-poly `128×128` pixel art + sprites billboard 2D `256×256` + viewmodels FPS).

---

## 1. Tese Estética: *Silent Hill f* × *Shroom and Gloom* × *Ovates of the Wheel*

A direção de arte de **Ashpine** funde a melancolia *soft-tech* dos anos 1980 com o terror orgânico visceral de *Athropodaceae Insectaria*:

1. **Retro Low-Poly + Pixel Art + Sprites Billboard 2D (*Ovates of the Wheel* + *Shroom and Gloom*):**
   * Cenários em geometria *low-poly* angular (silhuetas arquitetônicas reais, vigas, telhados em duas águas, iluminação em bolsões) revestidos com texturas *pixel art* (`64×64` / `128×128`) em filtro **`Nearest-Neighbor`** + *dithering* ordenado Bayer 4×4.
   * **Personagens, NPCs e Infectados em Sprites Billboard 2D Pixel Art (`256×256`):** preservam o pipeline viável já integrado na `main` (`assets/final/character/`) com expressividade fúngica estilo *Shroom and Gloom* e camadas emissivas para **olhos compostos** e **glândulas dorsais** sob a lanterna.
   * De *Ovates of the Wheel*, herda o peso sombrio, silhuetas marcantes em baixa resolução e atmosfera *noir* opressiva.
2. **Atmosfera, Level Design & Monstros (*Silent Hill f* + *Green Hell*):**
   * A invasão orgânica não é "sujeira verde genérica": inspirada em ***Silent Hill f***, cria **beleza grotesca e perturbadora** — florescências de fungo brotando em concreto, casulos pulsantes de 5–10h e anatomias híbridas onde o corpo humano se rasga para dar lugar a **hexoplacas**, **olhos compostos** e membros de insetos reais (abelhas, besouros, aracnídeos).
3. **Body Horror na Excelência & Gore Explícito:**
   * O **ciclo clínico de 3 dias** é graficamente legível: pele descamando em hexoplacas, ruptura de pupilas para olhos compostos, fraturas do exoesqueleto emergindo e **postura parasitária forçada** em hospedeiros.
   * No combate em tempo real estilo ***Sulfur***, impactos em pontos fracos geram *gore* localizado (`#6B1D24` — estilhaçamento de quitina, rompimento de glândulas de *icor*, desmembramento funcional).
4. **Estética do *Ma* (Okano):**
   * Neblina como ***yohaku*** ativo (*Shôrin-zu Byôbu*) e manchas úmidas de esporos em *pixel art* segundo o princípio do ***tarashikomi***.

---

## 2. Regras Técnicas, Câmera 1ª Pessoa & Feedback de Sanidade / PTSD

* **Padrão de Assets (Mantido em `assets_manifest.json`):** `Nearest-Neighbor` obrigatório; `128×128` tileable (ambiente), `64×64` (props/ícones), `256×256` (sprites billboard e viewmodels FPS `vm_*`), `128×128` (retratos de diálogo `por_*`).
* **Exploração & Combate em 1ª Pessoa Fluida (*Sulfur*):** Câmera contínua em 1ª pessoa sem cortes de turno; armas analógicas (`.38`, espingarda, `Barra de Ferro`, `Lanterna`, `Kit de Extração`) exibidas em **viewmodel 2D** no canto inferior direito com *sway*, recarga manual tátil e recuo visceral.
* **Estabilidade Visual:** *Vertex jitter* desligado durante mira precisa e leitura do **Quadro de Dedução Manual** / **Caderno do Detetive** (`UI_UX_SPEC.md`).
* **Sinalização de Sanidade (`50% / 30%`) & PTSD (`15→0`):**
  * `Sanidade < 50%` (*Actéon*): granulação de fita magnética, manchas *tarashikomi* nas bordas do Caderno e tipografia tremida nas falas contaminadas das **12 skills**.
  * `Sanidade < 30%` (Colapso): vinheta cardíaca pulsante, tremor de mira e estática/zumbido no áudio.
  * **Contagem `15→0` (PTSD):** o som ambiente recua bruscamente (*yohaku* sonoro) enquanto a câmera estabiliza o foco e a vinheta cede.

---

## 3. Paleta Oficial dos 4 Estados de Ashpine

| Estado | Paleta Dominante (Hex) | Neblina & Leitura de Horror / *Gameplay* |
| :--- | :--- | :--- |
| **Normal — Dia** *(Pólis Estagnada)* | Ardósia `#4B5259` · Concreto `#787E82` · Madeira `#594639` · Pinheiro `#283830` · Névoa `#BCC4C7` | Nevoeiro alto (~18m), chuva fina; cidade decadente pós-drive-in e mineradora. |
| **Normal — Noite** *(Pólis Sitiada)* | Azul-noturno `#161E2B` · Asfalto `#222730` · Âmbar `#E09F3E` (Motel/Bar) · Sobretudo `#5A3E2B` · Névoa `#424E59` | Nevoeiro médio (~10m); bolsões de luz incandescente isolados; clima *noir* anos 1980. |
| **Corrompida — Dia** *(Agros em Invasão)* | Musgo ácido `#4D6632` · Ocre `#8A7E42` · Ferrugem `#6E3B2B` · Névoa `#6B8068` | Névoa baixa (~10m); ar **hiperoxigenado** visível em partículas; flora rompendo ruas da Vila e Pátio. |
| **Corrompida — Noite** *(Averno / Colmeia)* | Preto-abissal `#0B0F10` · Verde-mefítico `#2B4F38` · Bioluminescência `#9ED9B6` · Quitina `#262129` · Reflexo ocular `#E6F7B2` · ***Gore* visceral `#6B1D24`** | Névoa densa (~6m); casulos pulsantes, `Flora Noturna` acesa, olhos compostos refletindo sob a lanterna e *body horror* explícito. |
