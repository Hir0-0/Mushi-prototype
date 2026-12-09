# ROOM: Trilha da Encosta (*Sandô* Fúngico & Primeiro Combate)

> **Arquivo:** `docs/design/ROOMS/trilha_encosta.md`
> **ID Canônico da Sala:** `hillside_trail`
> **Distrito:** 4 — Trilha da Encosta & Cemitério da Serra (`+1 bloco` na transição)
> **Tipo:** Sala-Âncora Fixa (Exterior em subida sinuosa — 1ª pessoa + combate sem grid)
> **Dimensões Orientativas:** `56m (Comprimento sinuoso Sul→Norte) × 8m–14m (Largura variável)` — três trechos conectados: Base da Encosta (10m), Clareira dos Postes Quebrados (arena natural de `14m × 16m`) e Gargalo de Miasma no Topo (6m).

---

## 1. Propósito Dramático & Regra do *Ma*

* **Função no Ato 1:** Marca o rito de passagem entre a cidade humana (*pólis*) e o domínio biológico de Emily (*agros* Carbonífero). Serve como **primeiro combate tático completo** do jogo (ensinando na prática **Lanterna → Barra de Ferro / Mira FPS → Extração Ativa**), abriga o foco exclusivo de **`Flora Bioluminescente Noturna`** e apresenta o **gating do `Filtro Respiratório ("Ramo de Ouro")`** antes do Distrito 5.
* **Regra do *Ma* (*Sandô*):** A trilha é desenhada como um caminho ritual lento e sinuoso. Raízes grossas e solo encharcado aumentam o gasto de Stamina ao correr/esquivar, obrigando John a desacelerar enquanto o nevoeiro cinza de *Silent Hill* cede lugar ao dossel úmido *Green Hell* e ao verde-mefítico rente ao chão.

---

## 2. Planta Estrutural (Vista Superior — 1ª Pessoa)

```text
                       NORTE (Topo — Saída p/ Distrito 5: Casa de Emily & Hesperia)
                                      [ BARREIRA DE MIASMA ESPESSO ]
                                   (Gating: exige Filtro "Ramo de Ouro")
                                                   ▲
                              +--------------------+--------------------+
                              |       GARGALO DE MIASMA (6m larg.)      |
                              |  [I3: Placa "Propriedade Hesperia"]     |
                              +--------------------▲--------------------+
                                                   |
   [OESTE: Desvio p/          +--------------------+--------------------+
    Capela do Cemitério ◄─────┤   CLAREIRA DOS POSTES QUEBRADOS         |
    — Walter Finch]           |          (14m × 16m — Arena 1vN)        |
                              |                                         |
                              |   [C1: Tronco Caído]    [F1: Flora      |
                              |     (Cobertura FPS)      Noturna*]      |
                              |                          (*só Noite/    |
                              |   [E1: Operário Mutante]  Corrompida)   |
                              |    (1º Combate — 12m à frente)          |
                              |                                         |
                              |   [C2: Poste Tombado]   [I2: Mochila    |
                              |                         de Morador]     |
                              +--------------------▲--------------------+
                                                   |  (Raízes: terreno Sandô)
                              +--------------------+--------------------+
                              |        BASE DA ENCOSTA (10m larg.)      |
                              |   [I1: Cerca Arrombada + Rastro Quím.]  |
                              |   [F0: Esporo Pálido Comum]             |
                              +--------------------▲--------------------+
                                                   |
                       SUL (Retorno p/ Distrito 1: Rua Principal / Hub)
                       [Spawn P0: 2m após a placa de fim de asfalto]
```

---

## 3. Fluxo do Primeiro Combate Tático (Onboarding Sem Tutorial Invasivo)

Na primeira travessia noturna (pós-Cooperativa, com `Barra de Ferro`, `Lanterna` e `Kit de Extração` — e opcionalmente `.38`), o jogador encontra **`[E1]` Operário Mutante (*Mirmidões*, Estágio 3–4)** parado perto do Poste Tombado `[C2]`, repetindo mecanicamente o gesto de enrolar um cabo elétrico rompido:

1. **Leitura na Neblina (12m de distância):** A 12m, só a silhueta billboard e o brilho amarelado (`#E6F7B2`) dos **olhos compostos** aparecem sob o feixe da lanterna (`1 AP — Foto-exposição`), revelando a **glândula dorsal** sem texto pop-up chato.
2. **Decisão Tática (Matar vs. Extrair):**
   * *Via Contundente/Extração:* Aproximar usando o Tronco `[C1]` como cobertura (gastando Stamina), aplicar `Barra de Ferro` (`2 AP + Stamina`) para **quebrar postura / atordoar**, e usar o `Kit de Extração` (`2 AP + Stamina`) em curto alcance para coletar `Icor Quitinoso` antes de finalizar ou recuar.
   * *Via Balística (`.38` — Mira FPS):* Disparar nos Olhos Compostos para cegar/atordoar (lembrando que o tiro à noite eleva o alerta acústico na trilha).
3. **Respiro Pós-Combate:** Após vencer ou evadir, o jogador pode checar a Mochila `[I2]`, seguir para o desvio Oeste (Cemitério de Walter Finch) ou tentar avançar ao Norte — onde encontra a **Barreira de Miasma** (que o empurra de volta com aviso diegético de sufocamento se estiver sem `Filtro Respiratório`, fechando com elegância o gancho para o Ato 2!).

---

## 4. Matriz dos 4 Estados do Mundo (Ciclo 5)

| Dimensão | **Dia / Normal** | **Noite / Normal** | **Dia / Corrompida** | **Noite / Corrompida** |
| :--- | :--- | :--- | :--- | :--- |
| **Luz & Neblina** | Fog `#BCC4C7` (~18m) fechando para ~12m sob as copas; asfalto termina em lama. | Fog `#424E59` (~10m); breu sob as árvores; lanterna obrigatória; olhos de `[E1]` refletem. | Fog baixo `#6B8068` (~9m); samambaias Carboníferas estreitam a trilha; vapor no topo. | Fog denso `#2B4F38` (~6m); escuridão total pontuada pela bioluminescência `#9ED9B6` de `[F1]`. |
| **Coleta & Espécimes** | `Esporo Pálido` em `[F0]`. `Flora Noturna` `[F1]` está **fechada/camuflada** (não coletável). | `Esporo Pálido` em `[F0]`. `Flora Noturna` ainda fechada no estado Normal. | 2× `Esporo Pálido`; esporos em suspensão drenam `-4 Sanidade` se sem filtro. | **`Flora Bioluminescente Noturna` `[F1]` ABERTA** (única fonte do Ato 1–2! Retrai se lanterna forte focar direto). |
| **Ameaças** | Silêncio tenso (sem combate na Base; 1 Operário distante só se avançar pós-Cooperativa). | **1× Operário Mutante `[E1]`** (1º combate do Ato 1). | **2× Operários Mutantes** em patrulha lenta; terreno *Sandô* aumenta custo de Stamina em `+25%`. | **2× Operários Mutantes + fios miceliais** perto dos postes; tiros `.38` atraem 1 reforço extra. |
| **Gating Topo Norte** | Miasma já presente no Gargalo Norte (`-15 Sanidade` + recuo forçado sem `Filtro`). | Igual — exige `Filtro Respiratório ("Ramo de Ouro")` para cruzar ao Distrito 5. | Barreira mais espessa; degrada 1 carga extra do `Filtro` se demorar no gargalo. | Visibilidade mínima no gargalo; exige `Filtro` + lanterna filtrada. |

---

## 5. Narrativa Ambiental (Sem Diálogo Expositivo)

1. **Cerca de Arame Arrombada (`[I1]`):** Onde o asfalto termina, a cerca da serra está aberta de dentro para fora, com retalhos de tecido preso nos arames e um rastro de pó pálido — confirmando a fala de Clara sobre os jovens que subiram a trilha e não voltaram.
2. **Postes de Madeira Tombados em Arco (`[C2]`):** Os cabos telefônicos caídos estão envolvidos por micélio esbranquiçado como se fossem raízes aéreas, antecipando visualmente o subdistrito de Evelyn Weaver (*Aracne*).
3. **Placa Enferrujada da Hesperia (`[I3]`):** *"Área de Monitoramento Florestal — Acesso Restrito — Hesperia Agroquímica"*, quase totalmente engolida por líquen bioluminescente.

---

## 6. Pontos Interativos & Costura Sistêmica

| ID do Objeto | Tipo | Entrega / Função | Skills Canônicas | Pilares Costurados |
| :--- | :--- | :--- | :--- | :--- |
| `obj_trail_fence` | Investigável (`I1`) | Pista `clue_trail_missing_youth` (conecta ao relato de Clara no Bar). | `pack_scent` (sente odor doce/químico nos retalhos) / `ash_memory`. | Investigação + Personagens |
| `obj_trail_backpack` | Container (`I2`) | 1× `Pilha D`, 2× munição `.38` e bilhete rabiscado *"o zumbido para perto da casa dela"*. | `hive_hum` (confirma variação acústica subindo a encosta). | Loot + Narrativa |
| `obj_trail_night_flora` | Foco de Coleta (`F1`) | **`Flora Bioluminescente Noturna`** (exclusiva Noite/Corrompida; exige lanterna apagada/filtrada). | `plague_taxonomy` (avisa sobre fotossensibilidade) / `shadow_step` (aproximação furtiva). | Coleta + Ciclo 5 + Síntese |
| `obj_trail_miasma_gate` | Gating Metroidvania (`I3`) | Bloqueia passagem ao Distrito 5 sem `Filtro Respiratório ("Ramo de Ouro")`. | `subsoil_breath` (mede toxicidade real; mente em `< 50%` dizendo que dá para passar sem filtro!). | Gating + Sanidade |

---

## 7. Compatibilidade FPS 1ª Pessoa & Sprites Billboard

* **Arena Natural Livre (`14m × 16m`):** A Clareira dos Postes Quebrados evita "túnel de 2m" onde combate 1vN sem grid ficaria travado. Tronco `[C1]` (altura `0.9m`) permite atirar por cima em mira FPS enquanto atrasa o avanço do inimigo.
* **Leitura do Billboard na Neblina:** O Operário `[E1]` posiciona-se no centro-norte da clareira (`~12m` da entrada Sul da clareira), exatamente no limite da distância de neblina noturna (`10m`), surgindo aos poucos quando o jogador dá dois passos — sem pop-in brusco e com hitbox de corpo + ponto fraco (olhos/glândula) totalmente desobstruídos para `FpsAimCaster`.
