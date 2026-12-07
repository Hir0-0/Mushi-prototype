extends GutTest

## Testes unitários do HUD básico (GameHUD) e sua integração reativa com PlayerStats.
## Garante que HP, Stamina, Sanidade e AP são renderizados e atualizados corretamente.

var _stats: PlayerStats = null
var _hud: GameHUD = null


func before_each() -> void:
	_stats = PlayerStats.new()
	_hud = GameHUD.new()
	add_child_autofree(_hud)
	_hud.bind_stats(_stats)


func test_hud_displays_initial_static_values_for_all_resources() -> void:
	var values: Dictionary = _hud.get_displayed_values()
	assert_eq(values["hp_text"], "HP: 100 / 100")
	assert_eq(values["stamina_text"], "Stamina: 100 / 100")
	assert_eq(values["sanity_text"], "Sanidade: 100 / 100")
	assert_eq(values["ap_text"], "AP: 4 / 4")
	assert_eq(values["hp_value"], 100)
	assert_eq(values["stamina_value"], 100)
	assert_eq(values["sanity_value"], 100)
	assert_eq(values["ap_value"], 4)


func test_hud_updates_reactively_and_clamps_out_of_range_stats() -> void:
	_stats.set_hp(65)
	_stats.set_stamina(-20) # Deve ser limitado em 0
	_stats.set_sanity(150)  # Deve ser limitado em 100
	_stats.set_ap(2)

	var values: Dictionary = _hud.get_displayed_values()
	assert_eq(values["hp_value"], 65)
	assert_eq(values["hp_text"], "HP: 65 / 100")
	assert_eq(values["stamina_value"], 0)
	assert_eq(values["stamina_text"], "Stamina: 0 / 100")
	assert_eq(values["sanity_value"], 100)
	assert_eq(values["ap_value"], 2)
	assert_eq(values["ap_text"], "AP: 2 / 4")


func test_hud_status_message_and_touch_overlay_toggle() -> void:
	_hud.set_status_message("Slot 1 salvo com sucesso.")
	_hud.set_touch_controls_visible(true)

	var values: Dictionary = _hud.get_displayed_values()
	assert_eq(values["status_text"], "Slot 1 salvo com sucesso.")
	assert_true(values["touch_visible"], "Overlay de controles touch deve ficar visível quando ativado.")
