extends GutTest

## Testes unitários do GameHUD v2.0 contínuo (UI_UX_SPEC v2.0 — Issue #10):
## - Ficha Policial (HP, Stamina, Sanidade) SEM barra de AP.
## - Retículo Dinâmico (ui_reticle_sheet.png 80x16 NEAREST), Viewmodels 2D (vm_*.png NEAREST),
##   Barra Rápida Sulfur (Tambor ● ● ○ ○ ○ ○ [R]), Toast 4s e 100% FOCUS_NONE.

var _stats: PlayerStats = null
var _hud: GameHUD = null


func before_each() -> void:
	_stats = PlayerStats.new()
	_hud = GameHUD.new()
	add_child_autofree(_hud)
	_hud.bind_stats(_stats)


func test_hud_v2_displays_police_sheet_without_ap_and_loads_reticle_and_viewmodels() -> void:
	var values: Dictionary = _hud.get_displayed_values()
	assert_eq(values["hp_text"], "HP: 100 / 100")
	assert_eq(values["stamina_text"], "Stamina: 100 / 100")
	assert_eq(values["sanity_text"], "Sanidade: 100 / 100")
	assert_false(bool(values["has_ap_bar"]), "GameHUD v2.0 não pode exibir barra de AP.")
	assert_true(bool(values["reticle_has_texture"]), "Retículo dinâmico deve carregar ui_reticle_sheet.png.")
	assert_eq(int(values["reticle_filter"]), CanvasItem.TEXTURE_FILTER_NEAREST)
	assert_true(bool(values["viewmodel_has_texture"]), "Viewmodel 2D deve carregar vm_*.png.")
	assert_eq(int(values["viewmodel_filter"]), CanvasItem.TEXTURE_FILTER_NEAREST)
	assert_true(bool(values["all_buttons_focus_none"]), "Todos os botões do GameHUD devem usar FOCUS_NONE.")


func test_hud_updates_reactively_clamps_stats_and_updates_sulfur_bar_and_reticle() -> void:
	_stats.set_hp(65)
	_stats.set_stamina(-20)
	_stats.set_sanity(150)

	var values: Dictionary = _hud.get_displayed_values()
	assert_eq(values["hp_text"], "HP: 65 / 100")
	assert_eq(values["stamina_text"], "Stamina: 0 / 100")
	assert_eq(values["sanity_text"], "Sanidade: 100 / 100")

	_hud.update_sulfur_combat_state({
		"active_slot": CombatTypes.WeaponSlot.CROWBAR,
		"ammo": 2,
		"max_ammo": 6,
		"reserve_ammo": 4,
		"reloading": true,
		"reload_progress": 0.5,
		"equipped_pharmakon_id": "corrosive_chitin_serum",
		"equipped_pharmakon_count": 2,
		"ptsd_active": true,
		"ptsd_current_number": 11,
		"extraction_active": true,
		"extraction_progress": 0.6,
	}, "Soro Corrosivo")
	var sulfur_vals: Dictionary = _hud.get_displayed_values()
	assert_eq(int(sulfur_vals["viewmodel_slot"]), CombatTypes.WeaponSlot.CROWBAR)
	assert_string_contains(str(sulfur_vals["cylinder_text"]), "● ● ○ ○ ○ ○")
	assert_string_contains(str(sulfur_vals["cylinder_text"]), "Res: 4")
	assert_true(bool(sulfur_vals["reload_bar_visible"]))
	assert_true(bool(sulfur_vals["ptsd_overlay_visible"]))
	assert_eq(str(sulfur_vals["ptsd_overlay_text"]), "11...")
	assert_true(bool(sulfur_vals["extraction_active"]))

	# Retículo muda conforme contexto (porta trancada -> LOCK, combate -> FPS_CROSSHAIR).
	_hud.update_reticle_and_prompt(
		{"hit": true, "interaction_kind": "door", "door_state": InteractiveDoor3D.DoorState.LOCKED_KEY, "display_name": "Portão"},
		false
	)
	assert_eq(int(_hud.get_displayed_values()["reticle_frame"]), GameHUD.ReticleFrame.LOCK)
	_hud.update_reticle_and_prompt({}, true, {"hit": true, "enemy_id": "e1", "is_weak_point": true})
	assert_eq(int(_hud.get_displayed_values()["reticle_frame"]), GameHUD.ReticleFrame.FPS_CROSSHAIR)
	assert_string_contains(str(_hud.get_displayed_values()["target_info_text"]), "PONTO FRACO")


func test_hud_transient_toast_fades_after_4s_and_touch_overlay_toggles() -> void:
	_hud.show_toast("Slot 1 salvo com sucesso.", 4.0)
	_hud.set_touch_controls_visible(true)

	var values: Dictionary = _hud.get_displayed_values()
	assert_true(bool(values["toast_visible"]))
	assert_eq(values["status_text"], "Slot 1 salvo com sucesso.")
	assert_true(bool(values["touch_visible"]))

	_hud.step_visuals(4.2)
	assert_false(bool(_hud.get_displayed_values()["toast_visible"]), "Toast de 4s deve desaparecer automaticamente.")
