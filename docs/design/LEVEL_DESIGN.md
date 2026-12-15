# LEVEL_DESIGN.md (v5 — Canon Final Consolidado: Os 20 Locais de Ashpine) — MUSHI

> **Documento-alvo:** `docs/design/LEVEL_DESIGN.md`
> **Versão:** 5.1 Oficial Consolidada (absorve integralmente `LOCAIS_E_LEVEL_DESIGN_COMPLETO.md` sem duplicação de arquivos; alinhada a `CANON_MASTER.md`, puzzle `74-09-13`, combate *Sulfur* e `.38` com 2 balas no Carro).

---

## 1. Filosofia Espacial: *Pólis*, *Agros*, *Ma* e *Immersive Sim*

Ashpine é uma cidade montanhesa isolada com **estrada única**, fundada por colonizadores para mineração de carvão (**100 anos** de escavações até o acidente de **1974** e o fechamento do cinema drive-in). O mapa opera em quatro eixos:

1. **Estética (*Silent Hill f* + *Green Hell* + *Shroom and Gloom* + *Ovates of the Wheel*):** Retro low-poly + pixel art `Nearest-Neighbor` + billboards 2D (`ART_DIRECTION.md`). A *pólis* decadente sob nevoeiro branco-acinzentado desliza para flora parasita hiperoxigenada de beleza grotesca (*Silent Hill f*) e selva claustrofóbica (*Green Hell*).
2. **Arquitetura do *Ma* (Okano):**
   * ***Engawa* (Limiar):** **Motel da Beira de Estrada (*Hub* Principal)**, **Bar Local** e **Igreja**.
   * ***Sandô* (Preparação):** **Bosque → Floresta → Minas Abandonadas** exigem preparo respiratório (`Filtro Respiratório`) e auditivo.
   * ***Yohaku* (Vazio Potencial):** Silêncios abruptos na neblina amplificando `Zumbido de Colmeia` antes de emboscadas em tempo real.
3. **Tempo Híbrido & 4 Estados (`NORMAL` → `WARNING` → `CORROMPIDA`):** Tempo real contínuo na exploração (**pausado** durante diálogos, leitura de documentos e Quadro de Dedução) + avanços em blocos ao trocar de região, entrar em estabelecimentos, descansar ou concluir minigames.
4. **Combate Tempo Real (*Sulfur*) & Rotas *Immersive Sim*:** Múltiplas entradas (chaves, janelas laterais, dutos, atalhos subterrâneos), furtividade e cobertura física para esquiva e recarga manual.

---

## 2. Grafo Mestre de Conectividade (20 Locais Oficiais)

```
[Estrada Única da Montanha]
         │
         ▼
[1. Carro do Detetive] ──► [2. Motel da Beira de Estrada (HUB PRINCIPAL)]
                                 │
    ┌────────────────────────────┼────────────────────────────┬────────────────────────────┐
    ▼                            ▼                            ▼                            ▼
[3. Posto c/ Conveniência] [4. Praça Central]           [5. Bar Local]              [6. Vila Residencial]
                                │  │  │                       │                            │
         ┌──────────────────────┘  │  └──────────┐            ▼                            ▼
         ▼                         ▼             ▼      [11. Delegacia]             [12. Escola]
  [7. Prefeitura]          [8. Biblioteca]  [9. Mercearia]    │                            │
                                                 │            ▼                            ▼
                                                 │     [13. Galpão da Cooperativa]   [14. Igreja]
                                                 ▼            │                            │
                                        [10. Estação de Rádio]◄──(fiação Aracne)── [15. Posto Médico da Serra]
                                                                                           │
    ┌──────────────────────────────────────────────────────────────────────────────────────┘
    ▼
[16. Bosque] ──(curso d'água)──► [17. Floresta] ──► [18. Pátio Industrial Abandonado]
                                         │                        │
                                         ▼                        ▼
                                [19. Minas Abandonadas] ──► [20. Centro de Pesquisa Hesperia (Colmeia)]
```

---

## 3. Matriz dos 4 Estados do Mundo

| Estado | Visibilidade & Atmosfera | Narrativa, Coleta & Combate Tempo Real (*Sulfur*) |
| :--- | :--- | :--- |
| **Normal — Dia** *(Pólis Estagnada)* | Nevoeiro branco-acinzentado (~18m); chuva fina; leitura nítida de placas e jornais. | Moradores ativos para minigames comunitários; `Esporo Pálido` e `Água Turva`; 12 skills lúcidas (`Sanidade ≥ 50%`). |
| **Normal — Noite** *(Pólis Sitiada)* | Escuridão anos 1980; bolsões âmbar no Motel, Bar e Posto (~10m). | Toque de recolher do Xerife Graves; Nora Bell transmite alertas `WARNING` na Rádio AM; lanterna obrigatória. |
| **Corrompida — Dia** *(Agros em Invasão)* | Névoa esverdeada baixa (~10m); raízes rompem o asfalto; ar **hiperoxigenado**. | Exige `Filtro Respiratório`; moradores sem ajuda entram no Dia 2/3 clínico; `Filamento Micelial` ativo na fiação. |
| **Corrompida — Noite** *(Averno / Colmeia)* | Visibilidade mínima (~6m); casulos de 5–10h pulsando; bioluminescência pálida (*Shroom and Gloom*). | `Flora Noturna` abre exclusivamente; castas insetoides patrulham em tempo real; disparos `.38` atraem reforços. |

---

## 4. Integração do Gerador Procedural (`systems/roguelike/`)

* **Locais-Âncora Fixos (`ROOMS/`):** Os espaços narrativos e comunitários (Motel, Bar, Delegacia, Cooperativa, Igreja, Posto Médico, Centro de Pesquisa) são autorais e fixos.
* **Zonas Mutáveis do Labirinto de Dédalo (`systems/roguelike/`):** Os túneis profundos das **Minas Abandonadas (19)**, as trilhas corrompidas da **Floresta (17)** e as alas tomadas do **Pátio Industrial (18)** usam o gerador procedural por seed no estado `CORROMPIDA`, materializando o crescimento noturno do micélio e casulos.

---

## 5. Fichas Completas dos 20 Locais de Ashpine

### 1. Carro do Detetive *(Vertical Slice)*
* **Função:** Cena 1 (introdução, tutorial PTSD `15→0` vs. uísque) e estoque analógico na entrada da estrada única.
* **Atmosfera & Estados:** Micro-*engawa* chuvoso (cinzeiro com papéis de chiclete, estática no rádio). No estado Corrompida, musgo ácido e esporos selam o para-brisa e a saída.
* **Recursos:** `Carta Amassada de Emily`, frasco de uísque (*Letes*) e **`Revólver .38` com 2 balas no porta-luvas**.

### 2. Motel da Beira de Estrada (*Hub Principal — Vertical Slice*)
* **Função:** Base central de John (Quarto 4): **Quadro de Dedução Manual**, **Bancada de Síntese 1**, cafeteira (**2,5 colheres de açúcar**) e descanso seguro.
* **Atmosfera & Estados:** Letreiro neon com "E" piscando na neblina, corredor externo coberto (*engawa*). No Corrompida, manchas *tarashikomi* nos rodapés e zumbido atravessando paredes.
* **Minigame 1:** Vedação do filtro de carvão do aquecedor para **Martha Kowalski** (libera descanso restaurador + receita base do `Filtro Respiratório`).

### 3. Posto de Gasolina com Loja de Conveniência
* **Função:** Abastecimento analógico (pilhas D, chicletes, ácido de bateria) e controle da saída da serra (**Roy Dawson**).
* **Estados & Minigame:** No Corrompida, tanque subterrâneo vaza solvente misturado a micélio criando poças ácidas. Minigame de reparo do gerador auxiliar libera combustível comunitário e notas dos caminhões da Hesperia.

### 4. Praça Central
* **Função:** Eixo cívico conectando Prefeitura, Biblioteca, Mercearia e Estação de Rádio.
* **Atmosfera & Estados:** Coreto descascado, estátua dos mineradores coberta de musgo e placa apagada do antigo cinema drive-in; mural comunitário com desaparecidos. À noite/Corrompida, batedores insetoides emboscam junto à estátua.

### 5. Bar Local — *The Rusty Lantern* *(Vertical Slice)*
* **Função:** *Engawa* comunitário (**Martha & Clara Kowalski**, entrada do **Xerife Graves**, telefone de disco para o **Cap. Frank Miller** e Rádio AM 91.4).
* **Minigame 2 & Pistas:** Triagem de galões limpos nos fundos conquista confiança e faz Clara passar o `Molho de Chaves (COOPERATIVA)`. Se a confiança quebrar ou a cidade colapsar, perde-se o abrigo no Ato 3.

### 6. Vila Residencial
* **Função:** Vitrine visceral do **ciclo clínico de 3 dias** nas casas dos trabalhadores.
* **Estados & Minigame:** Dia 1 (febre atrás de portas fechadas) → Dia 2 (gritos paranoicos e hidrofobia) → Dia 3/Corrompida (**casulos de 5–10h** pulsando em quartos tomados por micélio — *Silent Hill f*). Entregar `Antídoto` e vedar frestas salva famílias da postura parasitária.

### 7. Prefeitura
* **Função:** Acobertamento burocrático entre a mineradora de 100 anos e a Hesperia.
* **Estados & Pistas:** De dia exige acesso/persuasão; à noite o **Diretor Corporativo** tenta incinerar escrituras da mineradora, concessão da Hesperia e planta do drive-in demolido sobre uma fenda subterrânea.

### 8. Biblioteca
* **Função:** Memória histórica de Ashpine e registros dos **Povos Originários**.
* **Estados & Pistas:** Estantes de carvalho em *yohaku* silencioso; no Corrompida, o fungo devora jornais antigos. Contém o arquivo do acidente de 1974, o fechamento do drive-in e transcrições dos contos cosmológicos indígenas.

### 9. Mercearia (*Delgado's General Store*)
* **Função:** Suprimentos para minigames comunitários e insumos de síntese (**Sam Delgado**).
* **Estados & Minigame:** Prateleiras esvaziam ao longo dos 3 dias; racionar suprimentos limpos para a Vila e o Posto Médico sobe confiança comunitária e libera ervas/solventes.

### 10. Estação de Rádio (Torre Sul AM 91.4)
* **Função:** Operada por **Nora Bell** (*Cassandra*); emite alertas `WARNING` de hiperoxigenação e guarda a `Fita Master`.
* **Estados & Minigame:** A transmissão atrai enxames à noite; minigame de reparo/solda do transmissor protege Nora e impede a perda da `Fita Master`.

### 11. Delegacia *(Vertical Slice)*
* **Função:** Base do **Xerife Arthur Graves** e sala de evidências.
* **Rotas *Immersive Sim*:** Janela lateral furtiva (`Passo de Sombra`), persuasão na recepção (`Voz de Distintivo`) ou força bruta (`Barra de Ferro`).
* **Pistas & Recursos:** `Autorizações da Estrada Única` (23h–03h rumo às minas), `Ofício Disciplinar` dos 10 anos de John (com bilhete do Chefe de Segurança) e **+4 cartuchos extras de `.38`** (espingarda liberada se Graves quebrar a negação no Ato 2).

### 12. Escola
* **Função:** Pico psicológico do PTSD de John (espelho do caso da garotinha de 9 anos).
* **Atmosfera & Mecânica:** Carteiras pequenas, giz, desenhos infantis de "pessoas com asas atrás das árvores". Dispara checagens de `Memória de Cinza` exigindo **contagem `15→0`** ou uísque (*Letes*).

### 13. Galpão da Cooperativa Agrícola *(Vertical Slice)*
* **Função:** Primeiro grande divisor investigativo — puzzle dos 3 registros (**`74-09-13`**).
* **Atmosfera & Recompensas:** Tratores tomados por hifas, chapa corrugada, escritório envidraçado. Abrir o arquivo **`74-09-13`** entrega **`Fichas dos Desaparecidos`**; bancada lateral entrega **`Barra de Ferro`** e **`Kit de Extração de Esporos`**.

### 14. Igreja
* **Função:** Refúgio espiritual do **Padre** (*Éaco*) abrigando infectados em Dia 1–2 longe do Chefe de Segurança.
* **Minigame & Dilema:** Preparo de compressas e vedação de vitrais; denunciar a Igreja desencadeia tragédia, ajudar preserva sobreviventes até o Ato 3.

### 15. Posto Médico da Serra
* **Função:** Centro clínico de **Ruth Carter** (*Esculápio*); comprova biologicamente o ciclo de 3 dias e a hiperoxigenação.
* **Minigame & Pistas:** Calibrar dosagens e analisar lâminas no microscópio analógico desbloqueia receitas avançadas de *phármakon* e os prontuários apagados de 1974. No Corrompida, pacientes em Dia 3 rompem contenções.

### 16. Bosque
* **Função:** *Sandô* inicial e único curso d'água de pesca/coleta; abriga a fiação caída da **Arquivista (Evelyn Weaver / Aracne)**.
* **Minigame & Coleta:** Coleta limpa no riacho, primeiro contato com o **Descendente dos Povos Originários** e corte silencioso de `Filamento Micelial` sem alertar Tecelãs.

### 17. Floresta
* **Função:** Domínio pleno do *Agros* Carbonífero (*Green Hell* + *Silent Hill f*); lar do **Descendente dos Povos Originários** e da `Flora Bioluminescente Noturna`.
* **Estados:** Exige `Filtro Respiratório` em áreas baixas; ativa zonas procedurais de `systems/roguelike/` no estado Corrompida; contos cosmológicos indispensáveis para o **Final 3**.

### 18. Pátio Industrial Abandonado
* **Função:** Eixo logístico da antiga mineradora usado pelos caminhões da Hesperia.
* **Estados:** Patrulhado à noite por homens do **Chefe de Segurança** no Ato 2; no Corrompida, contêineres abrigam ninhos de extração ativa (*Aristeu/Proteu*) e alas procedurais.

### 19. Minas Abandonadas *(Entrada na Vertical Slice)*
* **Função:** Escavações de 100 anos onde o meteorito pré-Carbonífero foi despertado; lar do **Minerador Antigo** (*Dédalo*).
* **Vertical Slice & Profundezas:** Na **Entrada das Minas** ocorre o **combate obrigatório em tempo real estilo *Sulfur*** contra o **1º Infectado Estágio 3** + *cliffhanger* do casulo pulsando. Nas galerias fundas (zonas procedurais + hiperoxigenação extrema), o Minerador revela o atalho até o laboratório.

### 20. Centro de Pesquisa Hesperia (*Núcleo / Colmeia*)
* **Função:** Virada do Ato 2 (revelação da **Rainha Emily**) e Clímax do Ato 3 (escolha dos **4 Finais**).
* **Atmosfera & Recursos:** Concreto estéril anos 1980 devorado por catedral orgânica de quitina e seda micelial (*Silent Hill f*). Abriga a **Bancada Química Avançada 2**, o `Esporo Primordial da Cratera` e o confronto final.
