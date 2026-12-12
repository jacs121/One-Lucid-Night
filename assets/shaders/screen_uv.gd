@tool
extends VisualShaderNodeCustom
class_name ScreenUV

func _get_name() -> String:
	return "ScreenUV"

func _get_category() -> String:
	return "Input"

func _get_output_port_count() -> int:
	return 1

func _get_output_port_name(port: int) -> String:
	return "screen_uv"

func _get_output_port_type(port: int) -> PortType:
	return PORT_TYPE_VECTOR_2D

func _get_code(input_vars: Array[String], output_vars: Array[String], mode: Shader.Mode, type: VisualShader.Type) -> String:
	return "%s = (FRAGCOORD.xy - VIEWPORT_SIZE * 0.5) / VIEWPORT_SIZE.y;" % output_vars[0]
