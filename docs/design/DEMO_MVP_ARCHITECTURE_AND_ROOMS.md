# DEMO_MVP_ARCHITECTURE_AND_ROOMS.md — Blueprint da Vertical Slice do Ato 1 (Canon v4) — MUSHI

> **Documento-alvo:** `docs/design/DEMO_MVP_ARCHITECTURE_AND_ROOMS.md`
> **Versão:** 2.0 Oficial (absorve `DEMO_ATO1_VERTICAL_SLICE.md` sem duplicação; alinhada a `CANON_MASTER.md`, combate tempo real *Sulfur*, puzzle `74-09-13`, 5 áreas jogáveis e estética *Silent Hill f* × *Ovates of the Wheel* × *Shroom and Gloom*).

---

## 1. Objetivo & Escopo Fechado da Vertical Slice (25–40 min)

Provar o loop completo de *MUSHI* cobrindo o **Ato 1 inteiro** até o **combate obrigatório em tempo real estilo *Sulfur*** contra o primeiro infectado em **Estágio 3** (ruptura física pré-casulo) na **Entrada das Minas Abandonadas**:

1. Atmosfera *retro low-poly + pixel art* (`Nearest-Neighbor`, Bayer 4×4, billboards 2D `256×256`) unindo **Ovates of the Wheel** / **Shroom and Gloom** ao *body horror* de **Silent Hill f** e à mata úmida de **Green Hell**.
2. Investigação *soft-tech* anos 1980 com **12 skills estilo *Disco Elysium*** (passivas + testes ativos) e **Quadro de Dedução Manual**.
3. Confiança comunitária *immersive sim* via **2 minigames táteis de coleta/*crafting*** + **fluxo de tempo híbrido** (tempo real na exploração, pausado em diálogos/leitura, saltos em blocos por viagem/estabelecimento/minigame).
4. Gestão de **PTSD (`15→0` vs. álcool / *Letes*)** e **Sanidade (`50% / 30%`)**.
5. **1 combate obrigatório em tempo real estilo *Sulfur*** (sem turnos e sem AP) com recarga manual, esquiva com Stamina, pontos fracos (hexoplacas/olhos compostos/glândula) e *gore* localizado (`#6B1D24`).

---

## 2. Mapa de Reaproveitamento Seletivo da Frente A (`#9`) vs. Novos Espaços

> **Diretriz do Diretor:** Aproveitar apenas o necessário já construído em `levels/demo_rooms/` (`bf41649`), priorizando fidelidade total à nova direção artística (*Silent Hill f* × *Ovates of the Wheel*) e ao novo roteiro (`DIALOGUES/demo_ato1_completo.md`).

| Área da Vertical Slice (5 Áreas) | Base na `main` (`bf41649`) | Ação Necessária no Patch |
| :--- | :--- | :--- |
| **1. Carro do Detetive & Rua de Entrada** | `main_street_builder.gd` (já tem sedã, postes âmbar, fachadas *Roslyn WA* e portas `InteractiveDoor3D`) | Ativar gatilho da **Cena 1** no sedã (`Carta Amassada`, `.38` com 2 balas, botas na lama → tutorial **PTSD `15→0` vs. Uísque**); bloquear saídas fora da Demo com barricadas policiais e neblina densa. |
| **2. Motel da Beira de Estrada (*Hub Principal*)** | Porta `[D1]` já existe na Rua Principal | **Construir interior novo (`motel_hub_builder.gd`):** recepção (balcão de fórmica, neon "E" piscando, Martha no fim de tarde) + **Quarto 4** (**Quadro de Dedução**, **Bancada 1**, cafeteira 2,5 colheres, cama de descanso) + alcova do **Minigame 1** (vedação do filtro de carvão). |
| **3. Bar Local (*The Rusty Lantern*)** | `bar_local_builder.gd` (*The Brick Saloon* — já construído com balcão, rádio AM, telefone e sprites de Martha/Clara/Graves) | Atualizar falas para `demo_ato1_completo.md` (Cena 3), adicionar **Minigame 2** (triagem de galões limpos nos fundos com Clara) e gatilho da entrada do Xerife Graves. |
| **4. Delegacia de Ashpine** | Acesso Norte já existe na Rua Principal | **Construir interior compacto novo (`precinct_builder.gd`):** recepção + **3 rotas *immersive sim*** (janela lateral furtiva `shadow_step`, persuasão `badge_voice` ou força bruta `Barra de Ferro`) + Sala de Evidências (`Autorizações`, `Ofício Disciplinar` + PTSD, **+4 cartuchos `.38`**). |
| **5A. Galpão da Cooperativa Agrícola** | `coop_shed_builder.gd` (já construído — *Northern State Hospital* + puzzle) | Atualizar puzzle do arquivo metálico de `84-07-TK` para **`74-09-13`** (3 discos numéricos: Ano `74`, Lote `09`, Total `13`), mantendo `Fichas dos Desaparecidos`, `Barra de Ferro` e `Kit de Extração`. |
| **5B. Entrada das Minas Abandonadas** | `hillside_trail_builder.gd` (*Hoh Rain Forest* — rampa + clareira + *nurse logs*) | **Evoluir/substituir o trecho final** para a **Boca das Minas Abandonadas**: trilhos e vagonetas enferrujadas (cobertura para *strafe* e recarga manual *Sulfur*), ar hiperoxigenado/névoa verde, **Infectado Estágio 3** em combate em tempo real + túnel escuro com **casulo translúcido pulsando** (*cliffhanger* da Demo). |

*Os outros 15 locais de Ashpine (Ato 2 e Ato 3) permanecem bloqueados por barricadas policiais ou neblina mefítica intransponível nesta Demo.*

---

## 3. Fluxo Jogável da Vertical Slice

```
[1. Carro do Detetive] (Fim de Tarde / Dia — Carta + .38 [2 balas] + Tutorial PTSD 15→0 vs. Uísque)
        │
        ▼
[2. Motel da Beira de Estrada (HUB)] (Check-in c/ Martha + Minigame 1 Filtro → vira Noite + Quadro + Bancada 1)
        │
        ▼
[3. Bar Local] (Interrogatório + Minigame 2 Galões c/ Clara → Chave Cooperativa + Xerife + Telefone/Rádio)
        │
        ├──────────────────────────────┐
        ▼ (3 Rotas Immersive Sim)      ▼ (Chave da Cooperativa)
[4. Delegacia]                 [5A. Galpão da Cooperativa]
  (Autorizações + Ofício        (Puzzle 74-09-13 → Fichas +
   + 4 cartuchos .38)            Barra de Ferro + Kit Extração)
        │                              │
        └──────────────┬───────────────┘
                       ▼ (Dedução Manual: Carta + Autorizações + Fichas)
        [5B. Entrada das Minas Abandonadas] (Hiperoxigenação + Vagonetas)
                       │
                       ▼
        [COMBATE OBRIGATÓRIO EM TEMPO REAL — ESTILO SULFUR]
          vs. Infectado Estágio 3 (Hexoplacas + Olhos Compostos + Gore #6B1D24)
                       │
                       ▼
        [EXTRAÇÃO OPCIONAL (Mão Cirúrgica) + CASULO PULSANDO → FIM DA DEMO (ATO 1)]
```

---

## 4. Contrato Técnico de Portas (`InteractiveDoor3D`) & Game Feel

* **Portas Físicas Interativas:** Mantém o sistema já implementado em `systems/world/interactive_door_3d.gd` (batente 3D, maçaneta, estados `OPEN_INTRA`, `OPEN_INTER`, `LOCKED_KEY`, `LOCKED_MIASMA`, `LOCKED_CLOSED`, som + corte seco *yohaku* `0.35s`–`0.45s`). **Proibido trocar de sala via `Tab` na Demo** (`Tab` abre o Caderno do Detetive).
* **Game Feel Obrigatório (*Sulfur* + *Silent Hill f*):**
  1. **Lanterna na Mão (`[F]`):** `SpotLight3D` acoplada à câmera com *sway* suave e clique mecânico (apagar reduz visibilidade do inimigo em furtividade).
  2. **Movimentação & Esquiva:** *Headbob* sutil sincronizado a passos por superfície (`asphalt`, `wood`, `concrete`, `mud`/`gravel`) + **esquiva lateral (*strafe/dash*)** consumindo Stamina no combate em tempo real.
  3. **Recarga Manual & Impacto Visceral:** Pressionar `[R]` recarrega o tambor do `.38` em tempo real sob cobertura; acertos em **olhos compostos** ou **hexoplacas corroídas** geram recuo de câmera, estalo de quitina e partículas de *gore* `#6B1D24`.
  4. **Pós-processamento Retrô:** *Dithering* Bayer 4×4 leve, granulação analógica, vinheta reativa à Sanidade (`< 50%` / `< 30%`) e recuo sonoro *yohaku* durante a **contagem `15→0`**.

---

## 5. Critérios de Aceite da Demo (Definition of Done)

1. O jogador percorre as **5 áreas** da Vertical Slice via portas/passagens físicas com **Tempo Híbrido** funcional (pausando em diálogos/leitura e virando de fim de tarde para noite).
2. O **Quadro de Dedução Manual** conecta `Carta Amassada` + `Autorizações (Delegacia)` + `Fichas (Cooperativa — puzzle 74-09-13)` sem *auto-solve*, liberando a Entrada das Minas.
3. Os **2 minigames comunitários** (Filtro do Motel e Triagem de Galões no Bar) funcionam ponta a ponta e alteram confiança, descanso e diálogos de Martha/Clara.
4. A escolha de **PTSD (`15→0` vs. Uísque *Letes*)** altera efetivamente a Sanidade e a retenção de pistas no Quadro de Dedução.
5. O **combate obrigatório em tempo real estilo *Sulfur*** contra o Infectado Estágio 3 roda fluido (sem turnos e sem AP), com leitura clara de hexoplacas/olhos compostos, recarga manual, arremesso de `Soro Corrosivo`, extração opcional com `Kit` e encerramento no *cliffhanger* do casulo pulsando.
