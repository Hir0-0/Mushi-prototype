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
    Migrator["systems/save/save_schema_migrator.gd"]
    CombatMgr["systems/combat/combat_manager.gd"]
    CombatDomain["combat_types / combat_card / combat_enemy"]
    AimCaster["systems/combat/fps_aim_caster.gd"]
    Enemy3D["systems/combat/enemy_target_3d.gd"]
    InvDomain["mental_skills / clue_data / investigation_journal"]
    Inv3D["investigable_object_3d / interaction_caster"]
    Dialogue["dialogue_engine / sample_case_data"]
    Stats["scripts/player_stats.gd"]
    Player["scripts/player_controller.gd"]
    Router["scripts/scene_router.gd"]
    Room["levels/test_room_builder.gd"]
    HUD["ui/game_hud.gd"]
    CombatUI["ui/combat_hud.gd"]
    InvUI["ui/investigation_hud.gd"]

    Main --> Input
    Main --> Save
    Main --> Stats
    Main --> Player
    Main --> Router
    Main --> HUD
    Main --> CombatUI
    Main --> InvUI
    Main --> Room
    Main --> CombatMgr
    Main --> AimCaster
    Main --> Enemy3D
    Main --> InvDomain
    Main --> Inv3D
    Main --> Dialogue

    Save --> SlotData
    SlotData --> Migrator
    CombatMgr --> CombatDomain
    CombatMgr --> Stats
    Enemy3D --> CombatDomain
    Dialogue --> InvDomain
    Dialogue --> Stats
    Player --> Input
    Player --> Stats
    HUD --> Stats
```

---

## 3. Estrutura de Diretórios

| Diretório | Responsabilidade |
|---|---|
| `systems/input/` | Abstração de entrada unificada (mouse/teclado + touch). |
| `systems/save/` | Persistência multi-slot em JSON (`SaveManager`, `SaveSlotData` v3, `SaveSchemaMigrator` v1→v2→v3). |
| `systems/combat/` | Combate 1vN em 1ª pessoa por AP + Stamina, Barra de Equipamentos Analógicos, Carapaça & Exposição, Extração Ativa, mira FPS (`FpsAimCaster`) e alvos 3D (`EnemyTarget3D`). |
| `systems/investigation/` | 12 skills mentais contaminadas (`MentalSkills` com aliases legados), pistas/dedução (`ClueData`, `InvestigationJournal`), objetos 3D (`InvestigableObject3D`) e raycast (`InteractionCaster`). |
| `systems/roguelike/` | Geração procedural determinística (`DungeonGenerator`, `ProceduralRoomBuilder`), encontros (`EncounterDirector`), loot/Phármakon (`LootTable`) e inventário persistente (`InventoryManager`, `ItemData`). |
| `systems/dialogue/` | Motor de diálogo ramificado orientado a dados (`DialogueEngine`) e caso demonstrativo (`SampleCaseData`). |
| `scripts/` | Controladores e regras transversais (`PlayerController`, `PlayerStats`, `SanityRules`, `SceneRouter`). |
| `levels/` | Construtores de salas/ambientes 3D via código (`TestRoomBuilder`). |
| `ui/` | Interfaces construídas via código (`GameHUD`, `CombatHUD`, `InvestigationHUD`, `RoguelikeHUD`). |
| `scenes/` | Ponto de entrada mínimo (`main.tscn` + `main.gd`). |
| `assets/placeholders/` | Texturas/sprites temporários commitados para fácil substituição futura. |
| `tests/unit/` e `tests/integration/` | Suítes automatizadas executadas pelo GUT. |
| `docs/` | GDD, arquitetura, roadmap, inventário de assets e guia MCP. |

---

## 4. Contratos Públicos

### Ciclo 1 (Estáveis)

#### `PlayerStats` (`scripts/player_stats.gd`) & `SanityRules` (`scripts/sanity_rules.gd`)
- **`PlayerStats` Sinais**: `stats_changed(snapshot: Dictionary)`
- **`PlayerStats` Métodos**: `set_hp(int)`, `set_stamina(int)`, `set_sanity(int)`, `set_ap(int)`, `to_dict() -> Dictionary`, `apply_dict(Dictionary)`, `PlayerStats.from_dict(Dictionary) -> PlayerStats`.
- **`SanityRules` (dono único dos limiares `50%/30%`)**: enum `SanityState` (`LUCID`, `CONTAMINATED`, `COLLAPSE`); métodos estáticos `get_state(int, int = 100) -> int`, `get_state_label(int) -> String`, `get_ap_penalty(int, int = 100) -> int`, `get_skill_check_penalty(int, int = 100) -> int`, `get_damage_multiplier(int, int = 100, bool = false) -> float`, `has_aim_tremor(int, int = 100) -> bool`, `are_skills_unreliable(int, int = 100) -> bool`.

#### `UnifiedInput` (`systems/input/unified_input.gd`)
- **Sinais**: `interact_pressed`, `toggle_cursor_pressed`, `switch_room_pressed`, `quick_save_pressed`, `quick_load_pressed`, `touch_stick_updated(origin, current, active)`, mais sinais aditivos do Ciclo 2 (`primary_fire_pressed`, `combat_toggle_pressed`, `end_turn_pressed`, `combat_card_pressed(slot_index: int)` para teclas `1..5`), Ciclo 3 (`journal_toggle_pressed`) e Ciclo 4 (`inventory_toggle_pressed`, `map_toggle_pressed`).
- **Métodos**: `get_move_vector() -> Vector2`, `consume_look_delta() -> Vector2`, `inject_move_vector(Vector2)`, `inject_look_delta(Vector2)`, `clear_injected_input()`, `handle_touch_event(InputEvent, float)`, `is_touch_active() -> bool`, `reset_state()`.

#### `SaveManager` (`systems/save/save_manager.gd`) & `SaveSchemaMigrator` (`systems/save/save_schema_migrator.gd`)
- **Construtor**: `_init(save_dir: String = "user://saves", slot_limit: int = 3)`
- **Métodos (`SaveManager`)**: `is_valid_slot(int) -> bool`, `get_slot_path(int) -> String`, `slot_exists(int) -> bool`, `save_slot(int, SaveSlotData) -> Dictionary`, `load_slot(int) -> Dictionary`, `delete_slot(int) -> Dictionary`, `list_slots() -> Array[Dictionary]`, `migrate_slot_on_disk(int) -> Dictionary`.
- **Métodos (`SaveSchemaMigrator`)**: `migrate_to_latest(Variant) -> Dictionary` (`v1 → v2 → v3`), `validate_base_v1_fields(Dictionary) -> Dictionary`, `validate_v2_fields(Dictionary) -> Dictionary`, `default_roguelike_state() -> Dictionary`, `is_integer_number(Variant) -> bool`, `is_finite_number(Variant) -> bool`, `is_primitive_flag_value(Variant) -> bool`.

#### `PlayerController` (`scripts/player_controller.gd`)
- **Métodos**: `configure(UnifiedInput, PlayerStats = null)`, `set_movement_locked(bool)`, `is_movement_locked() -> bool`, `set_stamina_movement_mode(bool)`, `is_stamina_movement_mode() -> bool`, `reset_stamina_accumulator()`, `get_stamina_cost_accumulator() -> float`, `set_look_locked(bool)`, `is_look_locked() -> bool`, `ensure_rig_built()`, `step_movement(float)`, `apply_look_delta(Vector2)`, `set_spawn_position(Vector3, float = 0.0)`, `get_camera() -> Camera3D`, `get_pitch_radians() -> float`.

#### `SceneRouter` (`scripts/scene_router.gd`)
- **Sinais**: `scene_changed(previous_scene_id: String, new_scene_id: String, scene_node: Node)`
- **Métodos**: `configure(Node)`, `register_scene(String, Callable)`, `unregister_scene(String) -> bool`, `unregister_scenes_with_prefix(String) -> int`, `has_scene(String) -> bool`, `transition_to(String) -> Dictionary`, `clear_current_scene()`, `get_current_scene_id() -> String`, `get_current_scene_node() -> Node`.

#### `GameHUD` (`ui/game_hud.gd`)
- **Métodos**: `ensure_ui_built()`, `bind_stats(PlayerStats)`, `update_stats_from_dict(Dictionary)`, `set_status_message(String)`, `set_touch_controls_visible(bool)`, `get_displayed_values() -> Dictionary` (inclui `"sanity_state_text"` aditivo preservando `"sanity_text"`).

### Ciclo 2 + Alinhamento Criativo #6 (Combate *Phármakon*, Carapaça & Exposição, Stamina)

#### `CombatTypes` (`systems/combat/combat_types.gd`)
- **Enums**: `InteractionType` (`BALLISTIC`, `BLUNT`, `CORROSIVE`, `RESONANCE`, `PHOTO_EXPOSURE`), `CarapaceState` (`LIGHT`, `ARMORED_CLOSED`, `CORRODED`), `Element` (compatibilidade), `CombatState`, `ActionKind`.
- **Métodos**: `interaction_to_label(int) -> String`, `carapace_state_to_label(int) -> String`, `get_carapace_damage_multiplier(int, int, bool = false) -> float`, `element_to_label(int) -> String`, `get_element_multiplier(int, Array[int], Array[int]) -> float`, `get_sanity_ap_penalty(int, int = 100) -> int`, `get_sanity_damage_multiplier(int, int = 100, bool = false) -> float`.

#### `CombatCard` (`systems/combat/combat_card.gd`)
- **Métodos**: `to_dict() -> Dictionary`, `CombatCard.create_default_equipment_bar() -> Array[CombatCard]` (5 equipamentos analógicos: `.38`, `Lanterna Analógica`, `Barra de Ferro`, `Kit de Extração`, `Recarregar / Firmar Fôlego`), `CombatCard.create_default_deck() -> Array[CombatCard]` (alias).

#### `CombatEnemy` (`systems/combat/combat_enemy.gd`)
- **Métodos**: `is_alive() -> bool`, `is_stunned() -> bool`, `is_disoriented() -> bool`, `apply_interaction(int, int, int, bool, float = 1.0, bool = false, bool = false, bool = false) -> Dictionary`, `apply_damage(int, int, bool, float = 1.0) -> Dictionary` (wrapper legado), `tick_turn_statuses()`, `mark_extracted()`, `to_dict() -> Dictionary`, `CombatEnemy.create_sporling_worker(String)`, `CombatEnemy.create_carapace_stalker(String)`.

#### `CombatManager` (`systems/combat/combat_manager.gd`)
- **Sinais**: `combat_started(Dictionary)`, `turn_changed(int, int, Dictionary)`, `action_resolved(Dictionary)`, `combat_ended(bool, Dictionary)`.
- **Métodos**: `set_combat_context(MentalSkills = null, InventoryManager = null)`, `start_combat(PlayerStats, Array[CombatEnemy], Array[CombatCard] = []) -> Dictionary`, `stop_combat()`, `is_active() -> bool`, `get_state() -> int`, `get_turn_number() -> int`, `get_ammo() -> int`, `get_max_ammo() -> int`, `is_steady_aim_active() -> bool`, `get_effective_max_ap() -> int`, `get_alive_enemies() -> Array[CombatEnemy]`, `get_enemy_by_id(String) -> CombatEnemy`, `get_deck() -> Array[CombatCard]`, `get_card_by_index(int) -> CombatCard`, `execute_fps_shot(int, Dictionary) -> Dictionary`, `play_card(int, String = "", bool = false, float = 0.0, int = -1) -> Dictionary`, `execute_external_card(CombatCard, String = "", bool = false, float = 0.0, int = -1) -> Dictionary`, `end_player_turn() -> Dictionary`, `get_state_snapshot() -> Dictionary`.

#### `EnemyTarget3D` (`systems/combat/enemy_target_3d.gd`) & `FpsAimCaster` (`systems/combat/fps_aim_caster.gd`)
- `EnemyTarget3D`: `bind_enemy(CombatEnemy, Color)`, `ensure_rig_built()`, `sync_from_enemy()`, `get_body_world_center() -> Vector3`, `get_weak_point_world_center() -> Vector3`.
- `FpsAimCaster`: `cast_from_camera(Camera3D, float = 40.0, Array[RID] = []) -> Dictionary`, `cast_ray(World3D, Vector3, Vector3, float = 40.0, Array[RID] = []) -> Dictionary`.

#### `CombatHUD` (`ui/combat_hud.gd`)
- **Sinais**: `card_button_pressed(int)`, `end_turn_button_pressed`, `toggle_combat_button_pressed`.
- **Métodos**: `ensure_ui_built()`, `update_from_snapshot(Dictionary)`, `update_aim_indicator(Dictionary)`, `get_displayed_combat_state() -> Dictionary`, `press_card_button(int) -> bool`, `press_end_turn_button() -> bool`.

### Ciclo 3 + Alinhamento Criativo #6 (Investigação, 12 Skills Contaminadas e Diálogo)

#### `MentalSkills` (`systems/investigation/mental_skills.gd`)
- **Sinais**: `skills_changed(snapshot: Dictionary)`
- **Enums**: `Category` (`INTELLECT`, `PSYCHE`, `PHYSIQUE`, `MOTORICS`).
- **12 Skills Canônicas + Aliases Legados (`LEGACY_SKILL_ALIASES`)**: `mycelium_trail`, `plague_taxonomy`, `ash_memory`, `pack_scent`, `hive_hum`, `badge_voice`, `subsoil_breath`, `carapace_and_bone`, `chemical_thirst`, `lantern_reflex`, `surgical_hand`, `shadow_step`. `apply_dict()` dá precedência à chave canônica; `to_dict()` exporta somente chaves canônicas (mantendo saves `v1/v2/v3` compatíveis sem bump de schema).
- **Métodos**: `get_all_skill_ids() -> Array[String]`, `resolve_skill_id(String) -> String`, `is_valid_skill(String) -> bool`, `get_skill_label(String) -> String`, `get_category_label(int) -> String`, `get_skills_in_category(int) -> Array[String]`, `get_sanity_check_penalty(int, int = 100) -> int`, `get_skill(String) -> int`, `set_skill(String, int) -> bool`, `check_passive(String, int, int = 100, int = 100) -> Dictionary`, `roll_active_check(String, int, int = 100, int = -1, int = 100) -> Dictionary`, `to_dict() -> Dictionary`, `apply_dict(Dictionary)`.

#### `ClueData` (`systems/investigation/clue_data.gd`) & `InvestigationJournal` (`systems/investigation/investigation_journal.gd`)
- **Sinais (`InvestigationJournal`)**: `clue_added(ClueData)`, `deduction_unlocked(Dictionary)`, `journal_reset`.
- **Métodos**: `register_clue_definition(ClueData) -> bool`, `register_deduction_recipe(Dictionary) -> bool`, `add_clue(ClueData) -> Dictionary`, `add_clue_by_id(String) -> Dictionary`, `has_clue(String) -> bool`, `has_deduction(String) -> bool`, `get_collected_clues() -> Array[ClueData]`, `get_collected_clue_ids() -> Array[String]`, `get_unlocked_deductions() -> Array[Dictionary]`, `get_unlocked_deduction_ids() -> Array[String]`, `combine_clues(String, String) -> Dictionary`, `clear_progress()`, `export_state() -> Dictionary`, `import_state(Array[String], Array[String])`.

#### `DialogueEngine` (`systems/dialogue/dialogue_engine.gd`)
- **Sinais**: `dialogue_started(Dictionary)`, `node_entered(Dictionary)`, `check_resolved(Dictionary)`, `dialogue_ended(String, Dictionary)`.
- **Métodos**: `configure(MentalSkills, PlayerStats, InvestigationJournal = null)`, `set_inventory_provider(InventoryManager)`, `start_dialogue(Dictionary) -> Dictionary`, `choose_option(int, int = -1) -> Dictionary`, `end_dialogue()`, `is_active() -> bool`, `get_flags() -> Dictionary`, `set_flags(Dictionary)`, `get_current_snapshot() -> Dictionary`.

#### `InvestigableObject3D`, `InteractionCaster` & `InvestigationHUD`
- `InvestigableObject3D` (`systems/investigation/investigable_object_3d.gd`): `configure(Dictionary)`, `ensure_rig_built()`, `set_interaction_enabled(bool)`, `get_world_center() -> Vector3` (camada de colisão isolada `2`, desligada durante combate).
- `InteractionCaster` (`systems/investigation/interaction_caster.gd`): `cast_from_camera(Camera3D, float = 4.5, Array[RID] = []) -> Dictionary`, `cast_ray(World3D, Vector3, Vector3, float = 4.5, Array[RID] = []) -> Dictionary`.
- `InvestigationHUD` (`ui/investigation_hud.gd`): `update_interaction_prompt(Dictionary)`, `update_dialogue_from_snapshot(Dictionary)`, `set_journal_visible(bool)`, `update_journal(MentalSkills, InvestigationJournal, int = 100)`, `set_journal_feedback(String)`, `is_modal_open() -> bool`, `close_all_modals()`, `get_displayed_state() -> Dictionary`, `press_dialogue_choice(int) -> bool`, `select_clue_for_deduction(String) -> bool`, `press_combine_button() -> bool`, `are_all_buttons_focus_none() -> bool`.

### Ciclo 4 (Geração Procedural Metroidvania, Encontros, Loot e Inventário)

#### `DungeonTypes`, `DungeonGenerator` & `ProceduralRoomBuilder` (`systems/roguelike/`)
- `DungeonGenerator`: `generate(seed_value: int, room_count: int = 6) -> Dictionary`, `verify_connectivity(dungeon: Dictionary) -> Dictionary`.
- `ProceduralRoomBuilder`: `build_room(room_data: Dictionary) -> Node3D`.

#### `EncounterDirector` & `LootTable` (`systems/roguelike/`)
- `EncounterDirector`: `evaluate_room_entry(room_data: Dictionary, base_seed: int, step_index: int, already_cleared: bool = false) -> Dictionary`, `reset_cooldown()`.
- `LootTable`: `populate_default_catalog(InventoryManager)`, `roll_room_loot(room_type: int, loot_seed: int, count: int = 1) -> Array[Dictionary]`.

#### `ItemData` & `InventoryManager` (`systems/roguelike/`)
- **Sinais (`InventoryManager`)**: `inventory_changed(Array[Dictionary])`, `item_used(Dictionary)`, `item_combined(Dictionary)`.
- **Métodos**: `register_item_definition(ItemData) -> bool`, `register_combine_recipe(Dictionary) -> bool`, `add_item(String, int = 1) -> Dictionary`, `remove_item(String, int = 1) -> Dictionary`, `has_item(String, int = 1) -> bool`, `get_item_count(String) -> int`, `get_item_definition(String) -> ItemData`, `get_all_items() -> Array[Dictionary]`, `use_item_in_world(String, PlayerStats) -> Dictionary`, `use_item_in_combat(String, CombatManager, String = "") -> Dictionary`, `combine_items(String, String) -> Dictionary`, `clear_inventory()`, `export_state() -> Dictionary`, `import_state(Dictionary)`.

#### `RoguelikeHUD` (`ui/roguelike_hud.gd`)
- **Sinais**: `inventory_toggle_requested`, `map_toggle_requested`, `use_item_requested(String)`, `combine_items_requested(String, String)`, `enter_or_exit_dungeon_requested`, `navigate_room_requested(String)`.
- **Métodos**: `ensure_ui_built()`, `set_inventory_visible(bool)`, `set_map_visible(bool)`, `update_inventory(InventoryManager, bool = false)`, `update_map(Dictionary, String, Array[String], Array[String])`, `set_inventory_feedback(String)`, `set_map_feedback(String)`, `is_modal_open() -> bool`, `close_all_modals()`, `get_displayed_state() -> Dictionary`, `select_item_for_combine(String) -> bool`, `press_combine_items_button() -> bool`, `press_use_item_button(String) -> bool`, `press_exit_button(String) -> bool`, `are_all_buttons_focus_none() -> bool`.

### Ciclo 5 (Estados do Mundo, Localização Híbrida e Save v4 — Issue `#7`)

#### `WorldTypes`, `WorldClock`, `WorldStateManager` & `WorldAtmosphereApplier` (`systems/world/`)
- `WorldTypes`: enums `TimeBlock` (`MORNING..LATE_NIGHT`), `DayPeriod` (`DAY`, `NIGHT`), `DistrictState` (`NORMAL`, `WARNING`, `CORRUPTED`), `VisualQuadrant`; catálogo dos 6 distritos de Ashpine e `get_visual_profile(period, district_state) -> Dictionary` (paletas hex + *distance fog* `18m / 10m / 10m / 6m` de `ART_DIRECTION.md` §3).
- `WorldClock`: `get_day_number() -> int`, `get_block() -> int`, `get_period() -> int`, `get_night_cycles_elapsed() -> int`, `advance_blocks(int, String = "") -> Dictionary`, `rest_until_next_period(String = "") -> Dictionary`, `to_dict() -> Dictionary`, `apply_dict(Dictionary) -> Dictionary`.
- `WorldStateManager`: `travel_to_district(String) -> Dictionary` (`+1 bloco` inter-distrito, `0` intra-distrito), `record_minor_action(String = "") -> Dictionary` (`0 blocos`), `on_combat_completed() -> Dictionary`, `on_synthesis_session_completed() -> Dictionary`, `on_procedural_wing_explored(String = "") -> Dictionary`, `rest_at_hub(String, PlayerStats) -> Dictionary`, `trigger_district_warning(String) -> Dictionary` (boletim Rádio AM + trava 1 ciclo noturno), `promote_district_to_corrupted(String) -> Dictionary`, `get_procedural_seed_for_district(String) -> int`, `export_state() -> Dictionary`, `import_state(Dictionary) -> Dictionary`.
- `WorldAtmosphereApplier`: `apply_to_room(Node, Dictionary) -> Dictionary` e `count_world_environments(Node) -> int` (reutiliza 1 único `WorldEnvironment`, 0 órfãos).

#### `LocalizationManager` (`systems/localization/localization_manager.gd`) & `locales/`
- **Sinais**: `locale_changed(new_locale: String)`
- **Códigos Canônicos**: `["pt-BR", "en", "fr", "jp", "es"]` (carregamento dinâmico de `res://locales/ui_strings.csv` no `TranslationServer` sem alterar `project.godot`, com normalização interna `pt-BR → pt_BR` e `jp → ja`, mais `res://locales/<lang>/narrative.json`).
- **Fallback Fail-Closed**: `idioma_ativo → en → pt-BR → "[MISSING:" + key + "]"`.
- **Métodos**: `load_all(String, String) -> Dictionary`, `set_locale(String) -> Dictionary`, `get_locale() -> String`, `tr_ui(String) -> String`, `tr_narrative(String) -> String`, `tr_narrative_for_sanity(String, int, int = 100) -> String`, `get_ui_keys_for_locale(String) -> Array[String]`, `get_narrative_keys_for_locale(String) -> Array[String]`.

#### `WorldHUD` (`ui/world_hud.gd`) & Persistência v4 (`SaveSchemaMigrator` / `SaveSlotData`)
- `WorldHUD`: segunda linha topo-direito (`offset_top = 56.0`, zero colisão com `GameHUD`), todos os botões com `FOCUS_NONE`, seletor de idioma em tempo real, gestão dos 6 distritos, descanso no Hub e visor da Rádio AM 91.4.
- `SaveSchemaMigrator`: pipeline fail-closed `v1 → v2 → v3 → v4` (`TARGET_SCHEMA_VERSION = 4`), persistindo `locale` e `world_state` com quick-load v4 transacional em `scenes/main.gd`.

### Demo MVP — Frente A (4 Salas-Âncora Reais, `InteractiveDoor3D`, Game Feel & Fluxo Ato 1 — Issue `#9`)

#### `InteractiveDoor3D` (`systems/world/interactive_door_3d.gd`) & `TransitionFadeOverlay` (`ui/transition_fade_overlay.gd`)
- **Anatomia 3D**: batente recuado (`0.25m × 1.3m × 2.3m`), folha central usando `env_door_wood_analog.png` / `env_door_metal_coop.png` com `BaseMaterial3D.TEXTURE_FILTER_NEAREST`, maçaneta metálica, arandela âmbar opcional e zero `Label3D` flutuantes.
- **Estados (`DoorState`)**: `OPEN_INTRA` (`0 blocos`, fade *yohaku* `0.35s`), `OPEN_INTER` (`+1 bloco`, fade *yohaku* `0.45s`), `LOCKED_KEY` (auto-destranca se possuir `required_key_id`), `LOCKED_MIASMA` (`-5 Sanidade` + recuo físico seguro via `move_and_slide()`), `LOCKED_CLOSED` (e suporte a `day_only_shop` / `rest_motel`).
- **Isolamento físico**: colisão em camada `2` (`InteractionCaster` estendido aditivamente com `door_id`/`door_state`), desativada automaticamente durante combate (`PLAYER_TURN`/`ENEMY_TURN`/`VICTORY`/`DEFEAT`) e bloqueada com qualquer modal/diálogo aberto.

#### 4 Salas-Âncora Reais (`levels/demo_rooms/`)
- `DemoRoomAssets`: carregador centralizado dos 11 PNGs de ambiente e 5 sprites billboard de `res://assets/final/` sempre com `TEXTURE_FILTER_NEAREST`, folhagens X-plane `ALPHA_SCISSOR` e iluminação exclusiva por bolsões `SpotLight3D` âmbar + `AmbientLight` baixa (`0.18–0.24`, zero `OmniLight3D` branca central, zero `Label3D`, 1 `WorldEnvironment`).
- `MainStreetBuilder` (`ashpine_main_street`, `district_1`, `"asphalt"`): `44m × 18m` com as 4 fachadas oficiais (*Pinecrest Motel* com descanso `REST_LOCATION_MOTEL`, *The Rusty Lantern*, *Delgado's General Store* fechada à noite/aberta de dia, *Posto Médico da Serra*), Portão da Cooperativa (`coop_keys → district_2`) e Passagem da Trilha (`rural_map → district_4`).
- `BarLocalBuilder` (`rusty_lantern_bar`, `district_1`, `"wood"`): `12m × 10m × 3.4m`, 4 vigas, janela *Engawa*, balcão em L (Rádio AM 91.4, Telefone de Disco do Cap. Miller), Bancada 1, Quarto de Descanso (`rest_at_hub(WorldTypes.REST_LOCATION_BAR, player_stats)`) e billboards reais de Martha, Clara e Xerife Graves.
- `CoopShedBuilder` (`coop_archive_shed`, `district_2`, `"concrete"`): `18m × 14m`, telhado 2 águas, 4 treliças, 3 janelas *clerestory*, divisória de vidro sujo, mesa oeste de triagem (`SortingTableWest`), pistas numéricas `74`/`09`/`13` (Jornal 1974, Manifesto Lote 09, Livro-Razão 13 nomes) + ralo escavado (`clue_drain_to_wells`), pickups `crowbar`/`extraction_kit` e armário trancado integrado a `CoopPadlockPuzzle` + `PadlockPuzzleOverlay` (`FOCUS_NONE`, dica falsa `"76"` em `Sanidade < 50%`, `-3 Sanidade` no erro sem travar o puzzle, libera `missing_persons_files` + `rural_map` + `district_2 WARNING`).
- `HillsideTrailBuilder` (`hillside_trail`, `district_4`, `"mud"`): corredor em S de `56m` com rampa física contínua `+4.0m`, `Nurse Log`, flora bioluminescente noturna (`spr_flora_night_biolum.png`), encontro real do Trabalhador Mutado Estágio 3 (`EnemyTarget3D.configure_billboard(spr_enemy_worker_stage3.png)`) e Barreira de Miasma no topo (`+4.0m`) exibindo `DemoEndingOverlay` (`FOCUS_NONE`).

#### Game Feel, Hooks Silenciosos de Áudio & Compatibilidade
- `PlayerController`: Lanterna na mão (`[F]` via `UnifiedInput.flashlight_toggle_pressed`, *sway* exponencial `0.06s`), *headbob* senoidal (`±0.035m`, desligado automaticamente durante mira FPS `.38`), sinal `footstep_triggered(surface_type)` e `apply_pushback()` respeitando `move_and_slide()`.
- `AudioHooksManager` (`systems/audio/audio_hooks_manager.gd`): consulta `ResourceLoader.exists("res://assets/final/audio/...")` com fallback `concrete → sfx_step_asphalt.ogg`, degradando silenciosamente (0 erros/warnings) enquanto os `.ogg` estiverem `pending`.
- `MainScene`: boot nativo em `ashpine_main_street` (`initial_scene_id`) preservando `test_room` e `secondary_room` no `SceneRouter`; `Tab` (`switch_room_pressed`) abre/fecha o Diário nas 4 salas Demo (pronto para Frente B `#10`) e preserva alternância `test_room ↔ secondary_room` no sandbox.

### Canon Master v4 — Patch 1 (Dados, Lore, Cadeado `74-09-13`, Rituais, Dedução 3 Pistas & L10N — Issue `#12`)

- **Cadeado `74-09-13` (`CoopPadlockPuzzle` / `PadlockPuzzleOverlay`):** migrado de `84-07-TK` para 3 discos numéricos (`Ano 74`, `Lote 09`, `Total 13`), preservando dica contaminada *Actéon* (`"76"` em Sanidade `< 50%`) sem alterar a combinação válida; `MainScene.try_solve_coop_padlock()` aplica `-3 Sanidade` em tentativa incorreta mantendo `CoopPadlockPuzzle` `RefCounted` puro e rejogável.
- **Dedução de 3 Pistas & Efeito *Letes* (`InvestigationJournal` / `InvestigationHUD`):**
  - `combine_clue_list(clue_ids: Array[String]) -> Dictionary`: aceita receitas de 2 ou 3 pistas independentes da ordem, falhando fail-closed para tamanho `< 2` ou `> 3` (`INVALID_CLUE_COUNT`) e preservando os códigos legados (`EMPTY_CLUE_ID`, `CANNOT_COMBINE_SAME_CLUE`, `CLUE_NOT_COLLECTED:<id>`, `NO_DEDUCTION_MATCH`); `combine_clues(a, b)` permanece intacto delegando para a nova API.
  - `erase_recent_deductions(count: int = 1) -> Array[String]` + sinal `deduction_erased(deduction_id: String)`: trata `count <= 0` como no-op (`[]`), remove as deduções mais recentes permitindo reconstrução posterior ao recombinar pistas; disparado tanto por `DialogueEngine` (`erase_recent_deductions`) quanto pelo uso de `whiskey_flask` no mundo em `MainScene` (fail-safe, mantendo `InventoryManager` desacoplado).
- **Itens de Ritual, Munição `.38` (`2+4`) & Roteiro Ato 1 v4 (`LootTable`, `DialogueEngine`, `Act1DemoData`):**
  - Registrados `chewing_gum` (`+5 Sanidade`, 1x no kit inicial), `coffee_cup` (café com 2,5 colheres de açúcar, `+8 Sanidade`, `+15 Stamina`), `ammo_38_cartridge` (`2` no Sedã + `4` na Delegacia = `6`) e `whiskey_flask` (`+15 Sanidade` + *Letes*).
  - `DialogueEngine` ganhou suporte aditivo a `grant_items` (com quantidade) e `erase_recent_deductions` em escolhas/nós.
  - `Act1DemoData` alinhado às Cenas 1–5 de `DIALOGUES/demo_ato1_completo.md` (incluindo escolha `[PTSD: 15→0]` vs. `[UÍSQUE / LETES]`, variantes *Actéon* `< 50%`, novas pistas `clue_delayed_postmark`, `clue_dream_buzz`, `clue_precinct_truck_permits`, `clue_thursday_trucks`, `clue_capital_omission`, `clue_coop_drilling_news/chemical_batch/ledger_names`, `clue_drain_to_wells`, dedução de 3 pistas `deduction_mines_origin` e retenção silenciosa das IDs legadas `clue_coop_lot_84/07/tk` no catálogo para retrocompatibilidade de saves v4 pré-Patch 1 sem bump de `schema_version = 4`).
- **L10N Híbrida 100% Paridade:** `locales/ui_strings.csv` expandido para 89 chaves e os 5 `locales/{pt-BR,en,fr,jp,es}/narrative.json` expandidos para 63 chaves com 100% de paridade, zero strings vazias e fallback `[MISSING:<key>]`.

### Canon Master v4 — Patch 2 / Frente B (Combate Tempo Real *Sulfur* & Redesign UI/UX v2.0 — Issue `#10`)

- **Combate Tempo Real estilo *Sulfur* (`systems/combat/`, SEM turnos e SEM AP):**
  - `CombatTypes`: `CombatState` (`INACTIVE`, `ACTIVE`, `VICTORY`, `DEFEAT`), `WeaponSlot` (`REVOLVER_38 = 0`, `FLASHLIGHT = 1`, `CROWBAR = 2`, `EXTRACTION_KIT = 3`), `EnemyAIState` (`IDLE..DEAD`) e `GORE_COLOR_HEX = "#6B1D24"`.
  - `CombatEnemy`: IA determinística `step_ai(delta, player_pos, swarm_bonus_active)` respeitando `stop_distance` (`1.65m–1.7m` < `attack_range` `2.25m–2.3m`), `WINDUP` telegrafado cancelável por *stagger*/stun, temporizadores contínuos em segundos e `gore_triggered` em ponto fraco/corrosão/abate.
  - `CombatManager`: loop contínuo `step(delta, player_pos)` (100% `RefCounted` puro), `.38` (`2` iniciais + recarga manual `[R]` consumindo `ammo_38_cartridge` com multiplicador `SanityRules.get_reload_duration_multiplier()` `1.0x / 1.2x / 1.5x`), corpo a corpo `Barra de Ferro` (`18 Stamina`, cancela `WINDUP`), esquiva lateral com i-frames (`22 Stamina`, `0.28s`, regen contínua após `0.75s`), uso rápido `[Q]` de *Phármakon* via `InventoryManager` fail-closed, extração contínua `[Segurar E]` (`1.8s` + `surgical_hand` em `< 50%`) e Contagem PTSD `[Segurar C]` (`15→0`, `+12 Sanidade` + foco calmo `10s`, **sem apagar deduções**).
  - `UnifiedInput` & `PlayerController`: `[C]` dedicado a PTSD hold, `[F8]` (+ menu `ESC` em sandbox) preservando `combat_toggle_pressed`, `[R]` exclusivo para recarga, `[Q]` *Phármakon*, `[Shift]/[Espaço]` esquiva (ignorada com modais abertos), `[K]` aba 12 Vozes, `apply_dodge_impulse()` via `move_and_slide()` e zoom de diálogo `FOV 75° → 62°` com reset imediato em pausa/load/saída.
- **Redesign UI/UX v2.0 (`ui/`, 100% `FOCUS_NONE`, 10 PNGs finais `TEXTURE_FILTER_NEAREST`):**
  - **Zero `Label3D` flutuantes** (`InvestigableObject3D`, `EnemyTarget3D`, `ProceduralRoomBuilder`) e zero barra fixa de debug (guia de controles movido para `PauseMenuOverlay` `[ESC]`, que pausa estritamente `combat_manager.step(delta)`).
  - `GameHUD`: tela contínua sem barra de AP — Relógio/Local topo-esquerdo, Ficha Policial (HP/Stamina/Sanidade + badge Hiperoxigenação/Filtro), Barra Rápida *Sulfur* + Tambor físico `.38`, Retículo Dinâmico (`ui_reticle_sheet.png` `80×16`), Arco Circular de Extração, Overlay PTSD `15→0`, toast temporário `4s` e Viewmodels 2D (`vm_*.png` `256×256`) com *sway*/*headbob*/coice.
  - `DetectiveNotebookUI`: menu único (`ui_notebook_paper.png` tileable) com 4 abas (`[J]` Dedução 2–3 pistas + manchas *Letes*, `[I]` Pasta `4×4` + Equipar `[Q]` + modo Bancada, `[M]` Mapa 20 locais + 6 distritos + Confiança Comunitária + Idioma em tempo real, `[K]` 12 Vozes + `por_john_mercer.png`), bloqueado durante combate `ACTIVE`. (`roguelike_hud.gd` e `world_hud.gd` preservados sem deleção fora da composição ativa.)
  - `InvestigationHUD`: Diálogo Noir com retratos `por_*.png` `128×128` em moldura polaroid e coluna lateral de passivas (`[ACTÉON]` `< 50%`).
  - `RetroPostProcessOverlay`: shader `canvas_item` leve (Bayer 4×4 + granulação + vinheta Sanidade + *gore* `#6B1D24` + alívio *yohaku*) 100% compatível com `gl_compatibility` e `--headless --rendering-driver dummy`.
- **Save `schema_version = 4` mantido sem bump** (tolerando chaves legadas `ap`/`max_ap` em JSONs `v1–v4`).

### Canon Master v4 — Patch 3 (Tempo Híbrido, Motel Hub, Delegacia 3 Rotas, Entrada das Minas & Minigames Comunitários — Issue `#13`)

- **Tempo Híbrido (`systems/world/`):**
  - `WorldClock`: minutos do dia (`0..1439`, âncoras `MORNING 06:00`, `AFTERNOON 12:00`, `DUSK 18:00`, `LATE_NIGHT 23:00`), `step_realtime(delta, paused)` determinístico (`0.25 min` de jogo por segundo real, fail-closed `INVALID_REALTIME_DELTA` para `delta` não finito/negativo), `get_formatted_time()` (`HH:MM`), `block_to_start_minutes()`/`minutes_to_block()` estáticos; saltos por ação/transição (`advance_blocks`) sincronizam os minutos.
  - `WorldStateManager`: `step_realtime()` (pausado em diálogos, Caderno, Pausa, cadeado, Minigames e combate pela `MainScene`), `on_minigame_completed(id)` (+1 bloco), **Confiança Comunitária** (`bar_motel`, `clara`, `precinct`, `general_store`; padrão `50`, clamp `0..100`, sinal `community_trust_changed`, fail-closed em chave desconhecida).
  - Nova campanha inicia em `AFTERNOON` · `17:45` (Cena 1 no Sedã); migração de saves legados `v1–v3` preserva `MORNING`.
- **Minigames comunitários (`RefCounted` puro + overlays `FOCUS_NONE`):**
  - `CharcoalFilterMinigame` (Motel, Quarto 4): ordem `Malha → Carvão → Tecido` + 2 grampos, `step(delta)` com `is_finite()`; recompensa `golden_bough_filter` (badge HUD `Filtro "Ramo de Ouro": ATIVO`), `+20 bar_motel`, vira para `DUSK 18:00`.
  - `GallonTriageMinigame` (Bar, com Clara): triagem sob lanterna, aprovação `≥ 4/5`; recompensa `coop_keys` + `clue_dream_buzz`, `+20 clara`.
  - Ambos integrados em `_is_any_modal_open`, `_can_capture_cursor`, bloqueio de inputs de combate/esquiva, pausa do relógio, `_close_all_modals`, `ESC` e reset de quick-load (`F6`/`F9`).
- **Salas (`levels/demo_rooms/`):** `motel_hub_builder.gd` (Recepção + Quarto 4) e `precinct_builder.gd` (Delegacia com Rota A furtiva `shadow_step`, Rota B social `badge_voice`, Rota C força `crowbar` `-5 precinct` + Sala de Evidências com `+4 ammo_38_cartridge` e `clue_precinct_truck_permits`, **zero soft-lock**); `main_street_builder.gd` conecta Sedã/Motel/Delegacia; `hillside_trail_builder.gd` evolui para **Entrada das Minas Abandonadas** (vagonetas, trilhos, arco do túnel, Casulo pulsando → encerramento da demo).
- **`InteractiveDoor3D.required_deduction_id`:** `door_trail_east` exige estritamente `deduction_mines_origin` via `InvestigationJournal` (`rural_map` mantido no `LootTable` apenas para retrocompatibilidade).
- **Save `schema_version = 4` mantido:** campos opcionais `minutes_in_day` (`0..1439`) e `community_trust` validados fail-closed em `SaveSchemaMigrator`, com padrões quando ausentes.

---

## 5. Convenções de Código

- Identificadores em **inglês**; comentários e documentação em **português**.
- `snake_case` para variáveis, funções e arquivos; `CamelCase` para classes (`class_name`) e nomes de nós.
- Tipagem estática explícita em assinaturas e variáveis locais sempre que aplicável.
- Uso de `renderer/rendering_method = "gl_compatibility"` para compatibilidade entre PC, Android e execução headless em CI sem GPU.
