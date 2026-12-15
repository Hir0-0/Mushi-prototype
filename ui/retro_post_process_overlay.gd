class_name RetroPostProcessOverlay
extends CanvasLayer

## Camada de pós-processamento retrô (ART_DIRECTION v2 + UI_UX_SPEC v2.0 — Issue #10).
##
## Compatível 100% com gl_compatibility e --headless --rendering-driver dummy (não usa
## hint_screen_texture para evitar falhas no driver dummy do CI):
## - Matriz Bayer 4x4 leve + granulação analógica reativa à Sanidade (< 50% Actéon).
## - Vinheta cardíaca pulsante em Colapso (< 30% Sanidade), aliviada em yohaku no PTSD 15->0.
## - Flash de gore localizado (#6B1D24) em impactos críticos, corrosão ou dano sofrido.

const SHADER_CODE: String = """
shader_type canvas_item;

uniform float bayer_strength : hint_range(0.0, 0.25) = 0.045;
uniform float grain_strength : hint_range(0.0, 0.35) = 0.03;
uniform float vignette_strength : hint_range(0.0, 0.85) = 0.16;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.0;
uniform float gore_flash : hint_range(0.0, 1.0) = 0.0;
uniform float yohaku_calm : hint_range(0.0, 1.0) = 0.0;
uniform float sanity_contaminate : hint_range(0.0, 1.0) = 0.0;
uniform float time_sec = 0.0;

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	int idx = y * 4 + x;
	if (idx == 0) return 0.0 / 16.0;
	if (idx == 1) return 8.0 / 16.0;
	if (idx == 2) return 2.0 / 16.0;
	if (idx == 3) return 10.0 / 16.0;
	if (idx == 4) return 12.0 / 16.0;
	if (idx == 5) return 4.0 / 16.0;
	if (idx == 6) return 14.0 / 16.0;
	if (idx == 7) return 6.0 / 16.0;
	if (idx == 8) return 3.0 / 16.0;
	if (idx == 9) return 11.0 / 16.0;
	if (idx == 10) return 1.0 / 16.0;
	if (idx == 11) return 9.0 / 16.0;
	if (idx == 12) return 15.0 / 16.0;
	if (idx == 13) return 7.0 / 16.0;
	if (idx == 14) return 13.0 / 16.0;
	return 5.0 / 16.0;
}

void fragment() {
	vec2 uv = UV;
	vec2 centered = uv - vec2(0.5);
	float dist = length(centered) * 1.4142;

	// Dither ordenado Bayer 4x4 sobre a vinheta perimetral.
	float dither = bayer4(floor(FRAGCOORD.xy * 0.5)) - 0.5;
	float hash_noise = fract(sin(dot(floor(FRAGCOORD.xy) + vec2(time_sec * 17.0, time_sec * 13.0), vec2(12.9898, 78.233))) * 43758.5453) - 0.5;

	float pulse = 1.0 + sin(time_sec * 5.2) * 0.18 * pulse_amount;
	float vig_alpha = smoothstep(0.42, 1.05, dist) * vignette_strength * pulse * (1.0 - yohaku_calm * 0.65);
	float grain_alpha = abs(hash_noise) * grain_strength * (1.0 - yohaku_calm * 0.5);
	float bayer_alpha = max(0.0, dither) * bayer_strength;

	// Cor base noir (#14171A), tarashikomi (#2B4F38) em Acteon (<50%) e gore (#6B1D24) em dano/critico.
	vec3 base_col = mix(vec3(0.078, 0.090, 0.102), vec3(0.169, 0.310, 0.220), sanity_contaminate * 0.45);
	vec3 gore_col = vec3(0.420, 0.114, 0.141); // #6B1D24
	float gore_edge = smoothstep(0.25, 0.95, dist) * gore_flash * 0.65;

	vec3 final_col = mix(base_col, gore_col, clamp(gore_flash * 0.85, 0.0, 1.0));
	float final_alpha = clamp(vig_alpha + grain_alpha + bayer_alpha + gore_edge, 0.0, 0.78);
	COLOR = vec4(final_col, final_alpha);
}
"""

var _ui_built: bool = false
var _rect: ColorRect = null
var _shader_mat: ShaderMaterial = null
var _time_sec: float = 0.0
var _bayer_strength: float = 0.045
var _grain_strength: float = 0.03
var _vignette_strength: float = 0.16
var _pulse_amount: float = 0.0
var _gore_flash: float = 0.0
var _yohaku_calm: float = 0.0
var _sanity_contaminate: float = 0.0


func _ready() -> void:
	name = "RetroPostProcessOverlay"
	layer = 8
	ensure_ui_built()


func ensure_ui_built() -> void:
	if _ui_built:
		return

	_rect = ColorRect.new()
	_rect.name = "RetroPostProcessRect"
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color(0.0, 0.0, 0.0, 0.0)

	var shader: Shader = Shader.new()
	shader.code = SHADER_CODE
	_shader_mat = ShaderMaterial.new()
	_shader_mat.shader = shader
	_rect.material = _shader_mat
	add_child(_rect)

	_ui_built = true
	_sync_shader_uniforms()


func _process(delta: float) -> void:
	step_effects(delta)


## Avança decaimento de gore e relógio do shader de forma determinística (testável no GUT).
func step_effects(delta: float) -> void:
	# Causa raiz (fix): protege contra delta NaN/INF e aplica wrap em _time_sec para preservar precisão
	# do shader Bayer/grain em mediump float (gl_compatibility / Android) em sessões longas.
	if not is_finite(delta) or delta < 0.0:
		return
	var dt: float = delta
	_time_sec = fmod(_time_sec + dt, 3600.0)
	if _gore_flash > 0.0:
		_gore_flash = maxf(0.0, _gore_flash - dt * 1.9)
	_sync_shader_uniforms()


## Atualiza intensidade de granulação e vinheta a partir dos limiares oficiais de SanityRules.
func update_from_sanity(
	sanity: int,
	max_sanity: int = PlayerStats.DEFAULT_MAX_SANITY,
	ptsd_yohaku_active: bool = false
) -> void:
	ensure_ui_built()
	var state: int = SanityRules.get_state(sanity, max_sanity)
	match state:
		SanityRules.SanityState.COLLAPSE:
			_grain_strength = 0.14
			_vignette_strength = 0.52
			_pulse_amount = 1.0
			_sanity_contaminate = 1.0
		SanityRules.SanityState.CONTAMINATED:
			_grain_strength = 0.09
			_vignette_strength = 0.34
			_pulse_amount = 0.25
			_sanity_contaminate = 0.75
		_:
			_grain_strength = 0.03
			_vignette_strength = 0.16
			_pulse_amount = 0.0
			_sanity_contaminate = 0.0

	_yohaku_calm = 1.0 if ptsd_yohaku_active else 0.0
	_sync_shader_uniforms()


## Dispara pulso de gore localizado (#6B1D24) em impactos críticos, corrosão ou dano sofrido.
func trigger_gore_flash(intensity: float = 0.75) -> void:
	ensure_ui_built()
	_gore_flash = clampf(maxf(_gore_flash, intensity), 0.0, 1.0)
	_sync_shader_uniforms()


func clear_transient_effects() -> void:
	_gore_flash = 0.0
	_yohaku_calm = 0.0
	_sync_shader_uniforms()


## Expõe o estado dos uniforms do shader para asserções determinísticas em GUT headless.
func get_effect_state() -> Dictionary:
	ensure_ui_built()
	return {
		"has_shader": _shader_mat != null and _shader_mat.shader != null,
		"bayer_strength": _bayer_strength,
		"grain_strength": _grain_strength,
		"vignette_strength": _vignette_strength,
		"pulse_amount": _pulse_amount,
		"gore_flash": _gore_flash,
		"yohaku_calm": _yohaku_calm,
		"sanity_contaminate": _sanity_contaminate,
	}


func _sync_shader_uniforms() -> void:
	if _shader_mat == null:
		return
	_shader_mat.set_shader_parameter("bayer_strength", _bayer_strength)
	_shader_mat.set_shader_parameter("grain_strength", _grain_strength)
	_shader_mat.set_shader_parameter("vignette_strength", _vignette_strength)
	_shader_mat.set_shader_parameter("pulse_amount", _pulse_amount)
	_shader_mat.set_shader_parameter("gore_flash", _gore_flash)
	_shader_mat.set_shader_parameter("yohaku_calm", _yohaku_calm)
	_shader_mat.set_shader_parameter("sanity_contaminate", _sanity_contaminate)
	_shader_mat.set_shader_parameter("time_sec", _time_sec)
