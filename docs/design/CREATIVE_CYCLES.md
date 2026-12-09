# CREATIVE_CYCLES.md — Planejamento de Ciclos Criativos — MUSHI

> **Documento-alvo:** `docs/design/CREATIVE_CYCLES.md`
> **Função:** Alinhar as entregas criativas (`docs/design/`) aos ciclos técnicos do PO (`docs/ROADMAP.md`, `docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`) e ao pipeline de arte (`docs/ASSETS_NEEDED.md`).

---

## 1. Mapa de Sincronia (Criativo ↔ Técnico)

| Ciclo Técnico (`ROADMAP.md`) | Estado Técnico Atual | Ciclo Criativo Correspondente | Bloqueio / Handoff |
| :--- | :--- | :--- | :--- |
| Ciclos 1–4 (FPS, Combate Stub, Investigação/12 Skills, Procedural/Inventário) | Concluídos (Ciclo 4 recém-fechado no `ROADMAP.md`; pendente alinhar `PO_STATUS.md`) | **Ciclo Criativo 0 — Fundação** *(Concluído)* | Documentos-mestre consolidados; ajustes de alinhamento listados para o PO atualizar `GDD.md`, `#6` e `ASSETS_NEEDED.md`. |
| **Ciclo 5** — Localização (5 idiomas) + Dia/Noite + Cidade Normal vs. Corrompida | Próximo ciclo técnico | **Ciclo Criativo 1 — Regras do Ciclo 5 & Salas-Âncora do Ato 1** *(Próximo)* | **Desbloqueado para especificação técnica:** regras de relógio por ação/transição, corrupção por distrito e matriz 2×2 já estão definidas em `LEVEL_DESIGN.md`. Falta detalhar `ROOMS/` do Ato 1 e catálogo de strings-base para localização. |
| **Issue `#6`** — Evolução do Combate (pós-Ciclo 4 ou pós-Ciclo 5) | Pronto no backlog (precisa revisão de escopo) | **Ciclo Criativo 0 / 1** | **Atenção PO:** `#6` deve ser reescrita de *"deck leve + elemental"* para **Equipamentos + *Phármakon* + Carapaça/Exposição + 12 Skills Contaminadas** (conforme `GAMEPLAY.md`). |
| **Ciclo 6** — Polimento, Mobile UX, Baixa Sanidade e Assets Finais | Planejado | **Ciclo Criativo 2 — Vertical Slice Completo & Revisão de Assets** *(Planejado)* | **Atenção Assets:** revisar `ASSETS_NEEDED.md` de `1024×1024 PBR` para **pixel art retrô (`64×64`/`128×128` nearest-neighbor) + sprites billboard**. |

---

## 2. Ciclo Criativo 0 — Fundação & Auditoria Anti-Slop *(Concluído em 2026-12-09)*

### Entregues em `docs/design/`
- [x] `ANTI_SLOP_CHECKLIST.md` — princípios e auditoria v1.
- [x] `NARRATIVE_BIBLE.md` — premissa, esporo fóssil do Carbonífero, Hesperia Agroquímica, 3 camadas mitológicas, 3 atos e 3 finais.
- [x] `CHARACTERS.md` — teia de 12 personagens nomeados (escalonados em Fases 1–3) + 4 NPCs cotidianos do tecido urbano.
- [x] `GAMEPLAY.md` — costura sistêmica: *Phármakon*, coleta/extração, síntese, 12 skills contaminadas, dedução manual, combate 1vN sem grid (Equipamentos + *Phármakon* + Carapaça/Exposição + Stamina + Mira FPS) e limiares `50% / 30%`.
- [x] `ITEMS_AND_SYNTHESIS.md` — catálogo de dados (equipamentos, insumos cotidianos, espécimes, receitas e provas físicas).
- [x] `LEVEL_DESIGN.md` — 6 distritos, regra de relógio/transição/descanso (Bar e Motel), corrupção por distrito, matriz 2×2 e integração do procedural do Ciclo 4.
- [x] `ART_DIRECTION.md` e `REFERENCES.md` — estética oficial travada (**FPS 1ª pessoa + cenários low-poly pixel art + sprites billboard**), paletas hex e referências justificadas.
- [x] `DIALOGUES/bar_local.md` — cena-piloto do Hub atualizada e alinhada.

### Handoffs prontos para o PO transformar em issues / atualizações
1. **Revisão da Issue `#6` (Combate):** substituir pilha de compra/descarte de cartas por **barra de Equipamentos + *Phármakon*** e substituir fraqueza elemental por **Carapaça/Exposição** (Balístico, Contundente, Corrosivo, Ressonância, Foto-exposição) + **12 Skills Contaminadas** (`GAMEPLAY.md` §§4–6).
2. **Especificação criativa do Ciclo 5 (Estados do Mundo):** implementar **Relógio por ações/transições** (Dia/Noite + descanso no Bar/Motel), **estado `NORMAL`/`CORROMPIDA` por distrito** e troca de paleta/neblina/spawns conforme `LEVEL_DESIGN.md` §2 e `ART_DIRECTION.md` §4.
3. **Atualização do pipeline de Assets (`ASSETS_NEEDED.md`):** mudar especificação técnica de texturas de `1024×1024 PBR` para **pixel art tileable `128×128` nearest-neighbor** (ambiente), **`64×64`** (props/ícones) e **sprites billboard pixel art** (personagens/inimigos).
4. **Atualização de nomes das 12 skills no código (`systems/investigation/`):** migrar os nomes genéricos do Ciclo 3 para os 12 nomes oficiais de `GAMEPLAY.md` §4 (quando o PO encaixar no Ciclo 5 ou `#6`).

---

## 3. Ciclo Criativo 1 — Salas-Âncora do Ato 1 & Diálogos Core *(Próximo)*

**Objetivo:** Entregar plantas completas em `docs/design/ROOMS/` e diálogos-chave da **Fase 1 (Vertical Slice)** para alimentar a montagem de cenas jogáveis do Ato 1 e a base de strings do Ciclo 5.

### O que será decidido e documentado
1. **Plantas em `docs/design/ROOMS/` (Ato 1 — 4 salas prioritárias):**
   - `rooms/rua_principal_hub.md` — Rua Principal, fachada do Bar, Mercearia (`Delgado's`), Posto Médico e Motel (`Pinecrest`).
   - `rooms/bar_local.md` — Interior do *The Rusty Lantern* (balcão, bancada improvisada de síntese, telefone, rádio AM, quarto de descanso).
   - `rooms/galpao_cooperativa.md` — Galpão de Arquivos e puzzle dos 3 registros analógicos (`Fichas dos Desaparecidos`).
   - `rooms/trilha_encosta.md` — *Sandô* fúngico, primeiro encontro com Operário Mutante e pontos de coleta de `Flora Noturna`.
2. **Diálogos complementares da Fase 1 (`docs/design/DIALOGUES/`):**
   - `npc_cotidianos_hub.md` — falas curtas reativas aos 4 estados do mundo (Helen no Motel, Sam na Mercearia, Ruth no Posto Médico, Roy no Posto da Estrada).
   - `radio_am_e_telefone.md` — boletins noturnos de Nora Bell (termômetro de corrupção) e ligações com Capitão Frank Miller.
3. **Protótipo em papel (Playtest Mental):**
   - Testar no papel o ritmo de 1 ciclo completo do Ato 1 (Chegada → Bar/Motel → Mercearia → Cooperativa → Retorno/Síntese → Trilha) validando quantas ações disparam Dia → Noite sem frustrar o jogador.

---

## 4. Ciclo Criativo 2 — Ato 2, Zonas Procedurais & Revisão de Assets *(Planejado)*

- Definir o conjunto de **módulos de sala** e **regras de bioma** para o gerador procedural do Ciclo 4 (`systems/roguelike/`) nos distritos Corrompidos (Vale Agrícola, alas da Hesperia Agroquímica, Subsolo).
- Documentar `ROOMS/` das salas-âncora dos Atos 2 e 3 (Apiários, Central Telefônica, Estação de Bombeamento, Casa de Emily, Núcleo da Cratera).
- Revisar contra `ART_DIRECTION.md` o primeiro lote de sprites billboard e texturas pixel art enviados via chat de Assets.
