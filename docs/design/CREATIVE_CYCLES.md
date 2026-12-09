# CREATIVE_CYCLES.md — Planejamento de Ciclos Criativos — MUSHI

> **Documento-alvo:** `docs/design/CREATIVE_CYCLES.md`
> **Função:** Alinhar as entregas criativas (`docs/design/`) aos ciclos técnicos do PO (`docs/ROADMAP.md`, `docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`) e ao pipeline de arte (`docs/ASSETS_NEEDED.md`).

---

## 1. Mapa de Sincronia (Criativo ↔ Técnico)

| Ciclo Técnico (`ROADMAP.md`) | Estado Técnico Atual | Ciclo Criativo Correspondente | Bloqueio / Handoff |
| :--- | :--- | :--- | :--- |
| Ciclos 1–4 + Issues `#6` (Combate/Skills) & `#8` (Manifesto Pixel Art) + Hardening Bug Fix (`0a9ce0c`) | **Concluídos (CI Verde)** | **Ciclo Criativo 0 — Fundação** *(Concluído — `cc797c6`)* | 100% absorvido em `GDD.md`, `#6`, `#8` e `ASSETS_NEEDED.md`. |
| **Ciclo 5 (`Issue #7`)** — Estados do Mundo (Relógio + Distritos) & Localização Híbrida (5 idiomas) + Save v4 | **Pronto para proposta técnica REA** | **Ciclo Criativo 1 — Salas-Âncora do Ato 1, Diálogos Core & Playtest/L10N** *(Concluído em 2026-12-09)* | **100% Desbloqueado:** 4 salas em `ROOMS/`, diálogos do Hub/Rádio/Telefone, regra calibrada do Relógio (`0 blocos` intra-distrito + `WARNING` AM) e catálogo CSV/JSON prontos em `CYCLE5_PACING_AND_L10N.md`. |
| **Ciclo 6** — Polimento, Mobile UX (`#4`), Baixa Sanidade e Assets Finais | Planejado | **Ciclo Criativo 2 — Ato 2, Zonas Procedurais & Revisão de Assets** *(Próximo)* | Aguarda conclusão do Ciclo 5 (`#7`) e eventual primeiro lote de arte em `02_FINAL/`. |

---

## 2. Ciclo Criativo 0 — Fundação & Auditoria Anti-Slop *(Concluído em 2026-12-09 — `cc797c6`)*

### Entregues em `docs/design/`
- [x] `ANTI_SLOP_CHECKLIST.md` — princípios e auditoria v1.
- [x] `NARRATIVE_BIBLE.md` — premissa, esporo fóssil do Carbonífero, Hesperia Agroquímica, 3 camadas mitológicas, 3 atos e 3 finais.
- [x] `CHARACTERS.md` — teia de 12 personagens nomeados (escalonados em Fases 1–3) + 4 NPCs cotidianos do tecido urbano.
- [x] `GAMEPLAY.md` — costura sistêmica: *Phármakon*, coleta/extração, síntese, 12 skills contaminadas, dedução manual, combate 1vN sem grid (Equipamentos + *Phármakon* + Carapaça/Exposição + Stamina + Mira FPS) e limiares `50% / 30%`.
- [x] `ITEMS_AND_SYNTHESIS.md` — catálogo de dados (equipamentos, insumos cotidianos, espécimes, receitas e provas físicas).
- [x] `LEVEL_DESIGN.md` — 6 distritos, regra de relógio/transição/descanso (Bar e Motel), corrupção por distrito, matriz 2×2 e integração do procedural do Ciclo 4.
- [x] `ART_DIRECTION.md` e `REFERENCES.md` — estética oficial travada (**FPS 1ª pessoa + cenários low-poly pixel art + sprites billboard**), paletas hex e referências justificadas.
- [x] `DIALOGUES/bar_local.md` — cena-piloto do Hub atualizada e alinhada.

---

## 3. Ciclo Criativo 1 — Salas-Âncora do Ato 1, Diálogos Core & Playtest/L10N *(Concluído em 2026-12-09)*

**Objetivo:** Entregar plantas completas em `docs/design/ROOMS/`, diálogos complementares da Fase 1, playtest mental do ritmo `Dia ↔ Noite` e catálogo de chaves/strings-base para desbloquear o **Ciclo 5 (`Issue #7`)**.

### Entregues em `docs/design/`
- [x] `ROOMS/rua_principal_hub.md` (`ashpine_main_street`) — Hub urbano, 4 fachadas cotidianas, trator abandonado, barricada/patrulha nos 4 estados.
- [x] `ROOMS/bar_local.md` (`rusty_lantern_bar`) — Interior *Engawa*, balcão, Rádio AM, Telefone de Disco, Bancada 1 e Quarto de Descanso.
- [x] `ROOMS/galpao_cooperativa.md` (`coop_archive_shed`) — *Yohaku* espacial, **solução documentada do puzzle `84-07-TK`** (`Fichas dos Desaparecidos`), `Barra de Ferro` e `Kit de Extração`.
- [x] `ROOMS/trilha_encosta.md` (`hillside_trail`) — *Sandô* fúngico, arena natural sem grid do 1º Operário Mutante, foco exclusivo de `Flora Noturna` e Barreira de Miasma (`Filtro "Ramo de Ouro"`).
- [x] `DIALOGUES/npc_cotidianos_hub.md` — falas curtas nos 4 estados (`day_normal`, `night_normal`, `day_corrupted`, `night_corrupted`) para Helen Park, Sam Delgado, Ruth Carter e Roy Dawson com chaves `dlg_*`.
- [x] `DIALOGUES/radio_am_e_telefone.md` — boletins ao vivo de Nora Bell (alertas `WARNING` por distrito + entrevista de Emily) e 3 ligações com Capitão Frank Miller (`Omissão da Capital` + quarentena).
- [x] `CYCLE5_PACING_AND_L10N.md` — Playtest Mental (Perfis Metódico e Afoito validando `0 blocos` intra-distrito, `+1 bloco` por transição/combate/sessão de bancada/ala procedural, descanso seletivo e estado `WARNING`) + especificação híbrida CSV (`TranslationServer`) / JSON (`locales/<lang>/narrative.json`) e tabela de 66 chaves-base (`pt-BR` + `en` + notas `fr`/`jp`/`es`).
- [x] `LEVEL_DESIGN.md` (§2) atualizado com a calibração do Playtest Mental.

### Handoff pronto para o PO / Engenheiro (`Issue #7` — Ciclo 5)
1. **Relógio & Distritos:** Implementar `4 blocos/dia` (`MORNING`, `AFTERNOON`, `DUSK`, `LATE_NIGHT`), `0 blocos` intra-distrito, `+1 bloco` por transição inter-distrito / combate / sessão de bancada / ala procedural, descanso voluntário (Bar ou Quarto 4 do *Pinecrest Motel*) e estado independente por distrito (`NORMAL` → `WARNING` → `CORROMPIDA`).
2. **Localização Híbrida (5 idiomas):** Usar a convenção de chaves CSV + JSON e o fallback fail-closed (`ativo → en → pt-BR → [MISSING:key]`) especificados em `docs/design/CYCLE5_PACING_AND_L10N.md` §§2–3.
3. **Referência de cenas e dados do Ato 1:** IDs canônicos de salas (`ashpine_main_street`, `rusty_lantern_bar`, `coop_archive_shed`, `hillside_trail`), NPCs (`npc_helen_park`, `npc_sam_delgado`, `npc_ruth_carter`, `npc_roy_dawson`, `npc_nora_bell`, `npc_frank_miller`) e objetos/pistas já padronizados nos docs de `ROOMS/` e `DIALOGUES/`.

---

## 4. Ciclo Criativo 2 — Ato 2, Zonas Procedurais & Revisão de Assets *(Planejado)*

- Definir o conjunto de **módulos de sala** e **regras de bioma** para o gerador procedural do Ciclo 4 (`systems/roguelike/`) nos distritos Corrompidos (Vale Agrícola, alas da Hesperia Agroquímica, Subsolo).
- Documentar `ROOMS/` das salas-âncora dos Atos 2 e 3 (Apiários, Central Telefônica, Estação de Bombeamento, Casa de Emily, Núcleo da Cratera).
- Revisar contra `ART_DIRECTION.md` o primeiro lote de sprites billboard e texturas pixel art enviados via chat de Assets.
