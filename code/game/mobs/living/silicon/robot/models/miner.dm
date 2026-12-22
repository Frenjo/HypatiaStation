/*
 * Mining Model
 */
/obj/item/robot_model/miner
	name = "miner robot model"
	display_name = "Miner"

	// The shovel was removed due to the buffed drill.
	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher/mini,
		/obj/item/bag/ore,
		/obj/item/pickaxe/drill/robot,
		/obj/item/bag/sheetsnatcher/robot,
		/obj/item/welding_torch,
		/obj/item/crowbar
	)
	emag_modules = list(/obj/item/robot_module/stun, /obj/item/pickaxe/drill/diamond)
	action_types = list(/datum/action/robot_sight/meson)

	channels = list(CHANNEL_MINING)
	camera_networks = list("MINE")

	sprite_path = 'icons/mob/silicon/robot/miner.dmi'
	sprites = list(
		"Basic" = "miner-old",
		"Advanced Droid" = "droid-miner",
		"Treadhead" = "miner"
	)
	model_select_sprite = "miner"
	flying_sprite_path = 'icons/mob/silicon/robot/miner_flying.dmi'
	flying_sprites = list(
		"Drone" = "drone-miner",
		"Eyebot" = "eyebot-miner",
		"Twin-Pod" = "twinpod-miner"
	)
	flying_select_sprite = "drone-miner"

	integrated_light_range = 6 // Equivalent to a mining lantern.

/obj/item/robot_model/miner/on_move(mob/living/silicon/robot/robby)
	. = ..()
	pick_up_ore(robby)

/obj/item/robot_model/miner/on_emag(mob/living/silicon/robot/robby)
	var/obj/item/pickaxe/drill/robot/drill = locate() in modules // Removes the regular drill.
	qdel(drill)
	. = ..()

/obj/item/robot_model/miner/on_unemag(mob/living/silicon/robot/robby)
	modules.Add(new /obj/item/pickaxe/drill/robot(src)) // Re-adds the regular drill.
	. = ..()