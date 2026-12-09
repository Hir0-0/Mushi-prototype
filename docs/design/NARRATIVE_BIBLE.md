# NARRATIVE_BIBLE.md — Bíblia Narrativa — MUSHI

> **Documento-alvo:** `docs/design/NARRATIVE_BIBLE.md`
> **Versão:** 1.0 Oficial (consolidada após Auditoria Anti-Slop v1)
> **Fontes ancoradas:** GDD Narrativo *MUSHI* (Gabriel M. C. P. Santos, 2026); *O Livro de Ouro da Mitologia* (Thomas Bulfinch); *Ma – a estética do "entre"* (Michiko Okano); *Digital Storytelling* (Diogo Augusto Gonçalves).

---

## 1. Premissa e Fantasia Central

Um ex-detetive de 35 anos (**John Mercer**), corroído pelo alcoolismo e pela culpa de seu afastamento policial, fica preso em uma cidade montanhesa isolada e analógica no final dos anos 1980 (**Ashpine**, *working name*). Um **esporo fúngico fóssil do período Carbonífero**, despertado em uma perfuração geológica profunda pela **Hesperia Agroquímica**, transforma lentamente a infraestrutura urbana em floresta úmida e os habitantes em insetos humanoides.

Enquanto sua sanidade se degrada, John explora em primeira pessoa uma cidade metroidvania (com ciclo **Dia/Noite** e estados **Normal** vs. **Corrompida** por distrito), investiga cenas com **12 skills mentais contaminadas** e **quadro de dedução manual**, interroga uma teia de **12 personagens recorrentes** (além do tecido cotidiano da cidade), realiza **coleta/extração** de espécimes e *icor*, **sintetiza reagentes e antídotos (*phármakon*)** e enfrenta infectados em combate tático 1vN por AP com mira FPS em pontos fracos.

---

## 2. Tom, Temas e Pilares Dramáticos

### 2.1 Tom (Voz Intencional)
* **Noir fúngico-analógico (anos 1980):** Chuva fina, neblina esverdeada rente ao chão, lâmpadas incandescentes amareladas, telefones de disco, fitas cassete, arquivos em papel, motel de beira de estrada e ausência total de internet.
* **Respiro cotidiano vs. colapso:** A vida comum da cidade pequena (bar, mercearia, posto médico, mecânico) ancora o horror — perder esses espaços ao longo da campanha gera peso emocional real, sem melodrama.
* **Trilha sonora base:** *Dark academia* clássica (cordas graves, piano melancólico, violoncelo sustentado e pausas abruptas que operam como silêncio *yohaku*).

### 2.2 Temas Centrais
1. **Culpa e Autoperdão (*Querer vs. Precisar*):** John *quer* resgatar **Emily Vance** para compensar o abandono passado; o que ele *precisa* é perdoar a si mesmo pelo fracasso policial (quase espancar até a morte um assassino de crianças solto por falta de provas) e pelo afastamento afetivo, sem fugir para o álcool (seu *anti-phármakon* / rio Letes particular) nem para a violência autodestrutiva.
2. **Solidão como Hubris Científica:** O motor emocional real de Emily é o **pavor do abandono e da solidão** — o desejo trágico de forjar uma colmeia simbiótica onde ninguém mais vá embora. O discurso de "salvar o planeta restaurando a atmosfera do Carbonífero com uma espécie resistente" é a **racionalização científica obsessiva** com que ela justifica sua transgressão.
3. **O "Entre" (*Ma*) e o *Phármakon*:** *MUSHI* recusa binários fáceis (humano puro vs. monstro; cura vs. veneno). Os infectados e os bairros ocupam um estado intersticial — retendo gestos laboriosos de sua vida humana dentro de carapaças quitinosas — enquanto toda substância biológica opera simultaneamente como remédio e veneno.

---

## 3. Regras do Fungo e Ecologia da Praga (*Topos / Ethos / Mythos*)

* **Origem (*Mythos*):** Durante escavações geológicas profundas em uma antiga cratera na serra, equipes da **Hesperia Agroquímica** perfuraram uma bolsa selada do período Carbonífero contendo um **esporo fúngico fóssil dormente**, capaz de reescrever tecidos orgânicos e acelerar o metabolismo vegetal.
* **Vetor e Acidente (*Topos*):** Sob fachada de pesquisa de defensivos agrícolas e recuperação de solo, a Hesperia arruinou a cooperativa familiar local. Vazamentos de contenção e liberações noturnas contaminaram a rede hídrica dos poços e o solo do vale, fazendo brotar flora anômala bioluminescente que expele miasma tóxico.
* **Metamorfose (*Ethos*):** A exposição crônica ao soro mutagênico e aos gases transforma gradualmente os moradores em **Povo Inseto** (Estágios 0 a 4, detalhados em `CHARACTERS.md`). Quanto maior a mutação, mais o comportamento oscila entre hábitos humanos residuais (voltar ao balcão, ao trator, ao telefone) e instinto coletivo de enxame.
* **Por que John ainda resiste:** Recém-chegado da capital (Estágio 0), ele não consumiu a água dos poços nem respirou anos de vazamento lento. Sua vulnerabilidade inicial é **psicológica e respiratória**: inalar esporos sem filtro derruba a sanidade abaixo de **50%** e ativa a contaminação paranoica de suas **12 skills mentais**.

---

## 4. Arquitetura Mitológica em 3 Camadas

> **Regra de tradução:** Nenhum mito entra como alegoria literal ou "fantasia de toga". Importamos estruturas trágicas, falhas morais (*hamartia*), tabus e metamorfoses para o realismo noir/biológico dos anos 1980.

### Camada 1 — Espinha Principal (Arco, Praga e Finais)

#### 4.1 Prometeu e Pandora (*O Livro de Ouro*, Cap. II)
* **Núcleo trágico:** Para corrigir uma falha da criação, Prometeu rouba o fogo proibido; como consequência, Pandora abre a caixa e espalha pragas físicas e espirituais, restando apenas a esperança no fundo.
* **Tradução orgânica:** Emily apropria-se do "fogo" biológico fóssil da cratera para reengenheirar a sobrevivência humana. Ao liberar os lotes noturnos, abre a caixa sobre Ashpine. O que resta no fundo da caixa é o `Soro Reverso (Protótipo)` — e o custo fatal de sua ativação.
* **Costura sistêmica:** **Síntese de *Phármakon* + Estado por distrito.** Avançar nas investigações da Hesperia acelera a transição de distritos para *Corrompida*, obrigando o jogador a disputar amostras finitas entre `Antídoto Estabilizador` para sobreviventes e o composto reverso do Ato 3.

#### 4.2 Enéias no Averno, a Sibila e o Rio Letes (*O Livro de Ouro*, Caps. XXXI–XXXII)
* **Núcleo trágico:** Enéias desce por uma cratera de vapores mefíticos com o ramo de ouro; reencontra Dido ferida e silenciosa e vê as almas beberem do rio Letes para esquecer a dor e a identidade. Caronte recusa passagem aos insepultos.
* **Tradução orgânica:** A investigação de John é uma *katábasis* da cidade-pólis até a cratera subterrânea. O álcool de John opera como o rio Letes (anestesia da culpa que apaga conexões do quadro de dedução). O confronto final com Emily ecoa o reencontro com Dido marcada pelo abandono.
* **Costura sistêmica:** **Sanidade + Gating Metroidvania.** Zonas de miasma espesso bloqueiam a descida até John sintetizar o `Filtro Respiratório ("Ramo de Ouro")`; beber uísque apaga **1 a 2 conexões recentes** no quadro de dedução.

---

### Camada 2 — Elenco, Facções & Distritos

| Mito-base (*O Livro de Ouro*) | Facção / Personagem / Distrito | Núcleo Trágico Traduzido | Costura Sistêmica |
| :--- | :--- | :--- | :--- |
| **Os Mirmidões e a Peste de Éaco** (Cap. XII) | **Povo Inseto & Vale Agrícola / Poços** | Peste que contamina poços e esvazia casas; invertido em *MUSHI*: moradores viram insetoides que ainda repetem rotinas agrícolas/comerciais. | **Investigação hídrica + Combate 1vN:** deduzir focos pela `Água Turva dos Poços`; inimigos atacam em coordenação de enxame. |
| **Dédalo e o Labirinto** (Cap. XX) | **Hesperia Agroquímica & Zonas Corrompidas** | Artífice constrói corredores mutáveis para ocultar uma transgressão e fica preso na própria obra. | **Procedural do Ciclo 4 + Gating:** corredores das alas corrompidas se reorganizam via gerador procedural; exige atalhos e chaves analógicas. |
| **Baco e Penteu** (Cap. XXI) | **Xerife Arthur Graves & Rua / Encosta** | Autoridade nega o fenômeno nos bosques, reprime quem investiga e é destruída pelo enxame na mata. | **Diálogos (Camada 2) + Alerta do distrito:** confrontá-lo sem provas fecha a delegacia e o empurra para a morte na mata. |
| **Ceres e Prosérpina** (Cap. VII) | **Martha & Clara Kowalski (Bar Local)** | Mãe aterrada tenta proteger a filha pelo silêncio; a jovem deixa uma pista física e já provou o ar do submundo. | **Pistas indiretas + Escolha moral:** Clara entrega a chave do galpão; salvá-la exige `Antídoto Estabilizador` antes do fim do Ato 2. |
| **Cupido e Psique** (Cap. XI) | **John, Emily & Daniel Brooks** | Quebrar o tabu de "iluminar" o parceiro oculto destrói a ilusão; abrir câmaras seladas libera o torpor estígio. | **Dedução manual + Armadilhas de sanidade:** abrir gravações seladas revela a verdade sobre Emily, mas dispara queda severa de sanidade. |
| **Cassandra, Sila & Polidoro** (Caps. XIII, XXVI, XXXI) | **Nora Bell (Rádio AM), Silvia Reyes & Walter Finch** | Voz viva ignorada no rádio AM, técnica repudiada na estação de bombeamento e coveiro dos corpos insepultos da capital. | **Teia de 12 personagens:** ignorar alertas de frequência, trair Silvia ou errar a dedução no cemitério bloqueia atalhos, provas e evacuação. |

---

### Camada 3 — Micro-mitos (Casos, Inimigos, Coleta & Síntese)

1. **Diana e Actéon (Cap. IV) — 12 Skills Contaminadas:** Em **Sanidade < 50%**, as 12 vozes mentais de John voltam-se contra ele com paranoia e falsos diagnósticos, exigindo validação por provas físicas ou `Tônico de Lúcido Despertar`.
2. **Aracne e Minerva (Cap. XIV) — Evelyn Weaver (Tecelã da Rede):** Ex-telefonista que ligou os registros da cooperativa ao Xerife; silenciada com soro concentrado, habita os postes telefônicos e só expõe o ponto fraco abdominal em **mira FPS** ao tecer armadilhas.
3. **Aristeu e Proteu (Cap. XXIV) — Henry Oakes & Extração em Hospedeiros:** Nos apiários do Vale Agrícola, hospedeiros alternam posturas até serem atordoados/imobilizados em combate, permitindo extrair `Resina de Colmeia Alterada` e `Icor Quitinoso` sem destruir a amostra.
4. **Medéia e o Sangue de Nesso (Caps. XVII, XIX) — *Phármakon* & Custos Colaterais:** Compostos colhidos à noite salvam sobreviventes ou corroem quitina — sempre carregando rebote fisiológico, nuvem tóxica ou exigência de validação epistêmica.
5. **Édipo e a Esfinge (Cap. XVI) — O Detetive como Origem da Culpa:** A investigação das fichas e da `Omissão da Capital` revela que a praga não é só crime corporativo externo: o abandono de John contribuiu diretamente para o isolamento extremo de Emily, e a capital deixou a carta chegar até ele justamente para usar um ex-policial desacreditado como bode expiatório.

---

## 5. Estrutura em 3 Atos

### Ato 1 — Chegada, Silêncio e Desaparecimento (*Mundo Ordinário em Ruína*)
* **Falha do Protagonista:** John chega exausto, dependente de álcool e carregando a culpa do afastamento policial.
* **Incidente Incitante:** A `Carta Amassada` de Emily atrai John até Ashpine (com a capital deixando o caso correr nas mãos de alguém descartável). No Bar Local (*The Rusty Lantern*), encontra hostilidade de Martha, silêncio imposto pelo Xerife Graves e o desaparecimento de Emily.
* **Gatilho do Ato 1:** Com o `Molho de Chaves (COOPERATIVA)` passado por Clara, John entra no Galpão de Arquivos, cruza três registros analógicos (data da perfuração/descoberta no jornal, código de lote da Hesperia e livro de ponto agrícola) e obtém as `Fichas dos Desaparecidos`. Pelo telefone de disco, descobre com o Capitão Miller que foi deixado à própria sorte; após romper o bloqueio do Xerife na rua nebulosa, enfrenta o primeiro Morador Mutante na Trilha da Encosta e chega à casa de Emily.

### Ato 2 — A Descida ao Averno (*Conflito Moral e Mutação*)
* **Ponto Central (Falsa Vitória):** John sintetiza o `Filtro Respiratório ("Ramo de Ouro")` e atravessa os distritos em degradação (Vale Agrícola, Central Telefônica, Estação de Bombeamento e alas da Hesperia). Pelos boletins de Nora Bell na Torre AM, pelas gravações no laboratório e por Daniel Brooks, descobre que Emily nunca foi sequestrada: ela é a cientista-chefe por trás do projeto Carbonífero.
* **A Queda (Fundo do Poço):** Distritos avançam para o estado **Corrompida**; o comércio cotidiano (Mercearia, Posto Médico, Motel) sofre colapso ou fechamento. A escassez de `Flora Bioluminescente Noturna` e `Resina de Colmeia` obriga John a escolher entre salvar sobreviventes (Clara, Daniel) com `Antídoto Estabilizador` ou produzir reagentes de combate, enquanto a sanidade cai e as 12 skills entram em conflito paranoico (*Actéon*).

### Ato 3 — Confronto no Centro do Labirinto (*Clímax e Redenção*)
* **Clímax:** John atravessa o corredor de *yohaku* máximo até a Cratera Subterrânea para administrar o `Soro Reverso (Protótipo)`. A estabilidade da reação depende da **validação epistêmica** no quadro de dedução (`Água Turva dos Poços` + `Logs da Cooperativa` + `Esporo Primordial`). Diante do limite irreversível de sua própria mutação e da presença de John, Emily realiza seu ato final de redenção ao sacrificar a própria vida para estabilizar a reversão genética na cidade, morrendo nos braços dele.
* **Resolução:** A mutação extrema recua, deixando John diante do luto real — obrigado a escolher entre afundar no Letes do álcool ou aceitar o autoperdão.

---

## 6. Matriz de Consequências e Finais

| Eixo de Decisão / Estado | Final A — *Despertar do Letes* (Autoperdão) | Final B — *Lobo na Gruta* (Paranoia / Colapso) | Final C — *Semente de Prosérpina* (Simbiose *Ma*) |
| :--- | :--- | :--- | :--- |
| **Sanidade & Álcool (*Letes*)** | Estável (`Sanidade ≥ 50%`); evita abuso de uísque e usa `Tônico de Lúcido Despertar`. | Colapso (`< 30%`); abusa do uísque (*Anti-Phármakon*) e age sob skills contaminadas. | Moderada; tolera exposição controlada ao *phármakon* e respeita a filosofia simbiótica de Henry Oakes. |
| **Dedução & `Soro Reverso`** | **Validação Epistêmica completa:** cruza carta, logs da cooperativa, rede hídrica e `Omissão da Capital`. | Acusa alvos errados, perde provas vocais/telefônicas ou falha na dosagem do `Soro Reverso`. | Prioriza estabilização de sobreviventes (`Antídoto Estabilizador`) e equilíbrio biológico da serra. |
| **Desfecho com Emily & Cidade** | Sacrifício consciente de Emily com reversão eficaz; John aceita o luto e deixa Ashpine sem fugir de si. | Reação falha parcialmente; quarentena armada fecha a estrada e John permanece preso à culpa e alucinações. | Reversão parcial: Ashpine estabiliza em um limiar *Ma* habitável entre floresta fúngica e cidade reconstruída. |
