// Syndicate
/mob/living/silicon/robot/syndicate
	icon = 'icons/mob/silicon/robot/syndicate.dmi'
	icon_state = "syndefault"

	lawupdate = FALSE
	scrambledcodes = TRUE
	syndicate = TRUE

	default_law_type = /datum/ai_laws/syndicate_override

	starting_model_type = /obj/item/robot_model/syndicate
	starting_cell_type = /obj/item/cell/hyper

	var/selected_icon = FALSE

/mob/living/silicon/robot/syndicate/Login()
	. = ..()
	if(!selected_icon)
		set_hud_model_icon("malf")
		updateicon()
		choose_icon(model.sprites)
		selected_icon = TRUE