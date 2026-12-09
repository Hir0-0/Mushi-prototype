# ROOM: Rua Principal & Hub Urbano — Ashpine (*Engawa* da Cidade)

> **Arquivo:** `docs/design/ROOMS/rua_principal_hub.md`
> **ID Canônico da Sala:** `ashpine_main_street`
> **Distrito:** 1 — Rua Principal, Hub & Torre AM
> **Tipo:** Sala-Âncora Fixa (exterior urbano em 1ª pessoa)
> **Dimensões Orientativas:** `44m (Leste–Oeste) × 18m (Norte–Sul)` — calçadas laterais de 3m + pista de asfalto molhado de 12m (escala calibrada para `distance fog` de 18m / 10m / 6m e `InteractionCaster` 4.5m).

---

## 1. Propósito Dramático & Regra do *Ma*

* **Função no Ato 1:** Primeiro impacto tátil de Ashpine. Apresenta a *pólis* analógica dos anos 1980 ainda de pé — mas sufocada pelo nevoeiro, pelo silêncio do toque de recolher e pela decadência agrícola.
* **Regra do *Ma* (*Engawa* Urbano):** A rua opera como limiar entre os interiores aquecidos por lâmpadas incandescentes (Bar, Motel, Mercearia, Posto Médico) e a periferia hostil (Cooperativa e Trilha da Encosta). O **nevoeiro** age como *yohaku* ativo: no extremo Leste, a Torre Sul da Rádio AM e a encosta somem em gradações tonais (*Shôrin-zu Byôbu*), impedindo que o jogador enxergue a cidade inteira de uma vez.

---

## 2. Planta Estrutural (Vista Superior — 1ª Pessoa)

```text
                       NORTE (Saída p/ Distrito 2: Cooperativa & Delegacia)
                                         [ PORTÃO / RUA NORTE ]
                                                  ▲
   +------------------+  +-------------------+    |    +-------------------+  +------------------+
   |  PINECREST MOTEL |  |  THE RUSTY LANTERN|    |    |  DELGADO'S STORE  |  |  POSTO MÉDICO    |
   |  (Helen Park)    |  |  (Bar Local)      |    |    |  (Sam Delgado)    |  |  (Ruth Carter)   |
   |  [Porta Quarto 4]|  |  [Porta c/ Sino]  |    |    |  [Vitrine/Porta]  |  |  [Porta Clínica] |
   +--------[D1]------+  +--------[D2]-------+    |    +--------[D3]-------+  +-------[D4]-------+
   ====== CALÇADA NORTE (Poste Âmbar #1) =========+========= (Mural) ======= (Poste Âmbar #2) ====
                                                  |
[OESTE: Estrada / Posto Roy]                      | [I1: Trator Abandonado]          [LESTE: Trilha
  (Sedã de John quebrado)  ◄──── ASFALTO MOLHADO ─┼── (Poças + Manchas Tarashikomi) ──► da Encosta /
  [NPC: Roy Dawson]           [Spawn Inicial P0]  |                                     Torre AM]
                                                  |
   ====== CALÇADA SUL (Telefone Público) =========+========= (Poste Âmbar #3 / Esporos) ==========
                                       [Barricada Xerife: Noite/Normal]
                                       [Patrulha Enxame: Noite/Corrompida]
```

### Legenda de Pontos-Chave
* **`P0` (Spawn Inicial):** Próximo ao sedã quebrado no lado Oeste, olhando para Leste — primeira linha de visão enquadra o letreiro âmbar do *Pinecrest Motel*, a janela iluminada do Bar e o nevoeiro engolindo a rua.
* **`[D1]` Pinecrest Motel:** Acesso ao balcão de Helen Park, `Livro de Hóspedes` e **Descanso Voluntário (Quarto 4)**.
* **`[D2]` The Rusty Lantern:** Transição imediata (`0 blocos`) para `rusty_lantern_bar`.
* **`[D3]` Delgado's General Store:** Insumos cotidianos de síntese (Sam Delgado).
* **`[D4]` Posto Médico da Serra:** Cura básica + `Prontuários` (Ruth Carter).
* **`[I1]` Trator Abandonado:** Ponto focal no meio da pista — obstáculo/cobertura natural em combate 1ª pessoa e peça central de narrativa ambiental.

---

## 3. Matriz dos 4 Estados do Mundo (Ciclo 5)

| Dimensão | **Dia / Normal** *(Pólis Estagnada)* | **Noite / Normal** *(Pólis Sitiada)* | **Dia / Corrompida** *(Agros em Invasão)* | **Noite / Corrompida** *(Averno)* |
| :--- | :--- | :--- | :--- | :--- |
| **Luz & Neblina (`ART_DIRECTION.md`)** | Fog `#BCC4C7` (~18m); luz fria difusa; leitura limpa de placas e mural. | Fog `#424E59` (~10m); cones âmbar `#E09F3E` nos 3 postes, Motel e Bar. | Fog baixo `#6B8068` (~10m); cipós cruzam calçadas e sobem nos postes. | Fog tóxico `#2B4F38` (~6m); postes piscam/falham; apenas bioluminescência e lanterna. |
| **NPCs & Serviços** | Roy no Posto, Sam na Mercearia, Ruth na Clínica, Helen no Motel, Bar aberto (Henry lá dentro). | Comércio fechado; Bar aberto (Martha/Clara); Motel aberto (Helen); **Xerife Graves** na barricada Leste. | Mercearia racionada (Sam Estágio 1→2); Motel com tábuas (chave no gancho); Ruth sobrecarregada. | Ruas desertas; Posto do Roy abandonado com motor do guincho ligado; Sam em Estágio 2 atrás da vitrine. |
| **Coleta & Pistas** | Mural Comunitário legível; `Esporo Pálido Comum` no Poste #3. | Rádio da viatura/bar ecoando Nora Bell; rastro de pneu verde saindo do Posto. | Nódulos maduros de `Esporo Pálido` no motor do Trator `[I1]`; miasma leve no asfalto (`-3 Sanidade` sem filtro). | 2× nódulos ativos no Trator e na barricada quebrada; risco de falsos brilhos em `Sanidade < 50%`. |
| **Ameaças & Gating** | Zero combate. Saída Leste aberta até o bloqueio natural da Trilha. | **Bloqueio policial do Xerife** antes da Cooperativa/Trilha (exige contornar ou resolver Ato 1). | Sem combate fixo, mas travessia da rua exige atenção ao miasma. | **2× Operários Mutantes (*Mirmidões*)** rondando entre o Trator `[I1]` e a saída Leste. |

---

## 4. Narrativa Ambiental (Sem Diálogo Expositivo)

1. **Trator Agrícola Enferrujado (`[I1]`):** Parado atravessado no meio da pista com a chave ainda na ignição; samambaias e micélio pálido rompem a grade do radiador, contando o colapso repentino da cooperativa sem uma linha de texto.
2. **Poste Âmbar #3 & Drenagem:** Manchas *tarashikomi* esverdeadas escorrendo da sarjeta em direção ao bueiro central, com um cartaz encharcado da **Hesperia Agroquímica** ("Revitalização do Solo — Safra 88") rasgado ao meio.
3. **Vitrines da Mercearia e do Posto Médico:** No estado *Normal*, avisos escritos à mão (*"Sem entregas da serra desde terça"*); no estado *Corrompida*, marcas de mãos úmidas pelo lado de dentro do vidro.

---

## 5. Pontos Interativos & Costura Sistêmica

| ID do Objeto | Tipo | Descrição / Pista / Item | Skills Canônicas (`MentalSkills`) | Pilares Costurados |
| :--- | :--- | :--- | :--- | :--- |
| `obj_main_tractor` | Investigável + Coleta | Motor tomado por fungo; entrega pista `clue_coop_collapse` e 1× `Esporo Pálido` (Corrompida). | `plague_taxonomy` (lê idade da colônia) / `ash_memory` (chave na ignição = fuga súbita). | Investigação + Coleta |
| `obj_main_notice_board` | Investigável | Mural comunitário com recorte de jornal sobre queda agrícola e aviso de toque de recolher do Xerife. | `badge_voice` (nota assinatura coercitiva) / `mycelium_trail` (cruza datas de desaparecidos). | Investigação + Dedução |
| `obj_main_sedan` | Container / Gatilho | Sedã de John no Posto do Roy; porta-luvas libera `Revólver .38` após retorno da Cooperativa (Ato 1 final). | `chemical_thirst` (lembra da garrafa reserva sob o banco — tentação *Letes*). | Equipamento + Sanidade |
| `obj_main_pole_spores` | Foco de Coleta | Nódulo dormente no Poste #3 (`Esporo Pálido Comum`). | `subsoil_breath` (avalia perda de Sanidade sem filtro) / `lantern_reflex` (alerta falsos brilhos em `< 50%`). | Coleta + Sanidade |
| `obj_main_roadblock` | Barreira / Encontro | Barricada policial (Noite/Normal) que vira ponto de emboscada de 2 Operários (Noite/Corrompida). | `shadow_step` (vê viela lateral atrás da Mercearia para contornar o Xerife). | Level Design + Combate |

---

## 6. Compatibilidade FPS 1ª Pessoa & Sprites Billboard

* **Linhas de Visão:** Largura da pista (12m) garante visibilidade confortável de até 18m em Dia/Normal e cria tensão claustrofóbica em 6m na Noite/Corrompida, sem corredores apertados que bloqueiem o raycast de `FpsAimCaster`.
* **Posicionamento de Billboards:** NPCs externos (Roy junto à bomba do posto, Xerife atrás da barricada Leste, Operários patrulhando ao redor do Trator `[I1]`) ficam a pelo menos **2.5m de paredes/veículos**, evitando recorte (*clipping*) do plano 2D billboard na geometria 3D.
* **Combate sem Grid (Noite/Corrompida):** O Trator `[I1]` e os postes oferecem cobertura real para recuo com **Stamina** em 1ª pessoa; manter pelo menos 8m livres entre o Trator e o Bar para permitir reposicionamento e extração ativa em curto alcance (`≤ 2.5m`).
