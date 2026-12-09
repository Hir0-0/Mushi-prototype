# CYCLE5_PACING_AND_L10N.md — Playtest Mental do Ato 1 & Catálogo Base de Localização (#7) — MUSHI

> **Documento-alvo:** `docs/design/CYCLE5_PACING_AND_L10N.md`
> **Destinatário técnico:** PO & Engenheiro para o **Ciclo 5 (Issue `#7` — Estados do Mundo & Localização Híbrida)**
> **Função:**
> 1. Validar no papel quantas ações disparam `Dia → Noite` no Ato 1 sem gerar frustração nem pressa artificial.
> 2. Definir a arquitetura de chaves e o catálogo mínimo de strings-base (`pt-BR` canônico + `en` pivô + notas para `fr`, `jp`, `es`) para CSV (UI) e JSON (Diálogos/Pistas).

---

## 1. Protótipo em Papel — Playtest Mental do Relógio do Ciclo 5

### 1.1 Calibração Travada das Regras de Tempo (Resultado da Simulação)

Testando o fluxo real do Ato 1, identificamos uma armadilha clássica: **se entrar e sair de interiores do mesmo Hub (Bar, Motel, Mercearia, Posto Médico) gastasse tempo, o jogador perderia 1 dia inteiro antes mesmo de sair da Rua Principal**.

Por isso, a regra oficial calibrada para o **Relógio de 4 Blocos** (`MORNING` → `AFTERNOON` → `DUSK` → `LATE_NIGHT`) é:

| Evento / Ação | Avanço de Blocos | Justificativa de Design |
| :--- | :---: | :--- |
| Mover-se entre interiores do **mesmo distrito** (Bar, Motel, Mercearia, Posto, Rua), ler pistas, usar Quadro de Dedução ou dialogar | **`0 blocos`** | Investigação estilo *Disco Elysium* exige calma para ler, interrogar e deduzir sem relógio correndo nas costas. |
| **Transição entre distritos distintos** (ex.: Distrito 1 → Distrito 2 ou 2 → 1) | **`+1 bloco`** | Dá peso físico à geografia da serra sob neblina. |
| **Resolução de combate completo (1vN)** | **`+1 bloco`** | Traduz o desgaste físico e a atenção atraída pelo confronto. |
| **Sessão de bancada de síntese (*Phármakon*)** | **`+1 bloco` por sessão** | Permite preparar 1 ou 2 compostos na mesma visita à bancada sem punir quem sintetiza em lote. |
| **Exploração de ala procedural (`systems/roguelike/`)** | **`+1 bloco`** | Alinha o custo das zonas mutáveis do Ciclo 4 ao relógio da cidade. |
| **Descanso Voluntário (Bar ou *Pinecrest Motel*)** | **Pula p/ próxima troca de período** (`Dia → DUSK` ou `Noite → MORNING`) | Dá controle total ao jogador: quer caçar `Flora Noturna`? Descansa até `DUSK`. Quer ir à Mercearia/Apicultor? Descansa até `MORNING`. |

### 1.2 Regra de Pressão & Aviso de Corrupção por Distrito
* Cada distrito possui estado: **`NORMAL`** → **`WARNING`** (alerta de 1 ciclo anunciado por **Nora Bell na Rádio AM**) → **`CORROMPIDA`**.
* **Trava anti-frustração no Ato 1:** Nenhum distrito vira `CORROMPIDA` sem antes passar 1 turno de noite em `WARNING`. O Distrito 1 (Hub) permanece `NORMAL` durante todo o Ato 1 e só entra em `WARNING` no terço final do Ato 2.

---

### 1.3 Simulação Passo a Passo — Perfil A (Jogador Metódico / Investigativo)

| Passo | Ação do Jogador (Ato 1) | Bloco Atual | Período | Estado dos Distritos | Sensação do Jogador |
| :---: | :--- | :--- | :--- | :--- | :--- |
| 0 | Chegada em Ashpine (`ashpine_main_street`) | `DUSK` (Noite 1) | **NOITE** | Todos `NORMAL` | Atmosfera *Silent Hill* imediata; luz âmbar puxa para o Bar/Motel. |
| 1 | Explora Rua + entra no Bar (`0 blocos`), fala com Martha/Clara, sofre entrada do Xerife, pega `Molho de Chaves` e ouve Rádio AM | `DUSK` (Noite 1) | **NOITE** | Todos `NORMAL` | Zero pressa durante o primeiro interrogatório. |
| 2 | Dorme no *Pinecrest Motel* (pega `Livro de Hóspedes` + descanso voluntário) | `MORNING` (Dia 2) | **DIA** | Todos `NORMAL` | Acorda no Dia/Normal; comércio aberto! |
| 3 | Conversa no Hub (`0 blocos`): Roy (Ácido), Sam (Pano/Carvão/Pilhas), Ruth (Prontuários), Henry no Bar (técnica de extração) | `MORNING` (Dia 2) | **DIA** | Todos `NORMAL` | Cidade viva e crível; jogador se equipa de forma intencional. |
| 4 | Viaja para **Distrito 2 (`coop_archive_shed`)** (`+1 bloco`) | `AFTERNOON` (Dia 2) | **DIA** | Todos `NORMAL` | Galpão com luz fria nas janelas; faz o puzzle `84-07-TK` com calma (`0 blocos`), pega `Barra de Ferro`, `Kit de Extração` e `Fichas`. |
| 5 | Retorna ao **Distrito 1 (Hub)** (`+1 bloco`) | `DUSK` (Noite 2) | **NOITE** | `D2 = WARNING` | Anoitece exatamente na volta com as `Fichas`! Interroga Martha (libera Vale), liga para Cap. Miller (`Omissão da Capital`), pega `.38` no sedã, ouve aviso AM de Nora sobre `D2`. |
| 6 | Viaja para **Distrito 4 (`hillside_trail`)** (`+1 bloco`) | `LATE_NIGHT` (Noite 2) | **NOITE** | `D2 = CORROMPIDA`, `D4 = NORMAL` | Clímax do Ato 1 na madrugada: enfrenta 1º Operário Mutante (`+1 bloco`), chega na Barreira de Miasma → precisa sintetizar o `Filtro` (gancho direto para o Ato 2!). |

### 1.4 Simulação Passo a Passo — Perfil B (Jogador Afoito / Vai à Cooperativa na Noite 1)
* **Passo 1:** Sai do Bar com a chave na `DUSK` (Noite 1) e vai direto à Cooperativa (`+1 bloco` → `LATE_NIGHT` Noite 1). Explora o galpão no escuro com lanterna, resolve o puzzle e volta ao Hub (`+1 bloco` → `MORNING` Dia 2).
* **Resultado:** O jogador afoito **não trava nem perde o comércio do Dia 2** — ele apenas experimenta o galpão com mais tensão noturna e chega de manhã no Hub exatamente quando Sam, Ruth, Roy e Henry abrem as portas!
* **Veredito do Playtest Mental:** **4 blocos/dia + 0 blocos intra-distrito + descanso seletivo** funciona tanto para quem explora tudo devagar quanto para quem corre direto ao objetivo. Nenhuma frustração artificial.

---

## 2. Arquitetura de Localização Híbrida (`Issue #7`)

Alinhada ao `GDD.md` e `ROADMAP.md` (Ciclo 5): **5 idiomas** (`pt-BR`, `en`, `fr`, `jp`, `es`).

### 2.1 Divisão de Formatos
1. **CSV (`res://locales/ui_strings.csv` → Godot `TranslationServer`):**
   * Strings curtas e estruturais: HUD, menus, nomes das 12 skills, nomes dos 6 distritos, 4 salas-âncora, estados do mundo (`Dia/Noite`, `Normal/Corrompida`), equipamentos, carapaça/exposição e mensagens de feedback do sistema.
2. **JSON por idioma (`res://locales/<lang>/narrative.json`):**
   * Diálogos ramificados, boletins de Rádio AM, ligações de telefone, descrições de pistas, deduções e variantes de **Sanidade `< 50%` (*Actéon*)**.
   * **Formato de chave sugerido no JSON:**
     ```json
     {
       "dlg_helen_day_normal": "Quarto 4 é o único sem goteira no teto...",
       "dlg_helen_skill_lucid": "A assinatura dos dois auditores tem a mesma caligrafia...",
       "dlg_helen_skill_acteon": "Ela sabe exatamente para onde eles foram..."
     }
     ```
3. **Regra Fail-Closed de Fallback (para testes GUT):**
   * Ordem de resolução: `idioma_ativo` → `en` → `pt-BR` → `"[MISSING:" + key + "]"`.
   * Os testes GUT do Ciclo 5 devem verificar **100% de paridade de chaves** entre as 5 colunas do CSV e entre os 5 arquivos JSON.

### 2.2 Notas Culturais & de Tom para Tradução (`fr`, `jp`, `es`)
* **`pt-BR` (Fonte Canônica):** Registro noir seco, vocabulário analógico dos anos 1980 (sem gírias modernas de internet).
* **`en` (Pivô):** *Hardboiled* contido (sem paródia de filme policial dos anos 40); preservar `Ashpine`, `Hesperia Agrochemical`, `The Rusty Lantern`, `Pinecrest Motel`.
* **`jp` (Atenção especial ao conceito *Ma*):** Usar **`間`** apenas em termos conceituais/narrativos; John fala em registro masculino seco/cansado (`俺` / terminações diretas); Emily usa registro educado-clínico inquietante (`です/ます` frio).
* **`fr` / `es`:** Preservar o registro formal distante entre o Xerife e John (`vous` / `usted`), quebrado apenas sob tensão.

---

## 3. Catálogo de Chaves & Strings-Base (CSV — Vertical Slice / Ciclo 5)

| Chave CSV | `pt-BR` (Canônico) | `en` (Pivô) | Categoria |
| :--- | :--- | :--- | :--- |
| `UI_HUD_HP` | `HP` | `HP` | HUD |
| `UI_HUD_STAMINA` | `Stamina` | `Stamina` | HUD |
| `UI_HUD_SANITY` | `Sanidade` | `Sanity` | HUD |
| `UI_HUD_AP` | `AP` | `AP` | HUD |
| `UI_SANITY_LUCID` | `Lúcido` | `Lucid` | Sanidade |
| `UI_SANITY_CONTAMINATED` | `Contaminado (Actéon)` | `Contaminated (Actaeon)` | Sanidade |
| `UI_SANITY_COLLAPSE` | `Colapso` | `Collapse` | Sanidade |
| `UI_TIME_MORNING` | `Manhã` | `Morning` | Relógio Ciclo 5 |
| `UI_TIME_AFTERNOON` | `Tarde` | `Afternoon` | Relógio Ciclo 5 |
| `UI_TIME_DUSK` | `Anoitecer` | `Dusk` | Relógio Ciclo 5 |
| `UI_TIME_LATE_NIGHT` | `Madrugada` | `Late Night` | Relógio Ciclo 5 |
| `UI_PERIOD_DAY` | `Dia` | `Day` | Ciclo 5 |
| `UI_PERIOD_NIGHT` | `Noite` | `Night` | Ciclo 5 |
| `UI_DISTRICT_NORMAL` | `Normal` | `Normal` | Estado Distrito |
| `UI_DISTRICT_WARNING` | `Alerta (Rádio AM)` | `Warning (AM Radio)` | Estado Distrito |
| `UI_DISTRICT_CORRUPTED` | `Corrompida` | `Corrupted` | Estado Distrito |
| `UI_ACTION_REST_BAR` | `Descansar nos Fundos do Bar` | `Rest in Bar Backroom` | Hub |
| `UI_ACTION_REST_MOTEL` | `Descansar no Quarto 4 (Motel)` | `Rest in Room 4 (Motel)` | Hub |
| `UI_LANG_SELECT` | `Idioma` | `Language` | Localização |
| `DISTRICT_NAME_1` | `Rua Principal (Hub)` | `Main Street (Hub)` | Distritos |
| `DISTRICT_NAME_2` | `Cooperativa & Delegacia` | `Co-op & Precinct` | Distritos |
| `DISTRICT_NAME_3` | `Vale Agrícola & Poços` | `Agricultural Valley & Wells` | Distritos |
| `DISTRICT_NAME_4` | `Trilha da Encosta & Cemitério` | `Hillside Trail & Cemetery` | Distritos |
| `DISTRICT_NAME_5` | `Casa de Emily & Hesperia` | `Emily's House & Hesperia` | Distritos |
| `DISTRICT_NAME_6` | `Núcleo Subterrâneo (Cratera)` | `Subterranean Core (Crater)` | Distritos |
| `ROOM_NAME_MAIN_STREET` | `Rua Principal — Ashpine` | `Main Street — Ashpine` | Salas Ato 1 |
| `ROOM_NAME_BAR_LOCAL` | `Bar The Rusty Lantern` | `The Rusty Lantern Bar` | Salas Ato 1 |
| `ROOM_NAME_COOP_SHED` | `Galpão da Cooperativa` | `Co-op Archive Shed` | Salas Ato 1 |
| `ROOM_NAME_HILLSIDE_TRAIL` | `Trilha da Encosta` | `Hillside Trail` | Salas Ato 1 |
| `SKILL_CAT_INTELLECT` | `Intelecto` | `Intellect` | 12 Skills |
| `SKILL_CAT_PSYCHE` | `Psique` | `Psyche` | 12 Skills |
| `SKILL_CAT_PHYSIQUE` | `Físico` | `Physique` | 12 Skills |
| `SKILL_CAT_MOTORICS` | `Motor` | `Motorics` | 12 Skills |
| `SKILL_NAME_MYCELIUM_TRAIL` | `Rastro de Micélio` | `Mycelium Trail` | 12 Skills |
| `SKILL_NAME_PLAGUE_TAXONOMY` | `Taxonomia da Praga` | `Plague Taxonomy` | 12 Skills |
| `SKILL_NAME_ASH_MEMORY` | `Memória de Cinza` | `Ash Memory` | 12 Skills |
| `SKILL_NAME_PACK_SCENT` | `Faro de Matilha` | `Pack Scent` | 12 Skills |
| `SKILL_NAME_HIVE_HUM` | `Zumbido de Colmeia` | `Hive Hum` | 12 Skills |
| `SKILL_NAME_BADGE_VOICE` | `Voz de Distintivo` | `Badge Voice` | 12 Skills |
| `SKILL_NAME_SUBSOIL_BREATH` | `Fôlego de Subsolo` | `Subsoil Breath` | 12 Skills |
| `SKILL_NAME_CARAPACE_AND_BONE` | `Couraça e Osso` | `Carapace & Bone` | 12 Skills |
| `SKILL_NAME_CHEMICAL_THIRST` | `Sede Química` | `Chemical Thirst` | 12 Skills |
| `SKILL_NAME_LANTERN_REFLEX` | `Reflexo de Lanterna` | `Lantern Reflex` | 12 Skills |
| `SKILL_NAME_SURGICAL_HAND` | `Mão Cirúrgica` | `Surgical Hand` | 12 Skills |
| `SKILL_NAME_SHADOW_STEP` | `Passo de Sombra` | `Shadow Step` | 12 Skills |
| `COMBAT_EQUIP_REVOLVER` | `Revólver .38` | `.38 Revolver` | Combate |
| `COMBAT_EQUIP_FLASHLIGHT` | `Lanterna Analógica` | `Analog Flashlight` | Combate |
| `COMBAT_EQUIP_CROWBAR` | `Barra de Ferro` | `Iron Crowbar` | Combate |
| `COMBAT_EQUIP_EXTRACTION_KIT` | `Kit de Extração` | `Extraction Kit` | Combate |
| `COMBAT_EQUIP_STEADY_BREATH` | `Recarregar / Firmar Fôlego` | `Reload / Steady Breath` | Combate |
| `COMBAT_INTERACT_BALLISTIC` | `Balístico` | `Ballistic` | Combate |
| `COMBAT_INTERACT_BLUNT` | `Contundente` | `Blunt` | Combate |
| `COMBAT_INTERACT_CORROSIVE` | `Corrosivo` | `Corrosive` | Combate |
| `COMBAT_INTERACT_RESONANCE` | `Ressonância` | `Resonance` | Combate |
| `COMBAT_INTERACT_PHOTO` | `Foto-exposição` | `Photo-exposure` | Combate |
| `COMBAT_CARAPACE_LIGHT` | `Carapaça Leve` | `Light Carapace` | Combate |
| `COMBAT_CARAPACE_ARMORED` | `Quitina Fechada` | `Closed Chitin` | Combate |
| `COMBAT_CARAPACE_CORRODED` | `Quitina Corroída` | `Corroded Chitin` | Combate |
| `COMBAT_END_TURN` | `Passar Turno` | `End Turn` | Combate |
| `ITEM_NAME_RESPIRATORY_FILTER` | `Filtro Respiratório ("Ramo de Ouro")` | `Respiratory Filter ("Golden Bough")` | Itens |
| `ITEM_NAME_STABILIZING_ANTIDOTE` | `Antídoto Estabilizador` | `Stabilizing Antidote` | Itens |
| `ITEM_NAME_LUCID_TONIC` | `Tônico de Lúcido Despertar` | `Lucid Awakening Tonic` | Itens |
| `ITEM_NAME_CORROSIVE_SERUM` | `Soro Corrosivo de Quitina` | `Chitin Corrosive Serum` | Itens |
| `ITEM_NAME_RESONANCE_LURE` | `Isca de Ressonância` | `Resonance Lure` | Itens |
| `ITEM_NAME_WHISKEY` | `Uísque (Letes)` | `Whiskey (Lethe)` | Itens |
| `ITEM_NAME_NIGHT_FLORA` | `Flora Bioluminescente Noturna` | `Bioluminescent Night Flora` | Espécimes |
| `ITEM_NAME_HIVE_RESIN` | `Resina de Colmeia Alterada` | `Altered Hive Resin` | Espécimes |
| `ITEM_NAME_CHITINOUS_ICHOR` | `Icor Quitinoso` | `Chitinous Ichor` | Espécimes |
| `ITEM_NAME_PALE_SPORE` | `Esporo Pálido Comum` | `Common Pale Spore` | Espécimes |
| `ITEM_NAME_MURKY_WATER` | `Água Turva dos Poços` | `Murky Well Water` | Espécimes |
