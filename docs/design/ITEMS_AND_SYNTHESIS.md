# ITEMS_AND_SYNTHESIS.md (v3 — Canon Final: Tempo Real *Sulfur* & Minigames) — MUSHI

> **Documento-alvo:** `docs/design/ITEMS_AND_SYNTHESIS.md`
> **Versão:** 3.0 Oficial (catálogo puro de dados alinhado a `CANON_MASTER.md` e `GAMEPLAY.md` v4 — combate em tempo real sem AP + minigames comunitários *immersive sim*).

---

## 1. Equipamentos Analógicos & Armas (Combate Tempo Real *Sulfur*)

| Item | Onde é Obtido | Função em Tempo Real & Exploração |
| :--- | :--- | :--- |
| **Lanterna Analógica (Pilha D)** | Inventário inicial | Ilumina a neblina e revela **olhos compostos** e pontos fracos no escuro (`Foto-exposição`); apaga com `[F]` para furtividade e colheita de `Flora Noturna`. |
| **Barra de Ferro Enferrujada** | Galpão da Cooperativa / Pátio Industrial (Ato 1) | Golpe corpo a corpo rápido (`Contundente`, consome Stamina); **racha hexoplacas leves** e causa *stagger* em infectados Estágio 3 sem gastar munição; força trancas mecânicas. |
| **Kit de Extração de Esporos** | Posto Médico / Cooperativa | Coleta amostras vivas (`Resina`, `Icor`) segurando a interação em hospedeiros atordoados em tempo real ou focos dormentes; risco de falha se `Sanidade < 50%`. |
| **Gravador de Fita Portátil** | Estação de Rádio / Delegacia | Reproduz `Fita Master` e `Rolos de Fita` para quebrar mentiras em interrogatórios. |
| **Revólver .38 / Espingarda Local** | Carro do detetive (`2 balas` na Cena 1) / Delegacia (`+4 cartuchos` e espingarda no Ato 2) | **Combate estilo *Sulfur* (`Balístico`):** mira FPS precisa em tempo real, recarga manual sob pressão; munição escassa anos 1980 e disparos atraem castas próximas. |
| **Caixa de Chicletes & Café (2,5 colheres)** | Inventário / Motel (*Hub*) / Loja de Conveniência | Ritual analógico de John (ex-fumante + café com 2,5 colheres de açúcar); alivia tensão leve sem apagar memória investigativa. |

---

## 2. Insumos Cotidianos (Tecido Urbano & Minigames Comunitários)

| Insumo | Origem (Local / NPC) | Uso em Síntese & Minigames *Immersive Sim* |
| :--- | :--- | :--- |
| **Pano & Carvão Ativado** | Mercearia (Sam Delgado) / Motel | Base estrutural do `Filtro Respiratório` e minigame de filtragem comunitária. |
| **Café Forte, Açúcar & Ervas** | Mercearia / Motel (*Hub*) / Bar | Base do `Tônico de Lúcido Despertar` e ritual de café de John. |
| **Pilhas D, Chicletes & Frascos** | Posto c/ Conveniência (Roy) / Mercearia | Recarga de lanterna, recipientes de coleta e suprimento de campo. |
| **Ácido de Bateria & Fios** | Posto de Gasolina / Pátio Industrial | Catalisador do `Soro Corrosivo` e minigame de reparo elétrico/rádio. |
| **Água Filtrada & Bandagens** | Posto Médico da Serra (Ruth Carter) | Cura de HP, solvente do `Antídoto Estabilizador` e suprimento clínico. |

---

## 3. Espécimes & Reagentes Brutos (Coleta / Extração em Tempo Real)

| Espécime / Reagente | Origem & Condição | Uso Principal na Síntese & Comunidade |
| :--- | :--- | :--- |
| **Esporo Pálido Comum** | Postes, tratores e frestas da Praça / Vila (Dia ou Noite) | Base para filtros simples e `Soro Corrosivo` nível 1. |
| **Resina de Colmeia Alterada** | Apiários / Bosque — **exige imobilizar hospedeiro em tempo real** | Estabiliza compostos; obrigatório para `Filtro`, `Antídoto` e `Soro Reverso`. |
| **Icor Quitinoso** | **Extração ativa** em carcaças ou infectados Estágio 3 atordoados | Potencializa `Soro Corrosivo de Quitina` contra hexoplacas pesadas. |
| **Flora Bioluminescente Noturna** | Floresta / Bosque — **floresce apenas em Noite Corrompida** | Componente finito de `Antídoto Estabilizador` e `Tônico de Lúcido Despertar`. |
| **Água Turva da Fonte** | Curso d'água / Poços de Ashpine | Calibra a dosagem real do `Soro Reverso` (exige conexão no quadro). |
| **Filamento Micelial Condutor** | Fiação caída perto da Estação de Rádio (*Aracne*) | Base para `Isca de Ressonância` e reparos comunitários. |
| **Esporo Primordial da Colmeia** | Minas Abandonadas (núcleo) / Centro de Pesquisa Hesperia | Ingrediente único de fim de jogo para o `Soro Reverso (Protótipo)`. |

---

## 4. Receitas de Síntese (*Phármakon* — Bancada do Motel / Posto Médico / Laboratório)

| Composto (Classe *Phármakon*) | Receita (Ingredientes) | Efeito em Tempo Real & Narrativo | Custo / Efeito Colateral |
| :--- | :--- | :--- | :--- |
| **1. Filtro Respiratório ("Ramo de Ouro")** *(Moli/Limiar)* | 2× `Esporo Pálido` + 1× `Resina` + `Pano & Carvão` | Protege contra **hiperoxigenação** e miasma denso nas Minas Abandonadas e no Centro de Pesquisa. | Durabilidade cai com dano sofrido; exige recarga contínua com `Esporo Pálido`. |
| **2. Antídoto Estabilizador** *(Néctar/Vigor)* | 1× `Resina` + 2× `Flora Noturna` + `Água Filtrada` | Freia a progressão do **Dia 1→2→3** em moradores e eleva confiança comunitária (*Immersive Sim*, evitando o Final 4). | Consome recursos finitos que poderiam ir para tônicos ou combate. |
| **3. Tônico de Lúcido Despertar** *(Néctar/Vigor)* | 1× `Flora Noturna` + `Café & Ervas` | Restaura **+35 Sanidade** e silencia paranoia das **12 skills** sem apagar pistas. | **Rebote:** reduz velocidade de movimento e recarga por alguns segundos. |
| **4. Soro Corrosivo de Quitina** *(Sangue de Nesso)* | 2× `Esporo Pálido` + `Água Turva` (ou `Icor`) + `Ácido` | Arremessável em tempo real (`Corrosivo`); dissolve **hexoplacas** e expõe dano crítico na mira FPS. | **Retrocesso Tóxico:** nuvem ácida temporária na área de impacto. |
| **5. Isca de Ressonância** *(Moli/Limiar)* | 1× `Filamento Micelial` + 1× `Resina` | Arremessável em tempo real (`Ressonância`); quebra coordenação de castas ou distrai patrulhas para fuga furtiva. | Atrai atenção de insetoides se usada em rua aberta à noite. |
| **6. Soro Reverso (Protótipo)** *(Caldeirão de Medéia)* | `Esporo Primordial` + `Água Turva` + `Resina` | Essencial para o **Final 2 (*Fogo sobre Ashpine*)** no Ato 3. | **Validação Epistêmica:** falha parcialmente se os dados hídricos e da Cooperativa não estiverem conectados no quadro. |

### 4.1 Álcool (*Anti-Phármakon / Letes*) vs. Contagem `15→0` (PTSD)
* **Uísque (Bar / Motel):** Estabiliza a mira FPS em tempo real (**+15 Estabilidade Temporária**), mas **apaga 1 a 2 conexões recentes** no quadro de dedução e aproxima do colapso.
* **Contagem Regressiva `15→0`:** Ação lúcida em crises de PTSD que dura alguns segundos em tempo real (exigindo cobertura), preservando 100% da memória investigativa.

---

## 5. Itens-Chave Investigativos (Provas Físicas Analógicas)

| Prova Física | Localização | Uso no Quadro de Dedução & Diálogos |
| :--- | :--- | :--- |
| **Carta Amassada de Emily** | Inventário inicial (Carro) | Quebra a desconfiança inicial de Clara; ancora a busca de John. |
| **Molho de Chaves (`COOPERATIVA`)** | Passado por Clara no Bar Local | Abre o Galpão da Cooperativa Agrícola. |
| **3 Registros da Cooperativa** | Galpão da Cooperativa (Puzzle **`74-09-13`**) | Abre o arquivo metálico e comprova a origem dos lotes da Hesperia. |
| **Fichas dos Desaparecidos** | Arquivo metálico da Cooperativa | Confronta Martha e desmonta a negação do Xerife Graves na Delegacia. |
| **Livro de Hóspedes do Motel** | *Pinecrest Motel* (Helen Park) | Liga os auditores desaparecidos às valas de Walter Finch e aos registros da capital. |
| **Prontuários Apagados da Mineradora** | Posto Médico da Serra (Ruth Carter) / Biblioteca | Comprova o surto original de 100 anos e a hiperoxigenação. |
| **Rolos de Fita da Central** | Rede Telefônica (Evelyn Weaver) | Prova vocal do conluio da Delegacia com o Chefe de Segurança da Hesperia. |
| **Fita Master da Rádio AM** | Estação de Rádio (Nora Bell) | Prova que Emily lidera o projeto voluntariamente (gancho para a virada do Ato 2). |
| **Relatos Cosmológicos dos Povos Originários** | Bosque / Floresta (Descendente) | Peça-chave epistêmica para desbloquear o **Final 3 (*O Limiar de Má*)**. |
