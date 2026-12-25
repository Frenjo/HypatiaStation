/decl/hud_element/robot_lights
	screen_type = /atom/movable/screen/robot/lights
	updates = TRUE

/decl/hud_element/robot_radio
	screen_type = /atom/movable/screen/robot/radio

/decl/hud_element/robot_panel
	screen_type = /atom/movable/screen/robot/panel

/decl/hud_element/robot_module/setup(atom/movable/screen/robot/active_module/screen, datum/hud/robot/hud)
	hud.module_icons[screen.module_number] = screen

/decl/hud_element/robot_module/first
	screen_type = /atom/movable/screen/robot/active_module/first

/decl/hud_element/robot_module/second
	screen_type = /atom/movable/screen/robot/active_module/second

/decl/hud_element/robot_module/third
	screen_type = /atom/movable/screen/robot/active_module/third

/decl/hud_element/robot_store_module
	screen_type = /atom/movable/screen/robot/store_module
	group = HUD_GROUP_HOTKEY

/decl/hud_element/robot_model
	screen_type = /atom/movable/screen/robot/installed_model
	uses_style = FALSE
	group = HUD_GROUP_PERMANENT

/decl/hud_element/robot_model/setup(atom/movable/screen/screen, datum/hud/robot/hud)
	hud.model_icon = screen

/decl/hud_element/robot_cell
	screen_type = /atom/movable/screen/robot/cell
	updates = TRUE
	group = HUD_GROUP_PERMANENT