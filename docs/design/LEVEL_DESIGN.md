# LEVEL_DESIGN.md — Estrutura da Cidade, Ciclo Tempo/Corrupção & Procedural — MUSHI

> **Documento-alvo:** `docs/design/LEVEL_DESIGN.md`
> **Versão:** 1.0 Oficial (inclui regra mecânica de passagem do tempo para o Ciclo 5, corrupção por distrito, integração do gerador procedural do Ciclo 4 e locais cotidianos do Hub)

---

## 1. Tese Espacial: *Pólis* vs. *Agros* Atravessados pelo *Ma*

Ashpine materializa a tensão clássica entre a ***pólis*** (ordem cívica dos anos 1980: rua principal, motel, mercearia, posto médico, cooperativa, delegacia) e o ***agros* / Averno** (floresta fúngica do Carbonífero engolindo o asfalto e descendo à cratera).

Em vez de separar rigidamente "zona segura" de "masmorra", o desenho espacial aplica três figuras do ***Ma*** (Okano):
* ***Engawa* (Limiar Interno/Externo):** O Bar Local, a varanda do *Pinecrest Motel* e galpões semiabertos onde o calor incandescente encontra a umidade do nevoeiro.
* ***Sandô* (Percurso Ritual de Preparação):** A Trilha da Encosta desacelera o passo (gasto dobrado de Stamina/AP em terreno tomado por raízes), preparando sensorialmente a descida ao submundo.
* ***Yohaku* (Vazio Potencial):** Trechos silenciosos na neblina densa onde a música *dark academia* cessa e o vazio pesa tanto quanto as silhuetas.

---

## 2. Regras Mecânicas do Ciclo 5: Passagem do Tempo & Corrupção por Distrito

> **Especificação direta para o Engenheiro (Ciclo 5):** Não há relógio em tempo real estressante correndo enquanto o jogador lê arquivos ou pensa no quadro de dedução. O tempo é **determinístico e tático**, guiado por ações e transições.

### 2.1 Relógio por Ações e Transições (Dia ↔ Noite) — Calibrado no Playtest Mental
*(Simulação completa do Ato 1 em `CYCLE5_PACING_AND_L10N.md` §1.)*
* Cada dia divide-se em **4 blocos de turno de mundo** agrupados em dois estados visuais/mecânicos:
  * **DIA:** `Manhã` (`MORNING`, Bloco 1) → `Tarde` (`AFTERNOON`, Bloco 2)
  * **NOITE:** `Anoitecer` (`DUSK`, Bloco 3) → `Madrugada` (`LATE_NIGHT`, Bloco 4) → retorna à `Manhã` do dia seguinte.
* **O que NÃO avança o relógio (`0 blocos`):** circular entre interiores do **mesmo distrito** (Bar, Motel, Mercearia, Posto Médico, Rua), ler pistas, interrogar NPCs e operar o Quadro de Dedução.
* **O que avança `+1 bloco`:**
  1. **Transição entre distritos distintos** (sair de um distrito para outro).
  2. **Ação maior:** resolver um combate completo (`1vN`), concluir uma **sessão de bancada de síntese** (1 ou mais itens na mesma visita) ou explorar uma ala inteira das zonas procedurais (`systems/roguelike/`).
* **Descanso Voluntário (Hub — Bar Local ou *Pinecrest Motel*):**
  * John pode descansar no **quarto dos fundos do Bar** (enquanto Martha mantiver o bar aberto) ou no **Quarto 4 do *Pinecrest Motel*** (com Helen Park — alternativa permanente mesmo se o Bar fechar).
  * **Efeito do descanso:** avança o relógio para a próxima troca de período (`Dia → DUSK` ou `Noite → MORNING`), recupera **Stamina (100%)**, **HP parcial** e estabiliza a erosão leve de Sanidade — mas **avançar dias aumenta a pressão de corrupção** nos distritos não investigados.

### 2.2 Estado `NORMAL` → `WARNING` → `CORROMPIDA` (Por Distrito)
Cada um dos 6 distritos mantém seu próprio estado independente (`NORMAL`, `WARNING` ou `CORROMPIDA`), permitindo que **distritos periféricos já estejam Corrompidos enquanto o Hub (Rua Principal) ainda resiste no estado Normal**:
* **Regra anti-frustração (`WARNING`):** Nenhum distrito periférico vira `CORROMPIDA` sem antes passar 1 ciclo noturno em **`WARNING`**, anunciado ao vivo por **Nora Bell na Rádio AM 91.4** (`DIALOGUES/radio_am_e_telefone.md`), dando 1 ciclo de janela para o jogador reagir.
* **Gatilhos de avanço de estado de um distrito:**
  1. **Marco Investigativo / Perturbação:** concluir um marco-chave daquele distrito (ex.: abrir as `Fichas` na Cooperativa coloca `Distrito 2` em `WARNING` na volta ao Hub).
  2. **Pressão de Ciclos (Ato 2+):** após `N` viradas de dia sem estabilização.
* **Importante:** O Distrito 6 (Núcleo Subterrâneo) nasce permanentemente em estado **Corrompida**; o Distrito 1 (Rua Principal) permanece `NORMAL` durante todo o Ato 1 e só entra em `WARNING` / `CORROMPIDA` no terço final do Ato 2 (fazendo o jogador sentir na pele o colapso do Bar, da Mercearia, do Motel e do Posto Médico).

---

## 3. Matriz Cruzada 2×2 (Dia/Noite × Normal/Corrompida)

| Eixo | **Dia / Normal** *(Pólis Estagnada)* | **Noite / Normal** *(Pólis Sitiada)* | **Dia / Corrompida** *(Agros em Invasão)* | **Noite / Corrompida** *(Averno / Carbonífero)* |
| :--- | :--- | :--- | :--- | :--- |
| **Neblina & Visibilidade** | Nevoeiro branco-acinzentado (~18m); placas/jornais legíveis. | Escuridão fria + postes âmbar (~10m); lanterna útil. | Neblina verde baixa (~10m); cipós invadem o asfalto. | Escuridão fechada (~6m); miasma denso; só `Flora Noturna` e olhos compostos brilham. |
| **NPCs & Serviços** | Mercearia, Motel, Posto Médico e Apicultor ativos; moradores cautelosos. | Toque de recolher do Xerife; Clara entrega pistas; Nora transmite na Rádio AM. | Comércio racionado/trancado; NPCs exibem Estágio 1→2; sinal AM oscila. | Ruas desertas; sobreviventes sem `Antídoto` somem rumo à encosta. |
| **Topologia & Procedural** | Salas-âncora fixas e portas cívicas por chaves analógicas. | Patrulha do Xerife bloqueia atalhos na Rua Principal. | Raízes fecham vias abertas e ativam **zonas procedurais do Labirinto**. | Teias de *Aracne* e alas procedurais em mutação máxima; terreno *Sandô* custa Stamina/AP extra. |
| **Sanidade & Coleta** | Sanidade estável; coleta de `Esporo Pálido` e `Água Turva`. | Queda leve em locais isolados; patrulha policial + 1º mutante na encosta. | Miasma contínuo em poços e ruas baixas exige `Filtro`. | Queda severa sem `Filtro`; **abre `Flora Noturna`** e intensifica encontros de extração. |

---

## 4. Integração do Gerador Procedural (Ciclo 4 — `systems/roguelike/`)

Para **aproveitar integralmente** o sistema determinístico de salas conectadas, encontros e loot já implementado no Ciclo 4 sem diluir a narrativa autoral, *MUSHI* usa uma **arquitetura híbrida (Âncoras Autorais + Miolo Procedural)**:

* **Salas-Âncora Fixas (`ROOMS/`):** Todos os espaços dramáticos, hubs e puzzles narrativos são **construídos à mão** — Bar Local, Pinecrest Motel, Mercearia, Posto Médico, Galpão da Cooperativa, Central Telefônica, Capela do Cemitério, Casa de Emily e Cratera.
* **Zonas Mutáveis do Labirinto de Dédalo (`systems/roguelike/`):** Os trechos intermediários tomados pelo crescimento fúngico — **Trilhas Profundas do Vale Corrompido (Distrito 3)**, **Alas de Quarentena da Hesperia (Distrito 5)** e **Túneis de Descida ao Subsolo (Distrito 5→6)** — são gerados pelo **gerador procedural metroidvania por seed** (`systems/roguelike/`):
  * **Justificativa narrativa (Teste 11):** O crescimento acelerado do micélio e das raízes à noite fecha corredores antigos e abre novas fendas (*Labirinto de Dédalo*). A seed de um distrito só gira quando ele muda de estado ou após nova onda noturna, garantindo coerência durante a expedição.
  * **Encontros & Loot Procedural (`EncounterDirector` / `LootTable`):** Gerenciam patrulhas do Povo Inseto, hospedeiros de extração e recursos cotidianos perdidos (pilhas, frascos, munição escassa `.38`) dentro dessas zonas mutáveis.

---

## 5. Grafo Macro dos 6 Distritos

```
[Estrada da Montanha] ── (Posto da Estrada / Roy Dawson — saída bloqueada)
         │
         ▼
[1. Rua Principal — HUB / Engawa]
   • Bar Local (Martha/Clara — Bancada 1 + Descanso)
   • Pinecrest Motel (Helen Park — Descanso alternativo + Livro de Hóspedes)
   • Delgado's General Store (Sam Delgado — Insumos de síntese)
   • Posto Médico da Serra (Ruth Carter — HP + Prontuários)
   • Torre Sul Rádio AM (Nora Bell — Alertas de corrupção)
    │                         │
    │ (Chave de Clara)        │ (Subdistrito de fiação caída / Evelyn)
    ▼                         ▼
[2. Cooperativa, Delegacia & Central Telefônica] ──► [3. Vale Agrícola, Poços & Apiários]
    │   (Salas fixas + puzzle dos 3 registros)             (Âncoras: Poços/Apiário Henry +
    │                                                       Miolo Procedural no Corrompido)
    │ (Gatilho das Fichas)                                         │
    ▼                                                              │ (Resina/Icor + Filtro "Ramo de Ouro")
[4. Trilha da Encosta (Sandô) & Cemitério (Walter)] ◄──────────────┘
    │
    ▼ (Gating: Filtro Respiratório "Ramo de Ouro")
[5. Casa de Emily, Estação de Bombeamento (Silvia) & Hesperia Agroquímica]
    │   (Âncoras autorais + Alas de Quarentena Procedurais + Bancada 2)
    ▼
[6. Núcleo Subterrâneo / Cratera Carbonífera (Averno — Clímax Ato 3)]
```

---

## 6. Resumo dos 6 Distritos (Spawns, Pistas e Pacing)

1. **Distrito 1 — Rua Principal, Hub & Torre AM (*Engawa*):** Respiro analógico, síntese básica, descanso (Bar/Motel), insumos (Mercearia/Posto Médico) e monitoramento AM (Nora). *Ameaças:* bloqueio policial do Xerife (Noite/Normal) → batedores do Povo Inseto cercando o Hub (Noite/Corrompida).
2. **Distrito 2 — Cooperativa, Delegacia & Central Telefônica (*Arquivo*):** Puzzle dos 3 registros (`Fichas dos Desaparecidos`) e subdistrito de fiação caída com Evelyn Weaver (*Tecelã da Rede* + `Rolos de Fita da Central` + `Filamento Micelial`).
3. **Distrito 3 — Vale Agrícola, Poços & Apiários (*Mirmidões & Aristeu*):** Investigação hídrica (`Água Turva dos Poços`), apiários de Henry Oakes e extração ativa de `Resina de Colmeia` / `Icor Quitinoso` contra o *Hospedeiro de Enxame*. Quando *Corrompida*, ativa corredores procedurais de plantações tomadas.
4. **Distrito 4 — Trilha da Encosta & Cemitério (*Sandô*):** Subida claustrofóbica com primeiro *Operário Mutante*, coleta exclusiva de `Flora Bioluminescente Noturna` à noite corrompida, e capela de Walter Finch (jazigo dos 2 auditores da capital).
5. **Distrito 5 — Casa de Emily, Estação de Bombeamento & Hesperia Agroquímica (*Labirinto de Dédalo*):** Gating por `Filtro Respiratório`. Combina salas-âncora (Casa de Emily, Estação de Silvia com `Cartão Perfurado`, **Bancada 2**) com alas de quarentena **procedurais** patrulhadas por *Vigias do Subsolo*. Câmaras seladas guardam gravações de Emily com armadilha de queda de sanidade.
6. **Distrito 6 — Núcleo Subterrâneo / Cratera (*Averno*):** Corredor de descida em *yohaku* máximo até a cratera geológica. Coleta do `Esporo Primordial`, revisão final do quadro de dedução, confronto com Emily e aplicação do `Soro Reverso`.

---

## 7. Checklist Obrigatório para `docs/design/ROOMS/`

Toda planta criada em `docs/design/ROOMS/` deve responder:
1. **Função *Ma*:** Onde está o limiar (*engawa*), desaceleração (*sandô*) ou pausa silenciosa (*yohaku*)?
2. **Variação nos 4 estados (Ciclo 5):** O que muda em luz, neblina, objetos, NPCs e coleta entre Dia/Noite e Normal/Corrompida?
3. **Narrativa ambiental:** Quais **2+ vestígios analógicos ou fúngicos** contam história sem texto?
4. **Costura de pilares:** Quais dois ou mais sistemas interagem naquela sala (investigação, extração, combate 1ª pessoa, sanidade ou descanso)?
5. **Compatibilidade FPS + Billboard:** Pontos de interesse legíveis em 1ª pessoa, linhas de visão claras para mira FPS e posição dos sprites billboard sem conflito de colisão.
