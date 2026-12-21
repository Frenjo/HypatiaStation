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

	can_be_pushed = FALSE

	advanced_huds = list(SILICON_HUD_SECURITY)