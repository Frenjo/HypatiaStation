/datum/hud/robot
	layout = /decl/hud_data/robot

	var/atom/movable/screen/robot/installed_model/model_icon
	var/list/atom/movable/screen/robot/active_module/module_icons = list(null, null, null)

/decl/hud_data/robot
	icon = 'icons/hud/robot/robot.dmi'

	elements = list(
		/decl/hud_element/robot_lights,
		/decl/hud_element/robot_radio,
		/decl/hud_element/robot_module/first,
		/decl/hud_element/robot_module/second,
		/decl/hud_element/robot_module/third,
		/decl/hud_element/action_intent/basic/robot,
		/decl/hud_element/robot_cell,
		/decl/hud_element/health/robot,
		/decl/hud_element/robot_model,
		/decl/hud_element/robot_panel,
		/decl/hud_element/robot_store_module,
		/decl/hud_element/body_temperature/robot,
		/decl/hud_element/oxygen/robot,
		/decl/hud_element/fire/robot,
		/decl/hud_element/pull/robot,
		/decl/hud_element/languages,
		/decl/hud_element/notes,
		/decl/hud_element/blind,
		/decl/hud_element/flash,
		/decl/hud_element/zone_sel,
		/decl/hud_element/gun_mode
	)