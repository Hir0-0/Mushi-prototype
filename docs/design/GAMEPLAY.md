# GAMEPLAY.md — Sistemas Integrados & Costura Mecânica — MUSHI

> **Documento-alvo:** `docs/design/GAMEPLAY.md`
> **Versão:** 1.0 Oficial (sem duplicar o catálogo de itens/receitas de `ITEMS_AND_SYNTHESIS.md`; combate livre 1ª pessoa sem grid; Equipamentos + *Phármakon* substituindo deck; Carapaça/Exposição substituindo elemental)

---

## 1. Loop Principal & Filosofia *Phármakon* / *Ma*

```
Explorar (1ª pessoa / Metroidvania)
  → Investigar (12 Skills + Pistas + Dedução Manual)
  → Coletar / Extrair Espécimes (campo ou contenção em combate)
  → Enfrentar Infectados (1vN por AP + Stamina + Mira FPS em Pontos Fracos)
  → Retornar ao Hub (Bar / Motel / Mercearia / Posto Médico)
  → Descansar (avança Dia↔Noite) + Sintetizar Phármakon (bancada)
  → Evoluir Skills / Abrir Gating → Repetir enquanto distritos se corrompem
```

### Lei da Ambivalência (*Phármakon* + *Ma*)
Em *MUSHI*, não existe consumível "gratuito" nem botão genérico de cura. Todo recurso biológico e psicológico obedece ao conceito grego de ***phármakon*** (remédio e veneno ao mesmo tempo) e ao ***Ma*** (terceiro excluído):
* **Escassez competitiva (Medéia):** Os mesmos espécimes raros (`Flora Noturna`, `Resina de Colmeia`) servem para **salvar NPCs**, **estabilizar sanidade** ou **dissolver carapaças em combate**.
* **Rebote obrigatório:** Todo *phármakon* cobra um custo real (rebote de AP, nuvem tóxica, degradação de filtro ou exigência de validação epistêmica no quadro de dedução).
* **Álcool como *Anti-Phármakon* (Rio Letes):** Alivia tremor na mira FPS e pânico imediato, mas **apaga 1 a 2 conexões recentes** no quadro de dedução manual e empurra o arco para o **Final B**.

---

## 2. Limiares Universais de Sanidade

Todos os sistemas do jogo (diálogos, 12 skills, mira FPS, extração e áudio/visual) obedecem a **dois limiares fixos**:

| Faixa de Sanidade | Estado | Efeitos Sistêmicos Unificados |
| :--- | :--- | :--- |
| **`≥ 50%`** | **Lúcido** | 12 skills confiáveis; mira FPS estável; extração de espécimes em taxa normal; áudio limpo. |
| **`30% – 49%`** | **Contaminado (*Actéon*)** | Skills passam a **mentir/superdiagnosticar** (tipografia tremida na UI); saturação cromática cria falsos destaques; tremor fino na mira FPS; risco elevado de quebra de agulha na extração; zumbido de asas no áudio. |
| **`< 30%`** | **Colapso** | Penalidade de **-1 AP** por turno em combate; alucinações visuais/auditivas severas; eventos críticos no Bar/Motel; alto risco de conclusões falsas. |

---

## 3. Sistema A — Coleta e Extração de Campo (Substitui "Pesca")

A coleta divide-se entre **colheita ambiental silenciosa** (regida pelo ciclo Dia/Noite e estado do distrito) e **extração ativa em combate** (tensa, integrada ao posicionamento livre 1ª pessoa e ao risco de sanidade).

### 3.1 Quatro Tipos de Foco Biológico
1. **Nódulos Dormentes (Superfície):** Coleta direta com frasco (`Esporo Pálido`, `Água Turva`). Baixo risco (`-3` a `-5` Sanidade sem filtro).
2. **Flora Noturna de Medéia (Encosta):** Só abre pétalas em **Noite / Corrompida**. Exige aproximação com lanterna filtrada ou apagada (luz forte retrai a planta ou alerta patrulhas).
3. **Fiação e Casulos de Aracne (Central Telefônica):** Corte cirúrgico em cabos miceliais. Emite vibração acústica que atrai infectados no distrito (mitigável por `Passo de Sombra`).
4. **Hospedeiros & Carcaças de Aristeu (Apiários / Vale):** Espécimes puros (`Resina de Colmeia Alterada`, `Icor Quitinoso`) exigem **extração ativa** em combate 1vN antes da morte do alvo.

### 3.2 Loop de Extração Ativa (Combate 1vN)
1. **Leitura (`1 AP` — Lanterna):** Focar a lanterna revela olhos compostos e a glândula/colmeia dorsal do alvo.
2. **Exposição sem matar (Mira FPS / Contundente):** Em vez de abater com dano bruto (que rompe a membrana e destrói o espécime), o jogador quebra a postura com a `Barra de Ferro` ou acerta a junta com precisão para expor a glândula.
3. **Contenção:** Deixar o hospedeiro **Atordoado** ou isolado com `Isca de Ressonância`.
4. **Extração (`2 AP` + Stamina, em curto alcance):** Aproximar-se fisicamente do alvo e aplicar o `Kit de Extração`:
   * **Sucesso (`Sanidade ≥ 50%` ou teste de `Mão Cirúrgica`):** Extrai espécime de **Pureza Alta** (rende 2 doses na síntese).
   * **Falha por tremor (`Sanidade < 50%`):** Agulha rompe parcialmente (`-12 Sanidade` + aumento imediato da contaminação sensorial).

---

## 4. Sistema B — Síntese de Reagentes e Antídotos (Substitui "Culinária")

Realizada em duas bancadas físicas: **Bancada Improvisada dos Fundos do Bar** (filtros, tônicos, estabilizadores básicos) e **Bancada Química da Hesperia** (corrosivos avançados e `Soro Reverso`).

### 4.1 As 4 Classes de *Phármakon*
*(Receitas exatas, ingredientes e insumos cotidianos da Mercearia/Posto Médico estão catalogados em `ITEMS_AND_SYNTHESIS.md`.)*
1. **Classe I — Néctar / Vigor (Estabilizadores):** Recuperam Sanidade e silenciam paranoia sem apagar memórias (`Tônico de Lúcido Despertar`) ou estabilizam NPCs no Estágio 1→2 (`Antídoto Estabilizador`). **Custo:** rebote de `-1 AP` no primeiro turno se entrar em combate imediato + consumo de `Flora Noturna` finita.
2. **Classe II — Moli / Limiar (Filtros & Contenção):** `Filtro Respiratório ("Ramo de Ouro")` (gating de miasma) e `Isca de Ressonância` (quebra enxame por 2 turnos). **Custo:** filtro degrada com golpes/tempo no subsolo; isca em área aberta à noite atrai patrulhas distantes.
3. **Classe III — Sangue de Nesso / Icor (Corrosivos):** `Soro Corrosivo de Quitina` dissolve armadura quitinosa e abre crítico na mira FPS. **Custo:** nuvem ácida residual na zona de impacto e redução de visibilidade por 1 turno.
4. **Classe IV — Caldeirão de Medéia (Clímax):** `Soro Reverso (Protótipo)`. **Custo:** exige **validação epistêmica** no quadro de dedução; sem as 3 provas cruzadas, sai instável.

---

## 5. Sistema C — As 12 Skills Mentais Contaminadas

Substituem os nomes genéricos iniciais do `GDD.md` por 12 vozes ancoradas no universo fúngico-entomológico, mantendo a estrutura de **4 pilares × 3 skills** já implementada em `systems/investigation/`.

### 5.1 Pilar I — INTELECTO (*O Cálculo na Ruína*)

| # | Skill | Cena de Crime / Investigação | Combate / Extração | Distorção em Sanidade `< 50%` (*Actéon*) |
| :--- | :--- | :--- | :--- | :--- |
| **1** | **Rastro de Micélio** | Liga manchas de esporos, drenagem de poços e logística da Hesperia. | Identifica o nódulo coordenador do enxame para abater primeiro. | **Conspiração circular:** transforma coincidências banais em armadilhas de Emily. |
| **2** | **Taxonomia da Praga** | Diagnostica estágios de metamorfose (0–4) e diferencia asfixia de assimilação. | Revela qual glândula guarda `Resina`/`Icor` e se a quitina exige corrosivo. | **Patologização extrema:** lê tosse ou pânico de humanos saudáveis como mutação irreversível. |
| **3** | **Memória de Cinza** | Reconstrói o último gesto humano antes da fuga (fitas, cadeiras, trancas). | Antecipa a rotina residual do Povo Inseto no cenário para emboscada. | **Contaminação mnésica:** mistura a cena com flashes do caso da capital e gera *déjà vu* falso. |

### 5.2 Pilar II — PSIQUE (*O Espelho da Culpa*)

| # | Skill | Cena de Crime / Investigação | Combate / Extração | Distorção em Sanidade `< 50%` (*Actéon*) |
| :--- | :--- | :--- | :--- | :--- |
| **4** | **Faro de Matilha** | Lê sinais fisiológicos ocultos em testemunhas (suor químico, pupilas, mangas longas). | Antecipa bote ou jato de esporos, ampliando janela de recuo. | **Inversão predatória:** traduz pavor legítimo (ex.: Martha) em hostilidade armada. |
| **5** | **Zumbido de Colmeia** | Capta subtextos afetivos, alertas na frequência AM e atração noturna dos esporos. | Detecta enxames atrás de portas e amplia alcance da `Isca de Ressonância`. | **Sedução da colmeia:** romantiza a entrega ao fungo e alimenta ciúme contra Daniel. |
| **6** | **Voz de Distintivo** | Enxerga abusos de autoridade, ofícios forjados e brechas na postura do Xerife. | Mantém compostura em 1vN, reduzindo tremor sob cerco numérico. | **Fúria de comando:** reativa o trauma da capital e incita coerção sem provas. |

### 5.3 Pilar III — FÍSICO (*A Carne no Limiar*)

| # | Skill | Cena de Crime / Investigação | Combate / Extração | Distorção em Sanidade `< 50%` (*Actéon*) |
| :--- | :--- | :--- | :--- | :--- |
| **7** | **Fôlego de Subsolo** | Mede densidade de gases mefíticos e tempo seguro de busca em porões/poços. | Reduz dano de miasma e custo de Stamina durante extração em curto alcance. | **Negação somática:** oculta a saturação real do `Filtro Respiratório`. |
| **8** | **Couraça e Osso** | Lê força bruta, arrombamentos e densidade de quitina raspada em paredes. | Aumenta impacto contundente da `Barra de Ferro` para quebrar postura. | **Brutalidade cega:** subestima ferimentos e empurra para troca frontal contra enxame. |
| **9** | **Sede Química** | Identifica álcool, solventes, ácidos e traços de *phármakon* em bancadas e copos. | Suaviza rebote fisiológico de tônicos e antídotos. | **Sussurro do uísque:** confunde intoxicação fúngica com abstinência, tentando o jogador ao efeito *Letes*. |

### 5.4 Pilar IV — MOTOR (*O Gesto e a Retícula*)

| # | Skill | Cena de Crime / Investigação | Combate / Extração | Distorção em Sanidade `< 50%` (*Actéon*) |
| :--- | :--- | :--- | :--- | :--- |
| **10** | **Reflexo de Lanterna** | Capta micro-reflexos no escuro: olhos compostos, tinta fresca, esporos em maçanetas. | Focar lanterna (`1 AP`) marca pontos fracos e anula penalidade de escuridão. | **Saturação cromática:** destaca sucata banal com o mesmo brilho de pistas-chave. |
| **11** | **Mão Cirúrgica** | Avalia precisão em cortes de cabos, seringas, selos e trancas analógicas. | Estabiliza a retícula da mira FPS e garante **Pureza Alta** na extração. | **Gatilho nervoso:** injeta tremor fino e impulso de atirar antes de confirmar o alvo. |
| **12** | **Passo de Sombra** | Lê linhas de visão, rotas de fuga e tensão de fios miceliais em postes/corredores. | Reduz custo de Stamina em recuo/evasão e evita disparar vibrações de *Aracne*. | **Vertigem de labirinto:** distorce percepção espacial nas zonas procedurais *Corrompida*. |

---

## 6. Sistema D — Quadro de Dedução Manual (Sem Auto-Solve)

Painel físico analógico (papel, alfinetes e barbante) onde o jogador cruza manualmente **Provas Físicas**, **Evidências Químicas** e **Hipóteses das 12 Skills**:
* **Conexão Válida:** Libera opções de **Camada 2 (Pressão)** em diálogos, revela atalhos e destrava a formulação estável de compostos avançados (`Soro Reverso`).
* **Conexão Enviesada (aceitar hipótese contaminada sem prova):** Gera conclusão falsa com consequência real na teia de NPCs ou falha de dosagem no Ato 3.
* **Efeito Letes:** Beber álcool solta os barbantes de 1–2 conexões recentes, exigindo reler provas físicas para reconstruir a dedução.

---

## 7. Sistema E — Combate Tático 1vN (Sem Grid, 1ª Pessoa, AP + Stamina + Mira FPS)

> **Decisão de alinhamento (Ciclo 2 + Issue `#6`):** O combate acontece no **espaço 3D contínuo em 1ª pessoa** (sem grid de células). A antiga ideia de "deck de cartas + fraqueza elemental genérica" é substituída por **Ações de Equipamento + Compostos *Phármakon*** e pelo sistema de **Carapaça & Exposição Anatômica**.

### 7.1 Recursos do Combate (Alinhados ao `GameHUD`)
* **HP:** Integridade física de John (recuperada via Posto Médico / bandagens / descanso).
* **AP (Pool base: 4 AP/turno):** Economia de decisões táticas por turno (cai para `3 AP` sob rebote de tônico ou em `Sanidade < 30%`).
* **Stamina:** Combustível físico para **movimento/reposicionamento em 1ª pessoa** durante o turno, golpes contundentes (`Barra de Ferro`), evasão em terreno fúngico e contenção física durante a extração. Recarrega parcialmente a cada turno e totalmente ao descansar.
* **Sanidade:** Rege clareza das skills, estabilidade da mira FPS e risco de colapso (`50%` / `30%`).

### 7.2 Barra de Ações (Substitui o Deck Genérico)
Em vez de comprar cartas aleatórias, o jogador aciona sua **barra tática de Equipamentos + *Phármakon* preparados no inventário**:

| Ação | Custo | Efeito & Posicionamento (Sem Grid) |
| :--- | :--- | :--- |
| **Reposicionar / Recuar (1ª Pessoa)** | **Stamina** (e `1 AP` se atravessar teia/terreno *Sandô*) | Movimento livre controlado na sala 3D para ganhar distância de tiro ou alcançar curto alcance de extração. |
| **Focar Lanterna Analógica** | **1 AP** | **Foto-exposição:** revela olhos compostos no escuro e marca pontos fracos/glândulas (`Reflexo de Lanterna`). |
| **Golpe Contundente (`Barra de Ferro`)** | **2 AP + Stamina** | **Contundente (curto alcance):** quebra postura e **atordoa** alvos sem carapaça pesada ou já corroídos (`Couraça e Osso`). |
| **Disparo Preciso (`Revólver .38`)** | **2 AP** | **Balístico (Mira FPS):** entra em mira de precisão sem *vertex jitter*; dano crítico em pontos expostos; munição escassa e ruído alerta inimigos à noite. |
| **Aplicar / Arremessar *Phármakon*** | **1 AP** | Usa composto preparado no inventário (`Soro Corrosivo`, `Isca de Ressonância`, `Tônico`). |
| **Extração de Espécime (`Kit`)** | **2 AP + Stamina** | Requer **curto alcance** e alvo **Atordoado/Imobilizado**; extrai `Resina`/`Icor` sem romper a membrana (`Mão Cirúrgica`). |
| **Recarregar / Firmar Fôlego** | **1 AP** | Recarrega o tambor do `.38` ou anula o tremor da mira FPS em `Sanidade < 50%` para o próximo tiro. |

### 7.3 Sistema de Carapaça e Exposição (Substitui Elemental Genérico)

| Tipo de Interação | Fonte | Resposta Anatômica do Alvo |
| :--- | :--- | :--- |
| **Balístico** | `Revólver .38` | `-60%` de dano contra **Placas Quitinosas Fechadas**; dano crítico alto em **Olhos Compostos** (cega/atordoa 1 turno) ou tecido exposto. |
| **Contundente** | `Barra de Ferro` | Alto dano de postura em **Carapaça Leve / Corroída**; atordoa sem destruir glândulas de extração. |
| **Corrosivo** | `Soro Corrosivo de Quitina` | Dissolve **Placas Quitinosas Pesadas**, convertendo-as em zona vulnerável a balístico e contundente. |
| **Ressonância** | `Isca de Ressonância` | Quebra **Coordenação de Enxame** (*Mirmidões*) por 2 turnos e interrompe preparo de teia (*Tecelã*). |
| **Foto-exposição** | `Lanterna Analógica` | Expõe **Olhos Compostos** e **Glândulas Dorsais** no escuro e na neblina espessa. |

### 7.4 Arquétipos Inimigos (1vN)
1. **Operário / Morador Mutante (*Mirmidões*):** Atua em grupos de 2–4 com bônus de cerco quando múltiplos avançam juntos; vulnerável a `Isca de Ressonância` ou eliminação do nódulo coordenador (`Rastro de Micélio`).
2. **Tecelã da Rede (*Aracne*):** Suspensa em altura; prende o chão com filamentos miceliais (dobra custo de Stamina/AP de movimento) e só expõe o **ponto fraco abdominal** no turno em que prepara a teia.
3. **Hospedeiro de Enxame (*Aristeu & Proteu*):** Sub-boss do Vale; alterna posturas (*Carapaça Fechada* → *Nuvem de Esporos* → *Investida*). Matar por dano bruto destrói a `Resina Pura`; exige atordoamento na transição.
4. **Vigia do Subsolo (*Hesperia / Averno*):** Patrulha corredores estreitos das zonas procedurais; disparos de `.38` atraem reforços de salas adjacentes, incentivando `Barra de Ferro`, corrosivo ou evasão.
