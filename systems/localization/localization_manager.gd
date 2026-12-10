class_name LocalizationManager
extends RefCounted

## Dono único da Localização Híbrida nos 5 idiomas oficiais (Ciclo 5 — Issue #7).
##
## Princípios REA + Ressalva 2 do Diretor/PO:
## - Expõe sempre os 5 códigos canônicos: ["pt-BR", "en", "fr", "jp", "es"] em get_locale(),
##   SaveSlotData.locale e caminhos res://locales/<lang>/narrative.json.
## - Carrega dinamicamente res://locales/ui_strings.csv via parser CSV RFC-4180 em GDScript e
##   registra objetos Translation no TranslationServer (normalizando pt-BR -> pt_BR e jp -> ja)
##   SEM alterar project.godot.
## - Carrega os JSONs narrativos por idioma (res://locales/<lang>/narrative.json) de forma fail-closed.
## - Fallback determinístico obrigatório: idioma_ativo -> en -> pt-BR -> "[MISSING:" + key + "]".

signal locale_changed(new_locale: String)

const DEFAULT_LOCALE: String = "pt-BR"
const DEFAULT_CSV_PATH: String = "res://locales/ui_strings.csv"
const DEFAULT_NARRATIVE_DIR: String = "res://locales"

const SUPPORTED_LOCALES: Array[String] = [
	"pt-BR",
	"en",
	"fr",
	"jp",
	"es",
]

const GODOT_LOCALE_MAP: Dictionary = {
	"pt-BR": "pt_BR",
	"en": "en",
	"fr": "fr",
	"jp": "ja",
	"es": "es",
}

var _current_locale: String = DEFAULT_LOCALE
var _ui_tables: Dictionary = {} # canonical_locale -> Dictionary(key -> String)
var _narrative_tables: Dictionary = {} # canonical_locale -> Dictionary(key -> String)
var _registered_translations: Array[Translation] = []
var _loaded: bool = false


func _init(auto_load: bool = true) -> void:
	for loc: String in SUPPORTED_LOCALES:
		_ui_tables[loc] = {}
		_narrative_tables[loc] = {}
	if auto_load:
		load_all(DEFAULT_CSV_PATH, DEFAULT_NARRATIVE_DIR)


func _notification(what: int) -> void:
	# Causa raiz (fix): remove traduções diretamente no PREDELETE sem invocar método em self
	# (em Godot 4.7 RefCounted com refcount 0 rejeita dispatch de método GDScript em PREDELETE).
	if what == NOTIFICATION_PREDELETE:
		for tr_obj: Translation in _registered_translations:
			if tr_obj != null:
				TranslationServer.remove_translation(tr_obj)
		_registered_translations.clear()


static func is_supported_locale(locale_code: String) -> bool:
	return SUPPORTED_LOCALES.has(locale_code)


static func get_supported_locales() -> Array[String]:
	return SUPPORTED_LOCALES.duplicate()


## Converte o código canônico do projeto para o código padronizado aceito pelo TranslationServer.
static func to_godot_locale(canonical_locale: String) -> String:
	if GODOT_LOCALE_MAP.has(canonical_locale):
		return str(GODOT_LOCALE_MAP[canonical_locale])
	if canonical_locale == "pt_BR" or canonical_locale == "ja":
		return canonical_locale
	return "pt_BR"


func get_locale() -> String:
	return _current_locale


func is_loaded() -> bool:
	return _loaded


## Carrega dinamicamente CSV de UI (registrando no TranslationServer) e os 5 JSONs narrativos
## de forma transacional (fail-closed sem mutar tabelas vivas nem TranslationServer em falha).
func load_all(
	csv_path: String = DEFAULT_CSV_PATH,
	narrative_dir: String = DEFAULT_NARRATIVE_DIR
) -> Dictionary:
	# Causa raiz (fix): valida CSV e os 5 JSONs antes de comitar qualquer mutação em cache/TranslationServer.
	var csv_res: Dictionary = _parse_ui_csv_tables(csv_path)
	if not bool(csv_res.get("ok", false)):
		return csv_res

	var json_res: Dictionary = _parse_narrative_json_tables(narrative_dir)
	if not bool(json_res.get("ok", false)):
		return json_res

	_ui_tables = csv_res["data"]["tables"] as Dictionary
	_narrative_tables = json_res["data"]["tables"] as Dictionary
	_register_ui_translations_in_server()
	_loaded = true
	_sync_translation_server_locale()
	return _ok({
		"locale": _current_locale,
		"ui_key_count": get_ui_keys_for_locale(DEFAULT_LOCALE).size(),
		"narrative_key_count": get_narrative_keys_for_locale(DEFAULT_LOCALE).size(),
	})


## Lê res://locales/ui_strings.csv, popula o cache interno e sincroniza com o TranslationServer.
func load_ui_csv(csv_path: String = DEFAULT_CSV_PATH) -> Dictionary:
	var parsed_res: Dictionary = _parse_ui_csv_tables(csv_path)
	if not bool(parsed_res.get("ok", false)):
		return parsed_res

	_ui_tables = parsed_res["data"]["tables"] as Dictionary
	_register_ui_translations_in_server()
	return _ok({"rows_parsed": int(parsed_res["data"]["rows_parsed"])})


## Lê e valida fail-closed res://locales/<lang>/narrative.json para os 5 idiomas suportados.
func load_narrative_jsons(narrative_dir: String = DEFAULT_NARRATIVE_DIR) -> Dictionary:
	var parsed_res: Dictionary = _parse_narrative_json_tables(narrative_dir)
	if not bool(parsed_res.get("ok", false)):
		return parsed_res

	_narrative_tables = parsed_res["data"]["tables"] as Dictionary
	return _ok({"locales_loaded": int(parsed_res["data"]["locales_loaded"])})


func _parse_ui_csv_tables(csv_path: String) -> Dictionary:
	if not FileAccess.file_exists(csv_path):
		return _fail("MISSING_CSV_FILE:" + csv_path)

	var file: FileAccess = FileAccess.open(csv_path, FileAccess.READ)
	if file == null:
		return _fail("CANNOT_OPEN_CSV_FILE:" + csv_path)
	var raw_text: String = file.get_as_text()
	file.close()

	if _has_unclosed_csv_quote(raw_text):
		return _fail("MALFORMED_CSV_UNCLOSED_QUOTE")

	var rows: Array = parse_csv_text(raw_text)
	if rows.is_empty():
		return _fail("EMPTY_CSV_FILE")

	var header: Array = rows[0] as Array
	if header.size() < 2 or str(header[0]).strip_edges() != "keys":
		return _fail("INVALID_CSV_HEADER")

	var col_to_locale: Dictionary = {} # col_idx -> canonical_locale
	for col: int in range(1, header.size()):
		var loc_name: String = str(header[col]).strip_edges()
		if is_supported_locale(loc_name):
			col_to_locale[col] = loc_name

	for req_loc: String in SUPPORTED_LOCALES:
		if not col_to_locale.values().has(req_loc):
			return _fail("MISSING_CSV_LOCALE_COLUMN:" + req_loc)

	var parsed_tables: Dictionary = {}
	for loc: String in SUPPORTED_LOCALES:
		parsed_tables[loc] = {}

	for r_idx: int in range(1, rows.size()):
		var row: Array = rows[r_idx] as Array
		if row.is_empty():
			continue
		var key: String = str(row[0]).strip_edges()
		if key.is_empty():
			continue
		for col_var: Variant in col_to_locale.keys():
			var col_idx: int = int(col_var)
			var loc_code: String = str(col_to_locale[col_idx])
			var val: String = str(row[col_idx]) if col_idx < row.size() else ""
			if not val.is_empty():
				(parsed_tables[loc_code] as Dictionary)[key] = val

	return _ok({"tables": parsed_tables, "rows_parsed": rows.size() - 1})


func _parse_narrative_json_tables(narrative_dir: String) -> Dictionary:
	var parsed_tables: Dictionary = {}
	for loc: String in SUPPORTED_LOCALES:
		var path: String = narrative_dir.path_join(loc).path_join("narrative.json")
		if not FileAccess.file_exists(path):
			return _fail("MISSING_NARRATIVE_JSON:" + path)

		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		if file == null:
			return _fail("CANNOT_OPEN_NARRATIVE_JSON:" + path)
		var raw_text: String = file.get_as_text()
		file.close()

		var parsed: Variant = JSON.parse_string(raw_text)
		if not (parsed is Dictionary):
			return _fail("INVALID_NARRATIVE_JSON:" + path)

		var src: Dictionary = parsed as Dictionary
		var clean_table: Dictionary = {}
		for k_var: Variant in src.keys():
			if not (k_var is String) or (k_var as String).is_empty():
				return _fail("INVALID_NARRATIVE_KEY:" + path)
			var v_var: Variant = src[k_var]
			if not (v_var is String):
				return _fail("INVALID_NARRATIVE_VALUE:" + str(k_var))
			var v_str: String = v_var as String
			if not v_str.is_empty():
				clean_table[k_var as String] = v_str
		parsed_tables[loc] = clean_table

	return _ok({"tables": parsed_tables, "locales_loaded": SUPPORTED_LOCALES.size()})


static func _has_unclosed_csv_quote(text: String) -> bool:
	var in_quotes: bool = false
	var idx: int = 0
	var length: int = text.length()
	if length > 0 and text.unicode_at(0) == 0xFEFF:
		idx = 1
	while idx < length:
		var ch: String = text.substr(idx, 1)
		if in_quotes:
			if ch == '"':
				if idx + 1 < length and text.substr(idx + 1, 1) == '"':
					idx += 2
					continue
				in_quotes = false
		elif ch == '"':
			in_quotes = true
		idx += 1
	return in_quotes


## Troca o idioma ativo em tempo real (aceita apenas os 5 códigos canônicos) e atualiza TranslationServer.
func set_locale(locale_code: String) -> Dictionary:
	if not is_supported_locale(locale_code):
		return _fail("UNSUPPORTED_LOCALE:" + locale_code)

	var changed: bool = _current_locale != locale_code
	_current_locale = locale_code
	_sync_translation_server_locale()
	if changed:
		locale_changed.emit(_current_locale)
	return _ok({"locale": _current_locale, "changed": changed})


## Resolve uma chave de UI com fallback determinístico: ativo -> en -> pt-BR -> "[MISSING:key]".
func tr_ui(key: String) -> String:
	return _resolve_from_tables(_ui_tables, key)


## Resolve uma chave narrativa JSON com fallback determinístico: ativo -> en -> pt-BR -> "[MISSING:key]".
func tr_narrative(key: String) -> String:
	return _resolve_from_tables(_narrative_tables, key)


## Resolve variante narrativa conforme Sanidade (SanityRules < 50% -> _acteon; >= 50% -> _lucid).
func tr_narrative_for_sanity(
	base_key: String,
	sanity: int,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY
) -> String:
	if base_key.is_empty():
		return "[MISSING:]"
	var suffix: String = "_acteon" if SanityRules.are_skills_unreliable(sanity, max_sanity) else "_lucid"
	var variant_key: String = base_key + suffix
	var resolved: String = _resolve_from_tables(_narrative_tables, variant_key)
	if not resolved.begins_with("[MISSING:"):
		return resolved
	# Se não houver sufixo específico, tenta a chave base antes de falhar explicitamente.
	var base_resolved: String = _resolve_from_tables(_narrative_tables, base_key)
	if not base_resolved.begins_with("[MISSING:"):
		return base_resolved
	return "[MISSING:" + variant_key + "]"


## Retorna todas as chaves carregadas no CSV para um idioma específico (útil para testes de paridade).
func get_ui_keys_for_locale(locale_code: String) -> Array[String]:
	return _extract_sorted_keys(_ui_tables, locale_code)


## Retorna todas as chaves carregadas no JSON narrativo para um idioma específico (testes de paridade).
func get_narrative_keys_for_locale(locale_code: String) -> Array[String]:
	return _extract_sorted_keys(_narrative_tables, locale_code)


## Remove traduções registradas desta instância no TranslationServer (evita resíduos entre testes).
func unregister_from_translation_server() -> void:
	for tr_obj: Translation in _registered_translations:
		if tr_obj != null:
			TranslationServer.remove_translation(tr_obj)
	_registered_translations.clear()


## Parser CSV RFC-4180 em GDScript puro (suporta aspas, vírgulas internas, "" e CRLF/LF).
static func parse_csv_text(text: String) -> Array:
	var rows: Array = []
	var current_row: Array = []
	var current_field: String = ""
	var in_quotes: bool = false
	var idx: int = 0
	var length: int = text.length()

	# Remove eventual BOM UTF-8 do início do arquivo.
	if length > 0 and text.unicode_at(0) == 0xFEFF:
		idx = 1

	while idx < length:
		var ch: String = text.substr(idx, 1)
		if in_quotes:
			if ch == '"':
				if idx + 1 < length and text.substr(idx + 1, 1) == '"':
					current_field += '"'
					idx += 2
					continue
				in_quotes = false
			else:
				current_field += ch
		else:
			if ch == '"':
				in_quotes = true
			elif ch == ",":
				current_row.append(current_field)
				current_field = ""
			elif ch == "\r":
				if idx + 1 < length and text.substr(idx + 1, 1) == "\n":
					idx += 1
				current_row.append(current_field)
				rows.append(current_row)
				current_row = []
				current_field = ""
			elif ch == "\n":
				current_row.append(current_field)
				rows.append(current_row)
				current_row = []
				current_field = ""
			else:
				current_field += ch
		idx += 1

	if not current_field.is_empty() or not current_row.is_empty():
		current_row.append(current_field)
		rows.append(current_row)

	return rows


func _resolve_from_tables(tables: Dictionary, key: String) -> String:
	if key.is_empty():
		return "[MISSING:]"

	var search_order: Array[String] = [_current_locale]
	if not search_order.has("en"):
		search_order.append("en")
	if not search_order.has(DEFAULT_LOCALE):
		search_order.append(DEFAULT_LOCALE)

	for loc: String in search_order:
		if tables.has(loc):
			var tbl: Dictionary = tables[loc] as Dictionary
			if tbl.has(key):
				var candidate: String = str(tbl[key])
				if not candidate.is_empty():
					return candidate

	return "[MISSING:" + key + "]"


func _register_ui_translations_in_server() -> void:
	unregister_from_translation_server()
	for loc: String in SUPPORTED_LOCALES:
		var tr_obj: Translation = Translation.new()
		tr_obj.locale = to_godot_locale(loc)
		var tbl: Dictionary = _ui_tables.get(loc, {}) as Dictionary
		for key_var: Variant in tbl.keys():
			var key_str: String = str(key_var)
			tr_obj.add_message(StringName(key_str), StringName(str(tbl[key_str])))
		TranslationServer.add_translation(tr_obj)
		_registered_translations.append(tr_obj)


func _sync_translation_server_locale() -> void:
	TranslationServer.set_locale(to_godot_locale(_current_locale))


func _extract_sorted_keys(tables: Dictionary, locale_code: String) -> Array[String]:
	var result: Array[String] = []
	if not tables.has(locale_code):
		return result
	var tbl: Dictionary = tables[locale_code] as Dictionary
	var raw_keys: Array = tbl.keys()
	raw_keys.sort()
	for k_var: Variant in raw_keys:
		result.append(str(k_var))
	return result


func _ok(data: Variant) -> Dictionary:
	return {"ok": true, "error": "", "data": data}


func _fail(error_code: String) -> Dictionary:
	return {"ok": false, "error": error_code, "data": null}
