extends GutTest

## Testes de integração 3D e fluxo completo do Ciclo 3:
## - InvestigableObject3D em camada isolada (layer 2), sem bloquear FpsAimCaster durante combate.
## - InteractionCaster detectando objetos vinculados e ignorando sem vínculo/desabilitados.
## - InvestigationHUD com todos os botões usando focus_mode = FOCUS_NONE (hardening 21e587f).
## - MainScene: travamento de WASD em combate (look livre), travamento de WASD+look em diálogo/diário,
##   e persistência v2 (skills, clues, deductions, dialogue_flags) no quick-save/quick-load.

const TEST_SAVE_DIR: String = "user://gut_integration_cycle3_saves"

var _main: MainScene = null


func before_each() -> void:
	_main = MainScene.new()
	_main.initial_scene_id = MainScene.SCENE_TEST_ROOM
	add_child_autofree(_main)
	_main.save_manager = SaveManager.new(TEST_SAVE_DIR, 3)
	_clean_saves()


func after_each() -> void:
	_clean_saves()
	await get_tree().process_frame


func test_investigable_raycast_and_combat_isolation_do_not_block_fps_aim() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame

	# 1) Fora de combate, InteractionCaster detecta o objeto investigável de micélio.
	var mycelium_node: InvestigableObject3D = _main.investigables_container.find_child(
		"Investigable_obj_mycelium", true, false
	) as InvestigableObject3D
	assert_not_null(mycelium_node)

	_main.player.set_spawn_position(Vector3(-2.5, 0.1, 1.0), 0.0)
	_main.player.get_camera().look_at(mycelium_node.get_world_center(), Vector3.UP)
	await get_tree().physics_frame

	var cast_ok: Dictionary = InteractionCaster.cast_from_camera(_main.player.get_camera())
	assert_true(bool(cast_ok["hit"]), "InteractionCaster deve detectar o objeto investigável fora de combate.")
	assert_eq(str(cast_ok["investigable_id"]), "obj_mycelium")

	# Interagir (E) deve coletar a pista mycelium_sample no diário.
	_main.unified_input.interact_pressed.emit()
	assert_true(_main.investigation_journal.has_clue("mycelium_sample"))

	# 2) Ao iniciar combate em PLAYER_TURN: WASD entra no modo Stamina por metro, câmera FPS fica livre e colisões investigáveis desligam.
	_main.unified_input.combat_toggle_pressed.emit()
	assert_true(_main.player.is_stamina_movement_mode(), "Em PLAYER_TURN, movimento em 1ª pessoa deve consumir Stamina.")
	assert_false(_main.player.is_movement_locked(), "Em PLAYER_TURN com modais fechados, reposicionamento deve estar liberado.")
	assert_false(_main.player.is_look_locked(), "Combate deve manter a mira FPS livre.")
	await get_tree().physics_frame

	# Coloca a câmera olhando direto para o objeto investigável — não deve ser detectado em combate.
	_main.player.get_camera().look_at(mycelium_node.get_world_center(), Vector3.UP)
	var cast_in_combat: Dictionary = InteractionCaster.cast_from_camera(_main.player.get_camera())
	assert_false(bool(cast_in_combat["hit"]), "Objetos investigáveis devem ter colisão desabilitada durante combate.")

	# Objeto sem vínculo também nunca deve ser atingido pelo raycast.
	var unbound: InvestigableObject3D = InvestigableObject3D.new()
	add_child_autofree(unbound)
	unbound.global_position = Vector3(0.0, 0.0, -2.0)
	await get_tree().physics_frame
	_main.player.get_camera().look_at(unbound.get_world_center(), Vector3.UP)
	assert_false(bool(InteractionCaster.cast_from_camera(_main.player.get_camera())["hit"]))


func test_modals_lock_movement_and_look_and_hud_buttons_disable_focus() -> void:
	# Abre o diário (J): trava WASD e pausa câmera FPS.
	_main.unified_input.journal_toggle_pressed.emit()
	assert_true(bool(_main.investigation_hud.get_displayed_state()["journal_visible"]))
	assert_true(_main.player.is_movement_locked(), "Diário aberto deve travar WASD.")
	assert_true(_main.player.is_look_locked(), "Diário aberto deve pausar rotação de câmera.")
	assert_true(
		bool(_main.investigation_hud.get_displayed_state()["all_buttons_focus_none"]),
		"Todos os botões do InvestigationHUD devem usar FOCUS_NONE."
	)

	# Fecha o diário (J): destrava WASD e câmera FPS.
	_main.unified_input.journal_toggle_pressed.emit()
	assert_false(bool(_main.investigation_hud.get_displayed_state()["journal_visible"]))
	assert_false(_main.player.is_movement_locked())
	assert_false(_main.player.is_look_locked())


func test_v2_quick_save_and_quick_load_restore_skills_clues_deductions_and_flags() -> void:
	# Modifica skills, coleta 2 pistas, faz uma dedução via HUD e grava flag narrativa.
	_main.mental_skills.set_skill("logic", 7)
	_main.investigation_journal.add_clue_by_id("mycelium_sample")
	_main.investigation_journal.add_clue_by_id("torn_note")
	_main.dialogue_engine.set_flags({"survivor_cooperated": true})

	_main.unified_input.journal_toggle_pressed.emit()
	assert_true(_main.investigation_hud.select_clue_for_deduction("mycelium_sample"))
	assert_true(_main.investigation_hud.select_clue_for_deduction("torn_note"))
	assert_true(_main.investigation_hud.press_combine_button())
	assert_true(_main.investigation_journal.has_deduction("thermal_vulnerability"))

	# Quick-save (F5)
	_main.unified_input.quick_save_pressed.emit()

	# Zera estado em memória e mantém o diário aberto para validar fechamento no load.
	_main.mental_skills.set_skill("logic", 2)
	_main.investigation_journal.clear_progress()
	_main.dialogue_engine.set_flags({})
	assert_false(_main.investigation_journal.has_clue("mycelium_sample"))

	# Quick-load (F9) deve restaurar todo estado v2 e fechar modais abertos.
	_main.unified_input.quick_load_pressed.emit()
	assert_false(_main.investigation_hud.is_modal_open(), "Quick-load deve fechar modais de investigação.")
	assert_eq(_main.mental_skills.get_skill("logic"), 7)
	assert_true(_main.investigation_journal.has_clue("mycelium_sample"))
	assert_true(_main.investigation_journal.has_clue("torn_note"))
	assert_true(_main.investigation_journal.has_deduction("thermal_vulnerability"))
	assert_true(bool(_main.dialogue_engine.get_flags().get("survivor_cooperated", false)))


func test_investigation_hud_clears_stale_dialogue_and_journal_state_on_close() -> void:
	# 1) Inicia diálogo com interjeições passivas e depois encerra.
	_main.mental_skills.set_skill("perception", 5)
	_main.dialogue_engine.start_dialogue(SampleCaseData.build_survivor_dialogue())
	assert_true(bool(_main.investigation_hud.get_displayed_state()["dialogue_visible"]))
	assert_gt((_main.investigation_hud.get_displayed_state()["interjections"] as Array).size(), 0)

	_main.dialogue_engine.end_dialogue()
	var after_dlg: Dictionary = _main.investigation_hud.get_displayed_state()
	assert_false(bool(after_dlg["dialogue_visible"]))
	assert_eq(str(after_dlg["speaker_text"]), "", "speaker_text deve ser limpo ao encerrar diálogo.")
	assert_eq(str(after_dlg["dialogue_text"]), "", "dialogue_text deve ser limpo ao encerrar diálogo.")
	var interj_box: VBoxContainer = _main.investigation_hud.find_child("InterjectionsVBox", true, false) as VBoxContainer
	assert_eq(interj_box.get_child_count(), 0, "InterjectionsVBox deve remover rótulos antigos ao fechar diálogo.")

	# 2) Seleciona pista no Diário, define feedback e fecha via set_journal_visible(false) / close_all_modals().
	_main.investigation_journal.add_clue_by_id("mycelium_sample")
	_main.investigation_hud.set_journal_visible(true)
	assert_true(_main.investigation_hud.select_clue_for_deduction("mycelium_sample"))
	_main.investigation_hud.set_journal_feedback("Feedback temporário")

	var clue_btn: Button = _main.investigation_hud.find_child("ClueBtn_mycelium_sample", true, false) as Button
	assert_not_null(clue_btn)
	assert_true(clue_btn.text.begins_with("[X] "))

	_main.investigation_hud.set_journal_visible(false)
	assert_true(
		clue_btn.text.begins_with("[ ] "),
		"Fechar o Diário deve resetar visualmente o prefixo [X] dos botões de pista para [ ]."
	)

	_main.investigation_hud.close_all_modals()
	assert_eq(
		str(_main.investigation_hud.get_displayed_state()["feedback_text"]),
		"",
		"close_all_modals deve limpar feedback_text obsoleto (ex.: antes de quick-load)."
	)


func _clean_saves() -> void:
	if _main == null or _main.save_manager == null:
		return
	for slot_id: int in range(1, 4):
		if _main.save_manager.slot_exists(slot_id):
			_main.save_manager.delete_slot(slot_id)
