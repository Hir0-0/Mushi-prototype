# Status do Projeto — Atualizado em 2026-12-15

## Visão geral
- **Fase atual:** **Alinhamento Canon Master v4 & Vertical Slice Ato 1 em 3 Patches Sequenciais** (`#12` Patch 1 → `#10` Patch 2 *Sulfur* + UI Frente B v2.0 → Bug Fix → `#13` Patch 3 Tempo Híbrido + Motel/Delegacia/Minas + 2 Minigames → Bug Fix → `#11` Áudio CC0)
- **% concluído:** Ciclos 1–5 + `#6` + `#8` + `#11` (26/26 Visuais) + Frente A `#9` (`bf41649`) + Consolidação Canon Master v4 (`807ba07`): **100%** | Patches Canon v4 (`#12` / `#10` / `#13`): **0%**
- **CI (`GUT Headless Tests` na `main`):** **Verde** (último commit `807ba07`, run `49543301295` — 24s)
- **Bloqueios ativos:** 0
- **Aprovações pendentes:** 1 (commit do alinhamento de `docs/GDD.md`, `docs/ROADMAP.md`, `docs/PO_STATUS.md`, `docs/PO_BACKLOG.md` e `docs/handoffs/*.md` para liberar a proposta técnica REA do **Patch 1 `#12`** no chat Engenheiro)

---

## Chats operacionais

### Engenheiro *(PRONTO PARA DISPARO — PATCH 1 `Issue #12`)*
- **Concluído recente:** **Frente A (`#9` fechada)** em `bf41649` (CI verde `48660057788` — 29s): `InteractiveDoor3D`, 4 salas-âncora 3D reais com 11 texturas/folhagens + 5 billboards `TEXTURE_FILTER_NEAREST`, Lanterna `[F]`, *headbob*, corte *yohaku*, puzzle da Cooperativa, `AudioHooksManager` silencioso e 3 novas suítes GUT.
- **Fila sequencial Canon Master v4 (`docs/handoffs/engenheiro.md`):**
  1. **Patch 1 — Issue `#12` (Complexidade Baixa — AGORA):** Dados, lore, roteiro `demo_ato1_completo.md`, migração do cadeado `84-07-TK` → **`74-09-13`** (3 discos numéricos), itens de ritual (chiclete/café 2,5 colheres), `.38` (`2+4` balas), dedução de 3 pistas (`deduction_mines_origin`) e paridade L10N nos 5 idiomas.
  2. **Patch 2 / Frente B — Issue `#10` (Complexidade Alta — próxima):** Refatoração de `systems/combat/` para **combate FPS em tempo real estilo *Sulfur*** (sem turnos/AP: tiro/recarga `[R]`, corpo a corpo, esquiva Stamina, `[Q]` *Phármakon*, extração segurando `[E]`, PTSD `[C]` `15→0`, *gore* `#6B1D24`) + **Redesign UI/UX v2.0** (sem AP, Caderno Unificado 4 abas, retículo `80×16`, viewmodels `vm_*`, retratos `por_*`, shader Bayer 4×4).
  3. *(Janela dedicada de Hardening Bug Fix pós-Patch 2)*
  4. **Patch 3 — Issue `#13` (Complexidade Média/Alta):** **Tempo Híbrido** (tick tempo real pausável em `WorldClock` + saltos em blocos), Cena 1 no Sedã, interiores novos **Motel Hub (Quarto 4 + Minigame 1)** e **Delegacia (3 rotas)**, **Minigame 2** no Bar e evolução da trilha para **Entrada das Minas Abandonadas** (vagonetas + Infectado Estágio 3 + Casulo pulsando).
  5. *(Janela final de Hardening Bug Fix pós-Patch 3)*

### Bug Fix
- **Em andamento:** **Standby** (0 bugs abertos). Próxima janela dedicada programada **logo após o Patch 2 (`#10`)** — onde ocorrerá a grande refatoração de combate tempo real *Sulfur* + UI v2.0 — e outra **pós-Patch 3 (`#13`)**. *(Nota: não vale a pena rodar Bug Fix agora sobre o combate de turnos/AP nem sobre o puzzle `84-07-TK` da Frente A, pois ambos serão substituídos nos Patches 1 e 2!)*

### Assets
- **Em andamento:** **Standby.** Todos os **26/26 PNGs pixel art** integrados em `1572ed7` continuam 100% reaproveitados nos Patches 1–3. A Issue `#11` segue aberta apenas para o **Lote Áudio CC0 (15 `.ogg`)**, adiado para após o Patch 3 (e eventual lote extra de texturas/sprites de Motel/Delegacia/Casulo caso o Diretor decida produzir depois).

### Criativo / Design
- **Concluído recente:** **Consolidação Canon Master v4** (`807ba07`, CI verde `49543301295`): 17 arquivos consolidados em `docs/design/` (`CANON_MASTER.md`, `ENREDO_3_ATOS_COMPLETO.md`, `DEMO_MVP_ARCHITECTURE_AND_ROOMS.md` v2.0, `UI_UX_SPEC.md` v2.0, `DIALOGUES/demo_ato1_completo.md`, etc.).
- **Em andamento:** **Standby.**

---

## Aprovações pendentes com o Diretor
1. **Commit do alinhamento Canon Master v4 nos docs de PO + GDD + Roadmap** (`docs/GDD.md`, `docs/ROADMAP.md`, `docs/PO_STATUS.md`, `docs/PO_BACKLOG.md`, `docs/handoffs/*.md`) — chat **PO** — *risco se não aprovar:* `GDD.md`, `ROADMAP.md` e `docs/handoffs/engenheiro.md` na `main` ficam desalinhados com `CANON_MASTER.md` (`807ba07`) e com as novas issues `#12`, `#10` e `#13`.

---

## Próximos passos sugeridos
1. **Diretor responder `"aprovado"` aqui** para commitar os 7 docs atualizados na `main` (`docs(po): align GDD, roadmap, backlog, and handoffs with Canon Master v4`).
2. **Diretor colar a mensagem do Patch 1 (`#12`) no chat Engenheiro** para receber a proposta técnica REA (patch rápido e de baixo risco).
3. **Revisar a proposta do Patch 1 (`#12`) aqui no PO** → executar `#12` → partir para a proposta arquitetural dedicada do **Patch 2 (`#10` — Combate *Sulfur* + UI v2.0)**!

---

## Riscos e conflitos
- **Zero concorrência ativa:** execução 100% sequencial (1 chat ativo por vez).
- **Economia de retrabalho (Bug Fix):** pular hardening imediato sobre a Frente A (`bf41649`) economiza trabalho descartável, já que `coop_padlock_puzzle.gd` (`84-07-TK`) muda no Patch 1 (`#12`) e todo o combate por turnos/AP + HUD mudam no Patch 2 (`#10`); o Bug Fix entrará com força total pós-Patch 2 e pós-Patch 3.
- **Dedução de 3 pistas no Patch 1 (`#12`):** `InvestigationJournal` hoje combina 2 pistas; o roteiro v4 exige conectar 3 pistas (`Carta + Autorizações + Fichas` → `deduction_mines_origin`). O handoff já orienta suportar receitas de 2 e 3 pistas sem quebrar os testes de 2 pistas existentes.
- **Retrocompatibilidade de Save v4 no Patch 2 (`#10`):** ao remover AP do combate/HUD, `PlayerStats.apply_dict()` e `SaveSlotData` devem continuar tolerando campos legados `ap`/`max_ap` presentes em JSONs v1–v4 para 0 regressões em `test_save_migration.gd`.
- **Assets extras do Patch 3:** Motel interior, Delegacia interior e Casulo pulsando podem reaproveitar os 26 PNGs já integrados + geometria low-poly `Nearest-Neighbor`; se o Diretor quiser artes exclusivas para esses 3 pontos, abrimos um mini-lote de Assets após o Patch 3.
