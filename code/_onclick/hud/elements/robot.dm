/decl/hud_element/robot_lights
	screen_type = /atom/movable/screen/robot/lights

/decl/hud_element/robot_radio
	screen_type = /atom/movable/screen/robot/radio

/decl/hud_element/robot_panel
	screen_type = /atom/movable/screen/robot/panel

/decl/hud_element/robot_module/first
	screen_type = /atom/movable/screen/robot/active_module/first

/decl/hud_element/robot_module/first/setup(atom/movable/screen/screen, datum/hud/hud)
	var/mob/living/silicon/robot/robby = hud.owner
	robby.inv1 = screen

/decl/hud_element/robot_module/second
	screen_type = /atom/movable/screen/robot/active_module/second

/decl/hud_element/robot_module/second/setup(atom/movable/screen/screen, datum/hud/hud)
	var/mob/living/silicon/robot/robby = hud.owner
	robby.inv2 = screen

/decl/hud_element/robot_module/third
	screen_type = /atom/movable/screen/robot/active_module/third

/decl/hud_element/robot_module/third/setup(atom/movable/screen/screen, datum/hud/hud)
	var/mob/living/silicon/robot/robby = hud.owner
	robby.inv3 = screen

/decl/hud_element/robot_store_module
	screen_type = /atom/movable/screen/robot/store_module
	group = HUD_GROUP_HOTKEY

/decl/hud_element/robot_store_module/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.owner.throw_icon = screen

/decl/hud_element/robot_model
	screen_type = /atom/movable/screen/robot/installed_model
	uses_style = FALSE
	group = HUD_GROUP_PERMANENT

/decl/hud_element/robot_model/setup(atom/movable/screen/screen, datum/hud/hud)
	hud.owner.hands = screen

/decl/hud_element/robot_cell
	screen_type = /atom/movable/screen/robot/cell
	updates = TRUE
	group = HUD_GROUP_PERMANENT

/decl/hud_element/robot_cell/setup(atom/movable/screen/screen, datum/hud/hud)
	var/mob/living/silicon/robot/robby = hud.owner
	robby.cells = screen