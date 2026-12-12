@tool
extends VisualShaderNodeCustom
class_name Hash21

func _get_name() -> String:
	return "Hash21"

func _get_category() -> String:
	return "Math/Hash"

func _get_description() -> String:
	return "2D integer hash function."

func _get_return_icon_type() -> PortType:
	return PORT_TYPE_SCALAR

func _get_input_port_count() -> int:
	return 2

func _get_input_port_name(port: int) -> String:
	return "UV" if port == 0 else "seed"

func _get_input_port_type(port: int) -> PortType:
	return PORT_TYPE_VECTOR_2D if port == 0 else PORT_TYPE_SCALAR_UINT

func _get_output_port_count() -> int:
	return 1

func _get_output_port_name(port: int) -> String:
	return "Hash"

func _get_output_port_type(port: int) -> PortType:
	return PORT_TYPE_SCALAR

func _get_global_code(mode: int) -> String:
	return """float hash21(vec2 uv, uint seed) {
        uvec2 q = uvec2(ivec2(floor(uv)));
		uint h = seed;

		h ^= q.x * 1664525u;
		h ^= q.y * 1013904223u;

		h ^= h >> 16u;
		h *= 2246822519u;
		h ^= h >> 13u;
		h *= 3266489917u;
		h ^= h >> 16u;

		return float(h & 0x00FFFFFFu) / 16777216.0;
	}"""

func _get_code(input_vars: Array[String], output_vars: Array[String], mode: int, type: int) -> String:
	return "%s = hash21(vec2(%s), uint(%s));" % [output_vars[0], input_vars[0], input_vars[1]]
