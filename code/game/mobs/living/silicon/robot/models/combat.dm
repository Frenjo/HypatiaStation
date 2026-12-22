/*
 * Combat Model
 */
/obj/item/robot_model/combat
	name = "combat robot model"
	display_name = "Combat"

	model_icon = "security"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher/mini,
		/obj/item/gun/energy/laser/robot,
		/obj/item/pickaxe/plasmacutter,
		/obj/item/robot_module/combat_shield,
		/obj/item/robot_module/combat_mobility,
		/obj/item/wrench, // Is a combat android really going to be stopped by a chair?
		/obj/item/crowbar
	)
	emag_modules = list(/obj/item/gun/energy/lasercannon/robot)
	action_types = list(/datum/action/robot_sight/thermal)

	channels = list(CHANNEL_SECURITY)

	sprite_path = 'icons/mob/silicon/robot/combat.dmi'
	sprites = list(
		"Combat Android" = "droid-combat"
	)
	model_select_sprite = "droid-combat"
	flying_sprite_path = 'icons/mob/silicon/robot/combat_flying.dmi'
	flying_sprites = list(
		"Drone" = "drone-combat",
		"Eyebot" = "eyebot-combat",
		"Twin-Pod" = "twinpod-combat"
	)
	flying_select_sprite = "drone-combat"

	can_be_pushed = FALSE

	advanced_huds = list(SILICON_HUD_SECURITY)

// Flying robots don't have any limbs to roll with, so they overcharge their hover unit instead.
/obj/item/robot_model/combat/on_transform_to(mob/living/silicon/robot/robby)
	. = ..()
	if(!robby.frame_type::can_hover)
		return
	var/obj/item/robot_module/combat_mobility/mobility = locate() in modules
	mobility.name = "overcharge module"
	mobility.desc = "By overcharging its hover unit, a flying robot can move at high speeds."