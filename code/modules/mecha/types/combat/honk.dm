/obj/mecha/combat/honk
	name = "\improper H.O.N.K"
	desc = "Produced by \"Tyranny of Honk, INC\", this exosuit is designed as heavy clown-support. Used to spread the fun and joy of life. HONK!"
	icon_state = "honk"
	infra_luminosity = 5

	health = 140
	move_delay = 0.3 SECONDS
	deflect_chance = 60
	damage_resistance = alist(brute = 0, fire = 0, bullet = 0, laser = 0, energy = 0, bomb = 0)
	internal_damage_threshold = 60

	operation_req_access = list(ACCESS_CLOWN)
	add_req_access = FALSE

	mecha_type = MECHA_TYPE_HONK
	excluded_equipment = list(
		/obj/item/mecha_equipment/melee_armour_booster,
		/obj/item/mecha_equipment/melee_defence_shocker,
		/obj/item/mecha_equipment/ranged_armour_booster,
		/obj/item/mecha_equipment/emp_insulation
	)

	wreckage = /obj/structure/mecha_wreckage/honk

	ui_theme = "honk"

	var/squeak = TRUE

/obj/mecha/combat/honk/get_ui_height()
	return ..() + 19 // This theme's headings are taller.

/obj/mecha/combat/honk/melee_action(target)
	if(!melee_can_hit)
		return

	if(ismob(target))
		step_away(target, src, 15)

/obj/mecha/combat/honk/play_step_sound()
	if(squeak)
		playsound(src, "clownstep", 70, 1)
	squeak = !squeak

/obj/mecha/combat/honk/wreck()
	. = ..()
	playsound(src, 'sound/misc/sadtrombone.ogg', 50) // Womp womp!

/obj/mecha/combat/honk/get_ui_labels()
	return alist(
		"status" = "HONK Status",
		"integrity" = "IntegriHONK",
		"charge" = "PowerHONK charge",
		"tank" = "AirHONK",
		"cabin" = "HONK",
		"equipment" = "Honk-ON-Systems"
	)

/obj/mecha/combat/honk/get_system_names()
	. = ..()
	.[MECHA_INT_TEMP_CONTROL] = list("Clown support active", "CLOWN SUPPORT SYSTEM MALFUNCTION")
	.[MECHA_INT_TANK_BREACH] = list("Gas tank intact", "GAS TANK HONK")
	.[MECHA_INT_CONTROL_LOST] = list("Coordination calibrated", "HONK-A-DOODLE")

/obj/mecha/combat/honk/proc/play_trombone()
	playsound(src, 'sound/misc/sadtrombone.ogg', 50)

/obj/mecha/combat/honk/get_action_types()
	. = ..()
	. += /datum/action/mecha/trombone

/datum/action/mecha/trombone
	name = "Sad Trombone"
	button_icon_state = "trombone"

/datum/action/mecha/trombone/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/combat/honk/mech = target
	mech.play_trombone()