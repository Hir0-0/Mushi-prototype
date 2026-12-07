# Arquitetura de Software — Mushi Prototype

Este documento registra as decisões de arquitetura do projeto em **Godot 4.7.2 (GDScript)**, guiadas pelos princípios **REA** (extraídos de `morluto/rea`) e pelas regras de separação de responsabilidades definidas para a campanha contínua do GDD.

---

## 1. Princípios REA Adotados

1. **Dependências fluem para dentro (Inward Dependencies)**
   - Modelos de domínio (`PlayerStats`, `SaveSlotData`) são `RefCounted` puros — não conhecem nós da árvore de cena (`SceneTree`), UI ou plataforma.
   - Adaptadores de fronteira (`UnifiedInput`, `SaveManager`) isolam teclado/mouse/touch e sistema de arquivos.
   - A composição (`scenes/main.gd`) é o único ponto que conecta domínio, adaptadores, salas e UI.
2. **Dono único de estado e normalização na fronteira**
   - `UnifiedInput` é o dono único da tradução de teclado/mouse e touch para `move_vector` e `look_delta`.
   - `PlayerStats` é o dono único de HP, Stamina, Sanidade e AP.
   - `SaveManager` é o dono único da persistência multi-slot em JSON.
   - `SceneRouter` é o dono único do ciclo de vida da sala ativa.
3. **Assinaturas públicas são contrato**
   - Métodos públicos, sinais e formatos de retorno documentados abaixo não devem ser alterados sem issue e aprovação do PO.
4. **Falha explícita (Fail-Closed)**
   - Operações de fronteira (`SaveManager.save_slot`, `SaveManager.load_slot`, `SceneRouter.transition_to`, `SaveSlotData.from_dict`) sempre retornam dicionários estruturados `{ "ok": bool, "error": String, "data" / "node": Variant }` em vez de falhar silenciosamente.
   - Arquivos corrompidos continuam removíveis com segurança (`delete_slot`).
5. **Cenas construídas via código**
   - Toda a árvore de cena é instanciada via `Node.new()` e `add_child()`, reduzindo acoplamento com arquivos `.tscn` binários/editados manualmente e permitindo revisão completa em diff no GitHub.
6. **Validação headless contínua**
   - Todo ciclo exige suíte **GUT 9.7.1 (`godot_4_7`)** verde em modo headless (`--headless --rendering-driver dummy`), incluindo regressão dos ciclos anteriores.

---

## 2. Diagrama de Camadas e Fluxo de Dependências

```mermaid
flowchart TD
    Main["scenes/main.gd (Composition Root)"]
    Input["systems/input/unified_input.gd"]
    Save["systems/save/save_manager.gd"]
    SlotData["systems/save/save_slot_data.gd"]
    Stats["scripts/player_stats.gd"]
    Player["scripts/player_controller.gd"]
    Router["scripts/scene_router.gd"]
    Room["levels/test_room_builder.gd"]
    HUD["ui/game_hud.gd"]

    Main --> Input
    Main --> Save
    Main --> Stats
    Main --> Player
    Main --> Router
    Main --> HUD
    Main --> Room

    Save --> SlotData
    Player --> Input
    Player --> Stats
    HUD --> Stats
```

---

## 3. Estrutura de Diretórios

| Diretório | Responsabilidade |
|---|---|
| `systems/input/` | Abstração de entrada unificada (mouse/teclado + touch). |
| `systems/save/` | Persistência multi-slot em JSON com versionamento de schema. |
| `systems/combat/` | Reservado para Ciclo 2 (combate 1vN, AP, mira FPS, deckbuilding leve). |
| `systems/investigation/` | Reservado para Ciclo 3 (12 skills mentais, pistas, dedução). |
| `systems/roguelike/` | Reservado para Ciclo 4 (geração procedural de salas, encontros, loot). |
| `systems/dialogue/` | Reservado para Ciclos 3/5 (diálogos ramificados e localização JSON). |
| `scripts/` | Controladores reutilizáveis (`PlayerController`, `PlayerStats`, `SceneRouter`). |
| `levels/` | Construtores de salas/ambientes 3D via código (`TestRoomBuilder`). |
| `ui/` | Interfaces construídas via código (`GameHUD`). |
| `scenes/` | Ponto de entrada mínimo (`main.tscn` + `main.gd`). |
| `assets/placeholders/` | Texturas/sprites temporários commitados para fácil substituição futura. |
| `tests/unit/` e `tests/integration/` | Suítes automatizadas executadas pelo GUT. |
| `docs/` | GDD, arquitetura, roadmap, inventário de assets e guia MCP. |

---

## 4. Contratos Públicos do Ciclo 1

### `PlayerStats` (`scripts/player_stats.gd`)
- **Sinais**: `stats_changed(snapshot: Dictionary)`
- **Métodos**: `set_hp(int)`, `set_stamina(int)`, `set_sanity(int)`, `set_ap(int)`, `to_dict() -> Dictionary`, `apply_dict(Dictionary)`, `PlayerStats.from_dict(Dictionary) -> PlayerStats`.

### `UnifiedInput` (`systems/input/unified_input.gd`)
- **Sinais**: `interact_pressed`, `toggle_cursor_pressed`, `switch_room_pressed`, `quick_save_pressed`, `quick_load_pressed`, `touch_stick_updated(origin, current, active)`.
- **Métodos**: `get_move_vector() -> Vector2`, `consume_look_delta() -> Vector2`, `inject_move_vector(Vector2)`, `inject_look_delta(Vector2)`, `clear_injected_input()`, `handle_touch_event(InputEvent, float)`, `is_touch_active() -> bool`, `reset_state()`.

### `SaveManager` (`systems/save/save_manager.gd`)
- **Construtor**: `_init(save_dir: String = "user://saves", slot_limit: int = 3)`
- **Métodos**: `is_valid_slot(int) -> bool`, `get_slot_path(int) -> String`, `slot_exists(int) -> bool`, `save_slot(int, SaveSlotData) -> Dictionary`, `load_slot(int) -> Dictionary`, `delete_slot(int) -> Dictionary`, `list_slots() -> Array[Dictionary]`.

### `PlayerController` (`scripts/player_controller.gd`)
- **Métodos**: `configure(UnifiedInput, PlayerStats = null)`, `ensure_rig_built()`, `step_movement(float)`, `apply_look_delta(Vector2)`, `set_spawn_position(Vector3, float = 0.0)`, `get_camera() -> Camera3D`, `get_pitch_radians() -> float`.

### `SceneRouter` (`scripts/scene_router.gd`)
- **Sinais**: `scene_changed(previous_scene_id: String, new_scene_id: String, scene_node: Node)`
- **Métodos**: `configure(Node)`, `register_scene(String, Callable)`, `has_scene(String) -> bool`, `transition_to(String) -> Dictionary`, `clear_current_scene()`, `get_current_scene_id() -> String`, `get_current_scene_node() -> Node`.

### `GameHUD` (`ui/game_hud.gd`)
- **Métodos**: `ensure_ui_built()`, `bind_stats(PlayerStats)`, `update_stats_from_dict(Dictionary)`, `set_status_message(String)`, `set_touch_controls_visible(bool)`, `get_displayed_values() -> Dictionary`.

---

## 5. Convenções de Código

- Identificadores em **inglês**; comentários e documentação em **português**.
- `snake_case` para variáveis, funções e arquivos; `CamelCase` para classes (`class_name`) e nomes de nós.
- Tipagem estática explícita em assinaturas e variáveis locais sempre que aplicável.
- Uso de `renderer/rendering_method = "gl_compatibility"` para compatibilidade entre PC, Android e execução headless em CI sem GPU.
