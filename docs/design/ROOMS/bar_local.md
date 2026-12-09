# ROOM: Bar Local — *The Rusty Lantern* (*Engawa* Doméstico & Bancada 1)

> **Arquivo:** `docs/design/ROOMS/bar_local.md`
> **ID Canônico da Sala:** `rusty_lantern_bar`
> **Distrito:** 1 — Rua Principal (Interior do Hub — transição `0 blocos`)
> **Tipo:** Sala-Âncora Fixa (Interior em 1ª pessoa — sem combate)
> **Dimensões Orientativas:** `12m (Largura) × 10m (Profundidade) × 3.2m (Pé-direito)` — espaço íntimo onde todos os pontos interativos ficam a 1–2 passos dentro do alcance de `4.5m` do `InteractionCaster`.

---

## 1. Propósito Dramático & Regra do *Ma*

* **Função no Ato 1:** Primeiro interrogatório central (`DIALOGUES/bar_local.md`), ponto de aquisição do `Molho de Chaves (COOPERATIVA)`, **Bancada de Síntese 1** e **Ponto de Descanso** principal (junto com o *Pinecrest Motel*).
* **Regra do *Ma* (*Engawa* + *Yohaku* Sonoro):** É o limiar quente (luz âmbar `#E09F3E`, tabaco, madeira) cercado pela neblina fria lá fora. A janela frontal deixa ver a silhueta da rua — lembrando constantemente que a proteção do bar é frágil. Na entrada do **Xerife Graves**, o silêncio súbito (*yohaku* sonoro) transforma o bar inteiro em sala de interrogatório.

---

## 2. Planta Estrutural (Vista Superior — 1ª Pessoa)

```text
                       NORTE (Parede dos Fundos)
   +---------------------------------------------------------------+
   | [D_BACK: Porta Fundos]                  [I4: Prateleira]      |
   |  ├─► Bancada Síntese 1                  (Clara organiza       |
   |  └─► Quarto de Descanso                  garrafas aqui)       |
   |                                        [NPC: Clara Kowalski]  |
   |                                                               |
   |  +---------------------------------------------+              |
   |  |  BALCÃO DE MADEIRA (Longo)                  |  [I2: Rádio  |
   |  |  [I1: Garrafa Uísque]   [NPC: Martha]       |   AM 91.4]   |
   |  |                         (atrás do balcão)   |  [I3: Tel.   |
   |  +---------------------------------------------+   de Disco]  |
   |       (Banquetas)     (Ponto queda Chave: K1)                 |
   |                                                               |
   |  [Mesa Canto Oeste]                         [Mesa Janela]     |
   |  [NPC: Henry Oakes — Dia/Normal]            (Vista da Rua)    |
   |                                                               |
   +-----------------------[ D_STREET ]----------------------------+
                       SUL (Porta c/ Sino p/ Rua Principal)
                       [Spawn P0: 1.5m à frente da porta]
```

### Legenda de Pontos-Chave
* **`P0` (Spawn):** Entrada pela porta Sul. O enquadramento imediato em 1ª pessoa mostra o balcão iluminado por 2 lâmpadas pendentes âmbar, Martha atrás do balcão, Clara ao fundo e o dial aceso do Rádio AM à direita.
* **`[K1]` Ponto da Chave:** Onde Clara deixa cair discretamente o `Molho de Chaves (COOPERATIVA)` ao passar rumo aos fundos.
* **`[D_BACK]` Porta dos Fundos:** Libera dois sub-espaços integrados (sem tela de loading pesada ou sala contígua de 4m×4m): **Bancada Improvisada de Síntese 1** (receitas 1, 2, 3 e 5) e **Quarto de Descanso** (cama simples que avança `Dia ↔ Noite`). *Trancada se Martha fechar o bar na Ramificação B.*

---

## 3. Matriz dos 4 Estados do Mundo (Ciclo 5)

| Dimensão | **Dia / Normal** | **Noite / Normal** | **Dia / Corrompida** | **Noite / Corrompida** |
| :--- | :--- | :--- | :--- | :--- |
| **Luz & Ambiente** | Luz cinza filtrada pelas persianas + 1 lâmpada acesa; poeira suspensa. | Janela escura com neblina azulada; luz âmbar forte `#E09F3E` sobre o balcão; chuva batendo no vidro. | Umidade esverdeada escorre pelo rodapé da janela; fumaça densa de cigarro para abafar o cheiro. | Lâmpada oscila; neblina verde visível colada na vidraça; porta trancada por dentro se Martha estiver em pânico. |
| **NPCs Presentes** | **Martha** (balcão), **Henry Oakes** (Mesa Canto Oeste com 2 potes de mel). | **Martha** (balcão), **Clara** (prateleira/fundos); **Xerife Graves** entra no gatilho da Interação 1 e 3. | **Martha** exausta; **Clara** com sintomas visíveis Estágio 1→2 nos fundos (se ainda não recebeu Antídoto). | **Martha** sozinha (se Clara sumiu) ou protegendo Clara estabilizada; **Evento de Colapso** se John entrar com `Sanidade < 30%`. |
| **Áudio & Dispositivos** | Rádio AM em chiado baixo; Telefone de Disco funcional (Cap. Miller). | **Boletim ao vivo de Nora Bell** na Rádio AM; sino da porta anuncia Graves. | Telefone de Disco começa a falhar (linhas externas cortadas após Ato 2 inicial); Rádio AM com alerta urgente. | Telefone mudo (só estática); Rádio AM capta zumbido grave do enxame. |
| **Serviços Disponíveis** | Descanso (`Dia → Noite`), Bancada 1, Uísque (*Letes*), Café (com hostilidade neutra). | Descanso (`Noite → Dia`), Bancada 1, Uísque (*Letes*). | Bancada 1 ativa (se Bar não foi fechado); estoque de café esgotado. | Apenas refúgio mínimo e Bancada 1 (se Bar aberto); caso fechado, jogador depende do *Pinecrest Motel*. |

---

## 4. Narrativa Ambiental (Sem Diálogo Expositivo)

1. **Potes de Mel Escuro & Luvas de Couro (Mesa Oeste — Dia/Normal):** Antes mesmo de John falar com Henry Oakes, os potes de mel turvo ao lado de um cinzeiro cheio contam que o bar sobrevive de trocas informais fora do controle da Hesperia.
2. **Cinzeiros Transbordando & Toalha Úmida na Fresta da Porta:** No estado *Corrompida*, Martha enfia panos encharcados de álcool na base da porta Sul para vedar o miasma — prova silenciosa de terror físico sem precisar explicar.
3. **Calendário de Parede de Outubro de 1988:** Dias riscados com caneta vermelha parando exatamente na quinta-feira anterior (dia em que o irmão de Martha subiu para os poços).

---

## 5. Pontos Interativos & Costura Sistêmica

| ID do Objeto | Tipo | Função / Interação | Skills Canônicas (`MentalSkills`) | Pilares Costurados |
| :--- | :--- | :--- | :--- | :--- |
| `obj_bar_whiskey` | Interativo (*Anti-Phármakon*) | Beber uísque no balcão (`+15 Estabilidade`, apaga 1–2 conexões recentes no quadro). | `chemical_thirst` (sussurra para beber em `< 50%` Sanidade). | Sanidade + Dedução (*Letes*) |
| `obj_bar_am_radio` | Dispositivo Analógico | Sintoniza boletins de **Nora Bell** (`DIALOGUES/radio_am_e_telefone.md`). | `hive_hum` (identifica padrão real do zumbido vs. delírio em `< 50%`). | Ciclo 5 (Alerta de Distrito) + Narrativa |
| `obj_bar_rotary_phone` | Dispositivo Analógico | Liga para **Capitão Frank Miller** na capital (`Omissão da Capital`). | `badge_voice` (lê a hesitação institucional na voz de Miller). | Narrativa + Finais (Quarentena) |
| `obj_bar_coop_keys` | Item-Chave (Gatilho) | `Molho de Chaves (COOPERATIVA)` deixado por Clara em `[K1]`. | `lantern_reflex` (nota o brilho metálico sob o banquinho) / `mycelium_trail` (alerta paranoico em `< 30%`). | Investigação + Gating Ato 1 |
| `obj_bar_workbench_1` | Estação de Síntese | **Bancada 1** (receitas *Phármakon* 1, 2, 3 e 5 — `+1 bloco` por sessão). | `plague_taxonomy` / `chemical_thirst` (comentam pureza e rebote). | Síntese + Relógio do Ciclo 5 |
| `obj_bar_rest_bed` | Descanso Voluntário | Avança `Dia ↔ Noite`, recupera Stamina 100%, HP parcial e estabiliza Sanidade base. | `ash_memory` (flashes curtos do caso da capital ao acordar se Sanidade baixa). | Relógio do Ciclo 5 + Recursos |

---

## 6. Compatibilidade FPS 1ª Pessoa & Sprites Billboard

* **Altura do Balcão (`1.05m`):** Permite que os sprites billboard de Martha e Clara (altura visual ~`1.70m`) fiquem totalmente legíveis da cintura para cima em 1ª pessoa (`altura de câmera 1.65m`), sem que o balcão corte o rosto nem as mãos.
* **Organização de Raycast:** Rádio AM (`[I2]`) e Telefone de Disco (`[I3]`) ficam separados por **1.2m** na extremidade direita do balcão para nunca disputarem o foco do `InteractionCaster` com o sprite billboard de Martha no centro.
* **Espaço de Entrada do Xerife:** Corredor frontal de `3.0m` entre as banquetas e a porta Sul garante que o sprite billboard do Xerife Graves entre sem sobrepor o jogador no spawn `P0`.
