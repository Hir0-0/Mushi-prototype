# Handoff — Chat Assets

*Atualizado pelo PO em 2026-12-07*

## Tarefa atual e próxima tarefa
- **Status atual:** **Standby / Pronto para integração.**
  - Onboarding e catalogação inicial concluídos (`bf22774`).
  - `assets_manifest.json`, `docs/ASSETS_SYNC.md` e `docs/ASSETS_NEEDED.md` atualizados e sincronizados com o Google Drive (`MUSHI/`).
  - CI GUT headless está **verde** na `main` (`40cbc95`) — portanto a regra de "não integrar asset sem teste verde" está satisfeita.
- **Próxima tarefa:**
  - Assim que o Diretor subir arquivos finais em `MUSHI/02_FINAL/` no Google Drive: rodar `check_ready`, validar formato/dimensões e integrar seguindo `docs/ASSETS_SYNC.md`.
  - Após o chat Engenheiro concluir o Ciclo 3 (`#2`): rodar `update_manifest` caso novos arquivos placeholder sejam criados em `assets/placeholders/`.

## Contexto importante que você precisa saber
- **5 placeholders catalogados em disco** (todos atualmente com status `placeholder`):
  1. `floor_grid` (`assets/placeholders/floor_grid.png` → esperado `1024x1024`)
  2. `wall_grid` (`assets/placeholders/wall_grid.png` → esperado `1024x1024`)
  3. `ceiling_grid` (`assets/placeholders/ceiling_grid.png` → esperado `1024x1024`)
  4. `door_marker` (`assets/placeholders/door_marker.png` → esperado `1024x1024`)
  5. `project_icon` (`assets/placeholders/project_icon.png` → esperado `512x512`)
- **4 grupos ainda 100% procedurais** (sem arquivo em `assets/`): barras do `GameHUD`, mira central, alvos 3D `EnemyTarget3D` e botões do `CombatHUD`. Estes ainda não podem ser substituídos via manifesto até que o Engenheiro crie slots/arquivos placeholder.
- **Estado dos demais chats:** o Engenheiro iniciará o Ciclo 3 (`systems/investigation/`, `systems/dialogue/`, `systems/save/`, `scenes/main.gd`). Substituições dentro de `assets/placeholders/` para os 5 itens já catalogados **não colidem** com o trabalho do Engenheiro, exceto `project_icon` caso exija mudança em `project.godot` (se mudar extensão).

## Restrições específicas deste ciclo
- **Teste verde obrigatório:** sempre executar `--import` e a suíte completa GUT headless antes de propor commit.
- **Validação estrita:** se um asset em `02_FINAL/` divergir das dimensões de `assets_manifest.json`, marcar `needs-review` e perguntar ao Diretor antes de substituir.
- **Serialização em `project.godot`:** caso a integração de `project_icon` altere formato/extensão e precise editar `project.godot`, coordenar antes com o PO.

## Referência às issues atribuídas
- Nenhuma issue aberta com label `asset` no momento (nota: a label `asset` ainda precisa ser criada no GitHub quando a primeira issue for aberta).

## O que NÃO fazer neste ciclo
- Não alterar lógica de jogo, scripts de sistemas (`systems/`, `scripts/`, `scenes/main.gd`) ou contratos públicos.
- Não integrar assets se o CI ou a suíte GUT headless falhar (reverter com `git checkout -- <path>` e reportar).
- Não commitar sem aprovação explícita (`"aprovado"`) do Diretor.
