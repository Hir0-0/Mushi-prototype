# Handoff — Chat Engenheiro

*Atualizado pelo PO em 2026-12-15 (Patch 1 `#12` concluído em `c220bf5` — Patch 2 / Frente B `#10` ATIVO)*

## Tarefa atual e próxima tarefa
- **Status atual:** **ATIVO — Patch 2 / Frente B (`Issue #10`) liberado para Proposta Técnica Arquitetural REA.** Patch 1 (`#12`) concluído e validado no CI (`c220bf5`, 29 scripts / 119/119 testes verdes). Todos os demais chats estão em **standby**.
- **Tarefa atual (Prioridade Alta — Alta Complexidade):**
  - **Issue [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10):** `[Canon v4 — Patch 2 / Frente B] Combate Tempo Real estilo Sulfur (sem AP) + Redesign UI/UX v2.0, Caderno Unificado & Viewmodels 2D`.
- **Próxima (após Patch 2 + janela dedicada de Bug Fix):**
  - **Issue [#13](https://github.com/Hir0-0/Mushi-prototype/issues/13) — Patch 3:** Tempo Híbrido (tick tempo real pausável + saltos), Cena 1 no Sedã, novos interiores Motel Hub (`Minigame 1`) e Delegacia (3 rotas), `Minigame 2` no Bar e Entrada das Minas + Casulo.

## Contexto importante que você precisa saber (Patch 2 / Frente B — Issue `#10`)
- **Documentos oficiais obrigatórios de leitura:**
  - `docs/design/CANON_MASTER.md` (§5)
  - `docs/design/GAMEPLAY.md` (v4 — combate tempo real *Sulfur*, PTSD `15→0`, *gore* `#6B1D24`)
  - `docs/design/UI_UX_SPEC.md` (v2.0 — HUD contínuo sem AP, Caderno Unificado 4 abas, Retículo `16×16`, Viewmodels, Diálogo Noir com retrato)
  - `docs/design/ART_DIRECTION.md` (v2 — paleta analógica 1980, Bayer 4×4, *tarashikomi*, *gore* `#6B1D24`)
  - `assets_manifest.json` (v2.1.0 — os 10 PNGs de UI e Weapons já estão integrados em `res://assets/final/`!)
- **Assets finais já disponíveis em disco para consumir no Patch 2 (SEMPRE `TEXTURE_FILTER_NEAREST`):**
  - **Retículo dinâmico:** `res://assets/final/ui/ui_reticle_sheet.png` (`80×16`, 5 ícones horizontais `16×16`)
  - **Papel do Caderno:** `res://assets/final/ui/ui_notebook_paper.png` (`256×256` tileable)
  - **4 Retratos Noir (`128×128`):** `por_john_mercer.png`, `por_martha.png`, `por_clara.png`, `por_sheriff_graves.png` (`res://assets/final/ui/`)
  - **4 Viewmodels 1ª Pessoa (`256×256`):** `vm_flashlight.png`, `vm_crowbar.png`, `vm_revolver_38.png`, `vm_extraction_kit.png` (`res://assets/final/weapons/`)
- **Parte 1 — Refatoração de Combate Tempo Real estilo *Sulfur* (`systems/combat/`, SEM turnos e SEM AP):**
  1. **Loop contínuo em tempo real:** sem troca de turnos e sem pool de AP; reutilizar `PlayerStats` (HP/Stamina/Sanidade), `SanityRules` (`50%/30%`), `CarapaceState`, `InteractionType`, `FpsAimCaster`, `EnemyTarget3D` e `InventoryManager`.
  2. **Tiro FPS & Recarga Manual (`[R]`):** `.38` com tambor de 6 espaços + munição reserva (`ammo_38_cartridge`), disparo via `FpsAimCaster`, recarga manual com barra/tempo de recarga sob pressão, recuo de câmera e *gore* `#6B1D24` em acertos críticos/corroídos.
  3. **Corpo a Corpo (`Barra de Ferro`) & Esquiva (*Strafe/Dash*):** consumo de Stamina em tempo real com regeneração contínua fora de ataque/esquiva; quebra investidas/postura e atordoa alvo.
  4. **Arremesso/Uso Rápido de *Phármakon* (`[Q]`):** `Soro Corrosivo de Quitina` (dissolve hexoplacas + *gore* `#6B1D24`), `Isca de Ressonância` e `Tônico de Lúcido Despertar`.
  5. **Extração em Tempo Real (segurar `[E]`):** com `Kit de Extração` próximo a alvo atordoado, progresso contínuo (arco circular) + teste `Mão Cirúrgica` (risco em Sanidade `< 50%`).
  6. **Contagem PTSD (`[C]` `15→0`):** segurar `[C]` dispara contagem regressiva `15→0` com recuo sonoro *yohaku*, estabilizando tremor/Sanidade sem apagar deduções.
  7. **IA em Tempo Real de Inimigos:** perseguição/investida/ataque/recuperação de atordoamento determinísticos via `step(delta)` (testáveis em GUT headless sem `await` frágil!).
- **Parte 2 — Redesign UI/UX v2.0 (`UI_UX_SPEC.md` v2.0):**
  1. **Zero `Label3D` flutuantes e zero barra permanente de atalhos de debug** (controles no menu de Pausa `ESC` + dicas contextuais com fade 4s).
  2. **`GameHUD` Contínuo (SEM barra de AP):** Relógio + Local/Estado no topo-esquerdo; Ficha Policial (HP, Stamina, Sanidade `LÚCIDO`/`ACTÉON`/`COLAPSO` + indicador Hiperoxigenação/Filtro) no canto inferior esquerdo; Barra Rápida *Sulfur* na base (`[1].38`, `[2]Lanterna`, `[3]Barra`, `[4]Kit`, `[Q]Phármakon`, `[C]15→0`, Tambor `● ● ○ ○ ○ ○ [R]`); arco circular `[Segurar E]`; overlay `15→0`; Retículo dinâmico `ui_reticle_sheet.png`; Viewmodels 2D `vm_*.png` no canto inferior direito com *sway*/*headbob*.
  3. **Caderno do Detetive Unificado (`DetectiveNotebookUI` com `ui_notebook_paper.png`):** 4 abas físicas (`[Tab]`/`[J]` Dedução 2–3 pistas + manchas *Letes*, `[I]` Pasta/Inventário `4×4` + equipar `[Q]` + modo Bancada, `[M]` Mapa 20 locais + Confiança Comunitária + Idioma, `[K]` 12 Vozes); todos os botões com `FOCUS_NONE` e bloqueio de `ESC`-recaptura.
  4. **Diálogo Noir com Retratos (`por_*.png`):** zoom suave FOV `75° → 62°`, coluna lateral de passivas (`[ACTÉON]` `< 50%`) e opções `[TESTE ATIVO]`, Item e `[PTSD: 15→0]` vs `[UÍSQUE]`.
  5. **Pós-processamento Retrô:** shader Bayer 4×4 leve + granulação analógica + vinheta reativa à Sanidade (`< 50%` / `< 30%`) + *gore* `#6B1D24`, 100% compatível com `gl_compatibility` e `--headless --rendering-driver dummy`.

## Restrições específicas deste ciclo
- **Fluxo obrigatório REA:** NÃO implementar antes de apresentar a **Proposta Técnica Arquitetural do Patch 2 (`#10`)** e receber aprovação do Diretor/PO.
- **Retrocompatibilidade de Save v4:** manter `schema_version = 4`; `PlayerStats.apply_dict()` e `SaveSlotData` devem continuar tolerando campos legados `ap`/`max_ap` em JSONs `v1–v4` (0 quebras em `test_save_migration.gd` / `test_save_and_input.gd`).
- **Transparência nos testes de combate:** listar explicitamente na proposta quais testes antigos de turnos/AP serão migrados para *Sulfur* e garantir 100% de regressão verde nos demais sistemas (L10N, saves v1–v4, investigação/3 pistas, puzzle `74-09-13`, portas, salas Demo).
- **Separar Patch 2 (`#10`) de Patch 3 (`#13`):** NÃO implementar Tempo Híbrido (tick em tempo real no `WorldClock`), interiores do Motel/Delegacia, Entrada das Minas/Casulo nem os 2 Minigames dentro do Patch 2 (`#10`).

## Referência às issues atribuídas
- **Ativa:** [#10](https://github.com/Hir0-0/Mushi-prototype/issues/10) — `[Canon v4 — Patch 2 / Frente B] Combate Tempo Real estilo Sulfur (sem AP) + Redesign UI/UX v2.0, Caderno Unificado & Viewmodels 2D`.
- **Próxima (após Bug Fix pós-Patch 2):** [#13](https://github.com/Hir0-0/Mushi-prototype/issues/13) — `[Canon v4 — Patch 3]`.
- **Futuro (Ciclo 6):** [#4](https://github.com/Hir0-0/Mushi-prototype/issues/4).

## O que NÃO fazer neste ciclo
- Não misturar o escopo do Patch 3 (`#13`) dentro do Patch 2 (`#10`).
- Não editar `project.godot`, `docs/design/*`, `assets/final/*`, `assets_manifest.json`, `docs/ASSETS_NEEDED.md` nem `docs/PO_*` / `docs/handoffs/*`.
