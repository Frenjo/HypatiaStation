/*
 * Janitor Model
 */
/obj/item/robot_model/janitor
	name = "janitorial robot model"
	display_name = "Janitorial"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher/mini,
		/obj/item/soap/nanotrasen,
		/obj/item/bag/trash,
		/obj/item/mop,
		/obj/item/lightreplacer
	)
	emag_modules = list(/obj/item/reagent_holder/spray/lube, /obj/item/soap/syndie)

	channels = list(CHANNEL_SERVICE)

	sprite_path = 'icons/mob/silicon/robot/janitor.dmi'
	sprites = list(
		"Basic" = "janbot2",
		"Mopbot" = "janitorrobot",
		"Mop Gear Rex" = "mopgearrex"
	)
	model_select_sprite = "mopgearrex"
	flying_sprite_path = 'icons/mob/silicon/robot/janitor_flying.dmi'
	flying_sprites = list(
		"Drone" = "drone-janitor",
		"Eyebot" = "eyebot-janitor",
		"Twin-Pod" = "twinpod-janitor"
	)
	flying_select_sprite = "drone-janitor"

/obj/item/robot_model/janitor/on_move(mob/living/silicon/robot/robby)
	clean_floor(robby)

/obj/item/robot_model/janitor/respawn_consumable(mob/living/silicon/robot/robby)
	. = ..()
	if(robby.emagged)
		var/obj/item/reagent_holder/spray/lube/spray = locate() in modules
		spray.reagents.add_reagent(/datum/reagent/lube, 2)

/obj/item/robot_model/janitor/on_emag(mob/living/silicon/robot/robby)
	var/obj/item/soap/nanotrasen/soap = locate() in modules // Removes the regular soap.
	qdel(soap)
	. = ..()

/obj/item/robot_model/janitor/on_unemag(mob/living/silicon/robot/robby)
	modules.Add(new /obj/item/soap/nanotrasen(src)) // Re-adds the regular soap.
	. = ..()