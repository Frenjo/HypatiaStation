// Swarmer
/mob/living/silicon/robot/swarmer
	icon = 'icons/mob/silicon/robot/swarmer.dmi'
	icon_state = "swarmmate"

	factions = list("swarmer")

	lawupdate = FALSE
	scrambledcodes = TRUE

	default_law_type = /datum/ai_laws/swarmer

	starting_model_type = /obj/item/robot_model/swarmer
	starting_cell_type = /obj/item/cell/hyper

	var/selected_icon = FALSE

/mob/living/silicon/robot/swarmer/Login()
	. = ..()
	if(!selected_icon)
		set_hud_model_icon("swarmer")
		updateicon()
		//choose_icon(model.sprites)
		selected_icon = TRUE