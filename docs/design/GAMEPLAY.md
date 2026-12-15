# GAMEPLAY.md (v4 — Canon Final: Combate Tempo Real *Sulfur* & Sistemas Integrados) — MUSHI

> **Documento-alvo:** `docs/design/GAMEPLAY.md`
> **Versão:** 4.0 Oficial (alinhada a `CANON_MASTER.md` — Rodadas 1–6; substitui combate por turnos/AP por **combate em tempo real estilo *Sulfur***; preserva os 12 IDs canônicos de skills e os limiares `50% / 30%` de `SanityRules`).

---

## 1. Arquitetura Geral dos Sistemas (*Immersive Sim* Greco-Noir)

*MUSHI* combina investigação estilo *Disco Elysium*, progressão comunitária de *immersive sim*, alquimia ambivalente (*phármakon*) e **combate em tempo real em primeira pessoa estilo *Sulfur*** (substituindo integralmente o antigo sistema de turnos e Pontos de Ação/AP).

```
[EXPLORAÇÃO TEMPO REAL + TEMPO HÍBRIDO] ──► (Minigames Comunitários + Coleta de Campo)
        │                                                │
        ▼ (PTSD 15→0 / Miasma / Hiperoxigenação)         ▼
[12 SKILLS ESTILO DISCO ELYSIUM]                 [BANCADA DE PHÁRMAKON (MOTEL/LAB)]
   (Passivas + Testes Ativos)                       (Cura + Veneno / Rebote)
        │                                                │
        ▼                                                ▼
[QUADRO DE DEDUÇÃO MANUAL] ◄──────────────► [COMBATE TEMPO REAL ESTILO SULFUR]
        │                                    (Mira FPS, Esquiva, Recarga, Extração)
        ▼
[CONFIANÇA DOS MORADORES & 4 FINAIS DO ATO 3]
```

---

## 2. Fluxo do Tempo Híbrido & Pressão do Ciclo Clínico de 3 Dias

O tempo em Ashpine rege o ciclo **Dia/Noite**, a disponibilidade de NPCs, o florescimento de espécimes noturnos e a progressão clínica da infecção (**Dia 1 → Dia 2 → Dia 3 → Casulo de 5–10h**):
1. **Tempo Real Contínuo na Exploração:** Enquanto John circula por ruas, floresta, minas ou pátios, o relógio analógico avança continuamente em tempo real.
2. **Pausa Investigativa (Proteção Anti-Frustração *Disco Elysium*):** O relógio em tempo real **pausa** durante leitura de documentos, diálogos ativos e manipulação do **Quadro de Dedução Manual**, garantindo calma para pensar.
3. **Saltos por Deslocamento e Ações Maiores:** O tempo avança em blocos maiores ao **trocar de mapa/região**, **entrar em estabelecimentos** e **concluir interações longas ou minigames de *crafting*** — além do **descanso voluntário** no Motel (*Hub* Principal) ou Bar.
4. **Efeito Estratégico:** O jogador não pode estar nos 20 locais ao mesmo tempo — escolher ajudar um morador ou extrair flora à noite consome janela real do ciclo de 3 dias da cidade.

---

## 3. Comunidade, Confiança & Minigames de Coleta/*Crafting* (*Immersive Sim*)

A progressão social em Ashpine não se resume a escolher linhas de diálogo:
* **Laços por Ação Prática:** John constrói confiança entregando suprimentos, reparando equipamentos analógicos e executando **minigames táteis de coleta e *crafting*** (ex.: preparar filtros de carvão para o Motel/Bar, consertar linhas de rádio, coletar ervas/pescado limpo no curso d'água, calibrar tônicos no Posto Médico).
* **Recompensa Sistêmica:** Ajudar moradores desbloqueia **novas regiões do mapa** (chaves, atalhos, códigos), **provas físicas**, **receitas** e impede que personagens cruzem o Estágio 3 antes da hora.
* **Risco do Final 4 (*Cinzas sem Testemunha*):** Ignorar os minigames e pedidos da comunidade zera a rede de apoio e condena Ashpine ao colapso total antes do Ato 3.

---

## 4. Limiares Universais de Sanidade, PTSD (`15→0`) & *Phármakon*

Preservando os limiares universais já codificados em `SanityRules` (`50% / 30%`), agora integrados ao PTSD e à hiperoxigenação:

| Faixa de Sanidade | Estado | Efeitos Sistêmicos Unificados |
| :--- | :--- | :--- |
| **`≥ 50%`** | **Lúcido** | 12 skills confiáveis; mira FPS firme; extração estável; áudio limpo. |
| **`30% – 49%`** | **Contaminado (*Actéon*)** | Skills passam a **mentir/superdiagnosticar** (tipografia tremida); saturação cromática cria falsos destaques; tremor na mira FPS; risco elevado na extração; zumbido de asas no áudio. |
| **`< 30%`** | **Colapso / Crise PTSD** | Tremor severo, velocidade de recarga reduzida, alucinações visuais/auditivas e vinheta cardíaca pulsante; exige **Contagem `15→0`**, `Tônico de Lúcido Despertar` ou **Uísque (*Letes*)**. |

### 4.1 Manejo de PTSD: Contagem Regressiva `15→0` vs. Álcool (*Anti-Phármakon / Letes*)
* **Contagem Regressiva `15→0` (Ação Lúcida):** Em crises de PTSD/baixa Sanidade, John pode segurar/acionar a técnica da terapeuta por alguns segundos em tempo real (exigindo cobertura segura; o áudio recua em *yohaku*). Estabiliza o foco e a mira **sem apagar nenhuma pista do quadro**.
* **Uísque (*Anti-Phármakon / Rio Letes*):** Ação instantânea (**+15 Estabilidade Temporária** na mira FPS), mas **apaga 1 a 2 conexões recentes no quadro de dedução** e empurra o arco para o colapso.

### 4.2 Coleta, Extração em Tempo Real & As 4 Classes de *Phármakon*
*(Catálogo de ingredientes e receitas em `ITEMS_AND_SYNTHESIS.md`.)*
* **Coleta Ambiental:** Nódulos dormentes (`Esporo Pálido`, `Água Turva`), `Flora Bioluminescente Noturna` (apenas à Noite Corrompida, exigindo lanterna apagada/filtrada) e `Filamento Micelial` (corte cirúrgico em minigame silencioso).
* **Extração Ativa em Tempo Real (*Aristeu e Proteu*):** Em vez de abater o infectado em dano bruto (o que rompe a glândula), John precisa **atordoar / causar *stagger*** em tempo real (tiro não-letal nos olhos compostos ou golpe contundente) e **segurar a interação** com o `Kit de Extração` junto ao alvo sob ameaça real de outros inimigos.
* **4 Classes de *Phármakon*:** **I. Néctar/Vigor** (`Tônico`, `Antídoto` — rebote temporário na velocidade de movimento/recarga); **II. Moli/Limiar** (`Filtro "Ramo de Ouro"` contra hiperoxigenação/miasma e `Isca de Ressonância`); **III. Sangue de Nesso** (`Soro Corrosivo` arremessável em tempo real — dissolve hexoplacas com nuvem ácida residual); **IV. Caldeirão de Medéia** (`Soro Reverso` — exige validação epistêmica no quadro).

---

## 5. As 12 Skills Mentais Estilo *Disco Elysium* (*Passivas + Testes Ativos*)

Mantêm os **12 IDs canônicos** já implementados em `systems/investigation/mental_skills.gd`, operando por **Checagens Passivas** (comentários automáticos) e **Testes Ativos** (rolagem/custo explícito em diálogos e cenas):

| Pilar | Skill (ID Canônico) | Cena de Crime / Diálogo | Combate Tempo Real / Extração | Distorção em Sanidade `< 50%` (*Actéon*) |
| :--- | :--- | :--- | :--- | :--- |
| **Intelecto** | **1. Rastro de Micélio** (`mycelium_trail`) | Liga esporos em papéis, drenagem dos poços e entregas da Hesperia. | Destaca o nódulo coordenador do enxame em tempo real. | Fabrica conspirações circulares contra John. |
| **Intelecto** | **2. Taxonomia da Praga** (`plague_taxonomy`) | Diagnostica estágio clínico (Dia 1–3 + casulo) e causa da mutação. | Indica glândula de extração e necessidade de `Soro Corrosivo`. | Classifica moradores com febre (Dia 1) como perdidos. |
| **Intelecto** | **3. Memória de Cinza** (`ash_memory`) | Reconstrói o último gesto humano (cadeiras, fitas, sapatos). | Antecipa rotas residuais de insetoides no cenário. | Mistura Ashpine com flashes do caso da menina de 9 anos. |
| **Psique** | **4. Faro de Matilha** (`pack_scent`) | Lê pupilas dilatadas, suor químico, hidrofobia e mentiras. | Antecipa *tells* de bote ou jato de esporos antes do ataque. | Converte medo legítimo de testemunhas em hostilidade. |
| **Psique** | **5. Zumbido de Colmeia** (`hive_hum`) | Capta atração química noturna, frequência AM e subtextos afetivos. | Detecta enxames atrás de portas e amplia alcance da `Isca`. | Romantiza a entrega à colmeia e à Rainha Emily. |
| **Psique** | **6. Voz de Distintivo** (`badge_voice`) | Identifica acobertamento policial e pressão corporativa. | Reduz tremor sob cerco numérico em combate. | Reativa a fúria do afastamento policial; fecha *hubs*. |
| **Físico** | **7. Fôlego de Subsolo** (`subsoil_breath`) | Mede hiperoxigenação e densidade de gases mefíticos. | Aumenta tolerância próxima a hospedeiros durante extração. | Oculta saturação real do `Filtro Respiratório`. |
| **Físico** | **8. Couraça e Osso** (`carapace_and_bone`) | Lê arrombamentos, força bruta e marcas de exoesqueleto. | Aumenta impacto contundente e quebra de hexoplacas corpo a corpo. | Incentiva trocas frontais suicidas contra enxames. |
| **Físico** | **9. Sede Química** (`chemical_thirst`) | Detecta álcool, solventes e resíduos de *phármakon*. | Suaviza rebote de movimento/recarga ao usar tônicos. | Sussurra que uísque "firma a mão" (dispara efeito *Letes*). |
| **Motor** | **10. Reflexo de Lanterna** (`lantern_reflex`) | Capta olhos compostos, tinta fresca e marcas na neblina. | Iluminar com lanterna destaca pontos fracos anatômicos em FPS. | **Saturação cromática:** destaca lixo banal como pista. |
| **Motor** | **11. Mão Cirúrgica** (`surgical_hand`) | Analisa cortes, selos violados e seringas. | Estabiliza retícula FPS e garante extração **Pureza Alta**. | Tremor fino e gatilho nervoso contra vultos na névoa. |
| **Motor** | **12. Passo de Sombra** (`shadow_step`) | Lê linhas de visão, rotas de fuga e tensão de teias. | Reduz ruído de passos, melhora esquiva e evita vibrar cabos. | Vertigem de labirinto infinito no estado *Corrompida*. |

---

## 6. Quadro de Dedução Manual (Sem Auto-Solve)

* Painel físico analógico (no quarto do **Motel** e no **Caderno do Detetive** — alfinetes, polaroids, recortes e barbante).
* Cruza **Provas Físicas**, **Evidências Químicas** e **Hipóteses das 12 Skills**.
* Aceitar hipóteses paranoicas sem prova física gera **Conclusões Falsas** que pioram o destino de NPCs; o álcool (*Letes*) apaga 1–2 conexões recentes.

---

## 7. Combate em Tempo Real estilo *Sulfur* (Sem Turnos / Sem AP)

> **Decisão Canônica (Substitui Turnos/AP):** O combate abandona turnos e Pontos de Ação em favor de **ação tática visceral em primeira pessoa e tempo real**, inspirada em ***Sulfur***, preservando **Stamina** para corrida/esquiva/corpo a corpo e o sistema de **Carapaça & Exposição Anatômica** (`Balístico`, `Contundente`, `Corrosivo`, `Ressonância`, `Foto-exposição`).

### 7.1 Pilares do Combate em Tempo Real
1. **Movimentação Livre, Esquiva & Posicionamento (consumindo Stamina):** Corrida, *dash*/esquiva lateral (*strafe*) e uso de cobertura física (trator, *nurse logs*, pilares). Terrenos tomados por micélio ou teias de *Aracne* aplicam lentidão física (mitigada por `Passo de Sombra`).
2. **Tiroteio Visceral com Armas Analógicas + Recarga Manual:** `Revólver .38`, `Espingarda Local` ou `Barra de Ferro` em corpo a corpo. Munição escassa anos 1980 e **recarga manual em tempo real** sob pressão (obrigando a recuar ou usar cobertura).
3. **Pontos Fracos Anatômicos & *Body Horror* / *Gore* Localizado:**
   * **Hexoplacas (Tórax/Ombros):** Desviam ou reduzem dano balístico comum; exigem `Soro Corrosivo` ou golpe contundente pesado para rachar.
   * **Olhos Compostos (Cabeça):** Acerto preciso causa *stagger*/cegueira momentânea e *gore* localizado.
   * **Glândula / Casulo Dorsal:** Alvo não-letal para expor e executar **Extração em Tempo Real** segurando a interação junto ao inimigo atordoado.
4. **Uso Rápido de *Phármakon* & Furtividade (*Immersive Sim*):**
   * Arremessar `Isca de Ressonância` ou `Soro Corrosivo` ocorre em tempo real sem pausar o mundo.
   * Disparos atraem outras unidades da casta na região; o jogador pode evitar grande parte dos encontros com furtividade (lanterna apagada, `Passo de Sombra`) ou diálogo — reservando munição para os **combates obrigatórios** (como o **infectado Estágio 3** do fim do Ato 1, a Tecelã na rede telefônica e os guardiões da Colmeia).
