# ITEMS_AND_SYNTHESIS.md — Catálogo de Equipamentos, Insumos, Receitas & Provas — MUSHI

> **Documento-alvo:** `docs/design/ITEMS_AND_SYNTHESIS.md`
> **Versão:** 1.0 Oficial (catálogo puro de dados; filosofia, loops e regras de combate/sanidade vivem em `GAMEPLAY.md`)

---

## 1. Equipamentos Analógicos & Ferramentas de Campo

| Item | Onde é Obtido | Custo & Função Sistêmica |
| :--- | :--- | :--- |
| **Lanterna Analógica (Pilha D)** | Inventário inicial de John | **1 AP (Foto-exposição):** ilumina corredores escuros, faz olhos compostos refletirem e marca pontos fracos/glândulas na mira FPS. Consome pilhas extras da Mercearia em ciclos longos. |
| **Barra de Ferro Enferrujada** | Galpão de Arquivos / Cooperativa (Ato 1) | **2 AP + Stamina (Contundente):** quebra postura e atordoa alvos sem carapaça pesada; força trancas mecânicas no Vale. |
| **Kit de Extração de Esporos** | Sala de Campo da Cooperativa / Vale | **2 AP + Stamina (curto alcance em alvo Atordoado):** coleta `Resina` ou `Icor` sem romper a membrana; risco de falha crítica em **Sanidade < 50%**. |
| **Gravador de Fita Portátil** | Central Telefônica / Torre AM | Reproduz `Rolos de Fita da Central` e a entrevista de Emily para liberar confrontos de **Camada 2 (Pressão)** em `DIALOGUES/`. |
| **Revólver .38 (Afastado)** | Porta-luvas do sedã (após Ato 1) | **2 AP (Balístico — Mira FPS) / 1 AP (Recarregar ou Firmar Fôlego):** dano crítico em pontos expostos; munição escassa; disparos atraem enxames à noite. |

---

## 2. Insumos Cotidianos (Tecido Urbano — Distrito 1)

Ancoram a economia de síntese nos 4 NPCs cotidianos (`CHARACTERS.md` §5), evitando caixas de loot mágicas:

| Insumo | Origem (NPC / Local) | Uso na Síntese ou Sobrevivência |
| :--- | :--- | :--- |
| **Pano & Carvão Ativado** | `Delgado's General Store` (Sam Delgado) | Componente estrutural do `Filtro Respiratório ("Ramo de Ouro")`. |
| **Café Forte & Ervas Secas** | `Delgado's General Store` / Balcão do Bar | Base estabilizadora do `Tônico de Lúcido Despertar`. |
| **Pilhas D & Frascos de Vidro** | `Delgado's General Store` | Recarga de lanterna e recipientes de coleta ambiental. |
| **Ácido de Bateria** | Posto da Estrada (Roy Dawson) / `Delgado's` | Reagente catalisador do `Soro Corrosivo de Quitina`. |
| **Água Filtrada & Bandagens** | Posto Médico (Ruth Carter) | Recuperação básica de HP e solvente limpo para `Antídoto Estabilizador`. |

---

## 3. Espécimes & Reagentes Brutos (Coleta / Extração)

| Espécime | Origem & Condição de Estado | Regra de Coleta | Uso Principal |
| :--- | :--- | :--- | :--- |
| **Esporo Pálido Comum** | Nódulos dormentes na Rua Principal / Trilha (Dia ou Noite) | Coleta direta (`-3` a `-5` Sanidade sem filtro). | Filtros simples e corrosivo básico. |
| **Água Turva dos Poços** | Poços artesianos do Vale Agrícola (Dia ou Noite) | Coleta direta com frasco; poços exalam miasma contínuo. | Calibra o `Soro Reverso` (exige validação no quadro) e entra no corrosivo. |
| **Flora Bioluminescente Noturna** | Trilha da Encosta — **exclusiva em Noite / Corrompida** | Aproximação com lanterna filtrada/apagada (luz forte fecha as pétalas). | Ingrediente finito de `Antídoto Estabilizador` e `Tônico de Lúcido Despertar`. |
| **Filamento Micelial Condutor** | Central Telefônica — **Estado Corrompida** | Corte cirúrgico; vibração alerta infectados (`Passo de Sombra`). | Fabricação de `Isca de Ressonância`. |
| **Resina de Colmeia Alterada** | Apiários do Vale — **Extração Ativa (Combate 1vN)** | Atordoar/imobilizar hospedeiro antes de aplicar `Kit de Extração` (2 AP). | Obrigatório para `Filtro`, `Antídoto`, `Isca` e `Soro Reverso`. |
| **Icor Quitinoso** | Hospedeiros metamórficos atordoados — **Extração Ativa** | Extração em curto alcance sem matar o alvo antes da coleta. | Potencializa `Soro Corrosivo de Quitina` contra carapaças pesadas. |
| **Esporo Primordial da Cratera** | Núcleo Subterrâneo / Alas internas da Hesperia (Ato 3) | Exige `Filtro Respiratório` ativo + `Kit de Extração`. | Ingrediente único de fim de jogo do `Soro Reverso (Protótipo)`. |

---

## 4. Receitas de Síntese (*Phármakon*)

> **Bancadas:** **Bancada 1** (Fundos do Bar *The Rusty Lantern* — receitas 1, 2, 3 e 5) e **Bancada 2** (Laboratório da Hesperia Agroquímica — receitas 4 avançada e 6).
> **Regra de escassez:** `Resina de Colmeia` e `Flora Noturna` são finitas por ciclo; o jogador escolhe entre salvar sobreviventes, recuperar sanidade ou ampliar poder de combate.

| Composto (Classe) | Receita | Efeito Principal | Custo Colateral Obrigatório |
| :--- | :--- | :--- | :--- |
| **1. Filtro Respiratório ("Ramo de Ouro")** *(Classe II)* | 2× `Esporo Pálido` + 1× `Resina de Colmeia` + `Pano & Carvão` | **Gating:** permite atravessar zonas de miasma espesso (Trilha Alta, Hesperia, Cratera) sem erosão contínua de Sanidade. | Durabilidade limitada; degrada ao sofrer golpes ou permanecer no subsolo (recarrega com `Esporo Pálido`). |
| **2. Antídoto Estabilizador** *(Classe I)* | 1× `Resina de Colmeia` + 2× `Flora Noturna` + 1× `Água Filtrada` | **Narrativo:** trava a progressão Estágio 1→2 em sobreviventes (Clara, Daniel, Ruth). | Consome espécimes noturnos finitos que poderiam ir para tônicos ou combate. |
| **3. Tônico de Lúcido Despertar** *(Classe I)* | 1× `Flora Noturna` + 1× `Café & Ervas` | **Sanidade:** restaura **+35 Sanidade** e silencia paranoia das 12 skills **sem apagar** conexões do quadro. | **Rebote:** `-1 AP` no primeiro turno se entrar em combate imediato. |
| **4. Soro Corrosivo de Quitina** *(Classe III)* | 2× `Esporo Pálido` + 1× `Água Turva` (ou `Icor Quitinoso`) + `Ácido de Bateria` | **Combate (1 AP — Corrosivo):** dissolve placas quitinosas pesadas e abre crítico na mira FPS. | **Retrocesso tóxico:** nuvem ácida na área de impacto (dano sem filtro) e névoa na mira por 1 turno. |
| **5. Isca de Ressonância** *(Classe II)* | 1× `Filamento Micelial` + 1× `Resina de Colmeia` | **Combate (1 AP — Ressonância):** quebra coordenação de enxame por 2 turnos ou distrai patrulhas. | Em área aberta à noite, o pulso sonoro atrai patrulhas distantes do distrito. |
| **6. Soro Reverso (Protótipo)** *(Classe IV)* | 1× `Esporo Primordial` + 1× `Água Turva` + 1× `Resina de Colmeia` | **Clímax (Ato 3):** determina a estabilidade da reversão genética na Cratera. | **Validação Epistêmica:** só sai em **Grau Estável** com a conexão manual de `Água Turva` + `Logs da Cooperativa` + `Esporo Primordial` no quadro. |

### 4.1 *Anti-Phármakon* — Uísque (Balcão do Bar / Inventário)
* **Efeito imediato:** `+15 Estabilidade Temporária` (anula tremor da mira FPS por 1 cena/combate).
* **Custo (*Rio Letes*):** apaga/embaralha **1 a 2 conexões recentes** no quadro de dedução manual, bloqueia opções lúcidas da **Camada 2 (Pressão)** na cena atual e empurra o arco para o **Final B**.

---

## 5. Itens-Chave Investigativos (Provas Físicas Analógicas)

Não são consumidos na síntese; alimentam o **quadro de dedução manual** e desbloqueiam **Camada 2 (Pressão)** nos interrogatórios:

| Prova Física | Localização | Uso no Quadro / Diálogos |
| :--- | :--- | :--- |
| **Carta Amassada de Emily** | Inventário inicial | Quebra a desconfiança de Clara no Bar; ancora o arco pessoal de John (*Édipo*). |
| **Molho de Chaves (`COOPERATIVA`)** | Passado por Clara no Bar Local | Abre o Galpão de Arquivos da Antiga Cooperativa. |
| **3 Registros da Cooperativa** *(Jornal da Perfuração + Lote Hesperia + Livro de Ponto)* | Galpão de Arquivos (Puzzle Ato 1) | Gera a combinação do arquivo metálico e comprova a origem do vazamento químico. |
| **Fichas dos Desaparecidos** | Arquivo metálico do Galpão | Confronta Martha (familiar listado) e desmonta a negação do Xerife Graves. |
| **Livro de Hóspedes do *Pinecrest Motel*** | Recepção do Motel (Helen Park) | Prova a hospedagem dos 2 auditores da capital e conecta ao segredo de Walter Finch no Cemitério. |
| **Prontuários do Posto Médico** | Clínica da Serra (Ruth Carter) | Documenta cronologia clínica da quitinização antes das "transferências" da Hesperia. |
| **Rolos de Fita da Central** | Central Telefônica (Evelyn Weaver) | Prova vocal exclusiva de que o Xerife autorizou o corte das linhas externas e os caminhões noturnos. |
| **Gravação da Entrevista de Emily** | Torre Sul de Rádio AM (Nora Bell) | Prova que Emily defendia a restauração do Carbonífero meses antes — não foi sequestrada. |
| **Cartão Perfurado da Hesperia** | Estação de Bombeamento (Silvia Reyes) | Abre o atalho interno do Labirinto de Dédalo conectando o complexo de volta à Trilha da Encosta. |
