/*
 * Security Model
 */
/obj/item/robot_model/security
	name = "security robot model"
	display_name = "Security"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher/mini,
		/obj/item/handcuffs/robot,
		/obj/item/melee/baton/loaded,
		/obj/item/gun/energy/taser/robot,
		/obj/item/taperoll/police,
		/obj/item/crowbar
	)
	emag_modules = list(/obj/item/gun/energy/laser/robot)

	channels = list(CHANNEL_SECURITY)

	sprite_path = 'icons/mob/silicon/robot/security.dmi'
	sprites = list(
		"Basic" = "secborg",
		"Red Knight" = "security",
		"Black Knight" = "securityrobot",
		"Bloodhound" = "bloodhound",
		"Treadhound" = "treadhound"
	)
	model_select_sprite = "bloodhound"
	flying_sprite_path = 'icons/mob/silicon/robot/security_flying.dmi'
	flying_sprites = list(
		"Drone" = "drone-security",
		"Eyebot" = "eyebot-security",
		"Twin-Pod" = "twinpod-security"
	)
	flying_select_sprite = "drone-security"

	can_be_pushed = FALSE

	advanced_huds = list(SILICON_HUD_SECURITY)