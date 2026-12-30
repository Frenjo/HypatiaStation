/*
 * Engineering Model
 */
/obj/item/robot_model/engineering
	name = "engineering robot model"
	display_name = "Engineering"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher,
		/obj/item/rcd/robot,
		/obj/item/rpd,
		/obj/item/welding_torch/industrial,
		/obj/item/screwdriver,
		/obj/item/wrench,
		/obj/item/crowbar,
		/obj/item/wirecutters,
		/obj/item/multitool,
		/obj/item/t_scanner,
		/obj/item/gas_analyser,
		/obj/item/taperoll/engineering
	)
	emag_modules = list(/obj/item/robot_module/stun)
	action_types = list(/datum/action/robot_sight/meson)

	channels = list(CHANNEL_ENGINEERING)
	camera_networks = list("Engineering")

	sprite_path = 'icons/mob/silicon/robot/engineering.dmi'
	sprites = list(
		"Basic" = "engineering",
		"Antique" = "engineerrobot",
		"Landmate" = "landmate",
		"Treadmate" = "treadmate"
	)
	model_select_sprite = "landmate"
	flying_sprite_path = 'icons/mob/silicon/robot/engineering_flying.dmi'
	flying_sprites = list(
		"Drone" = "drone-engineering",
		"Eyebot" = "eyebot-engineering",
		"Twin-Pod" = "twinpod-engineering"
	)
	flying_select_sprite = "drone-engineering"

/obj/item/robot_model/engineering/New()
	. = ..()
	modules.Add(new /obj/item/stack/sheet/steel/cyborg(src, 50))
	modules.Add(new /obj/item/stack/sheet/glass/reinforced/cyborg(src, 50))
	modules.Add(new /obj/item/stack/cable_coil(src, 50))

/obj/item/robot_model/engineering/respawn_consumable(mob/living/silicon/robot/robby)
	. = ..()
	var/list/stacks = list(
		/obj/item/stack/sheet/steel/cyborg,
		/obj/item/stack/sheet/glass/reinforced/cyborg,
		/obj/item/stack/cable_coil
	)
	for(var/path in stacks)
		refill_stack(path, 50)