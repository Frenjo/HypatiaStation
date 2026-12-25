/datum/hud/ghost
	layout = /decl/hud_data/ghost

/datum/hud/ghost/setup(ui_style, ui_colour, ui_alpha)
	. = ..()
	update_elements()

/decl/hud_data/ghost
	icon = 'icons/hud/screen_ghost.dmi'

	elements = list(
		/decl/hud_element/ghost_respawn,
		/decl/hud_element/ghost_join,
		/decl/hud_element/ghost_jump,
		/decl/hud_element/ghost_follow,
		/decl/hud_element/ghost_corpse,
		/decl/hud_element/ghost_teleport,
		/decl/hud_element/ghost_manifest,
		/decl/hud_element/ghost_medical_hud,
		/decl/hud_element/ghost_antag_hud,
		/decl/hud_element/ghost_darkness,
		/decl/hud_element/ghost_examine,
		/decl/hud_element/ghost_analyse_air,
		/decl/hud_element/ghost_blood
	)