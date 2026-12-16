/obj/mecha/combat/eidolon
	name = "\improper Eidolon"
	desc = "A mech of strange origin. Where did it come from?"
	icon_state = "eidolon"
	infra_luminosity = 8

	pass_flags = PASS_FLAG_SWARMER

	damtype = HALLOSS
	force = 35

	health = 250
	move_delay = 0.3 SECONDS
	max_temperature = 30000
	deflect_chance = 30
	damage_resistance = alist(brute = 15, fire = 90, bullet = 35, laser = 35, energy = 35, bomb = 20)

	step_sound = 'sound/mecha/movement/eidolon/sbdwalk0.ogg'
	turn_sound = 'sound/mecha/movement/mechmove01.ogg'

	mecha_type = MECHA_TYPE_EIDOLON
	starts_with = list(/obj/item/mecha_equipment/weapon/energy/disabler/rapid)

	wreckage = /obj/structure/mecha_wreckage/eidolon

	var/salvaged = FALSE // Salvaged version can fit regular sized humans.

	var/rolling = FALSE
	var/step_loop = 0

/obj/mecha/combat/eidolon/MouseDrop_T(atom/dropping, mob/user)
	if(salvaged)
		return ..()
	if(!isswarmer(user))
		return FALSE

	user.visible_message(
		SPAN_INFO("[user] starts to climb into \the [src]."),
		SPAN_INFO("You start to climb into \the [src].")
	)
	if(do_after(user, 4 SECONDS, src))
		if(isnull(occupant))
			moved_inside(user)
		else if(occupant != user)
			to_chat(user, SPAN_WARNING("\The [occupant] was faster. Try better next time, loser."))
	else
		to_chat(user, SPAN_INFO("You stop entering \the [src]."))
	return TRUE

/obj/mecha/combat/eidolon/go_out()
	if(rolling && isnotnull(occupant))
		toggle_ball_mode()
	. = ..()

/obj/mecha/combat/eidolon/play_step_sound() // No strafing when rolling, also looping movement sound.
	if(rolling)
		playsound(src, 'sound/mecha/movement/eidolon/mechball.ogg', 100, TRUE)
	else
		step_loop = (step_loop++) % 3
		playsound(src, "sound/mecha/movement/eidolon/sbdwalk[step_loop].ogg", step_sound_volume, TRUE)

/obj/mecha/combat/eidolon/get_stats_part()
	. = ..()
	. += "<b>Ball Mode: [rolling ? "enabled" : "disabled"]</b>"

/obj/mecha/combat/eidolon/get_commands()
	. = {"<div class='wr'>
		<div class='header'>Special</div>
		<div class='links'>
		<a href='byond://?src=\ref[src];ball_mode=1'><span id="ball_mode_command">[rolling ? "Dis" : "En"]able Ball Mode</span></a>
		</div>
		</div>
	"}
	. += ..()

/obj/mecha/combat/eidolon/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("ball_mode"))
		toggle_ball_mode()

/obj/mecha/combat/eidolon/proc/toggle_ball_mode()
	rolling = !rolling
	if(rolling)
		icon_state = "eidolon-ball"
		deflect_chance += 40
		move_delay = 0.15 SECONDS
		turn_sound = null
	else
		icon_state = initial(icon_state)
		deflect_chance -= 40
		move_delay = initial(move_delay)
		turn_sound = initial(turn_sound)
	balloon_alert(occupant, "[rolling ? "en" : "dis"]abled ball mode")
	send_byjax(occupant, "exosuit.browser", "ball_mode_command", "[rolling ? "Dis" : "En"]able Ball Mode")
	log_message("Toggled ball mode.")
	update_actions()

/obj/mecha/combat/eidolon/get_action_types()
	. = ..()
	. += /datum/action/mecha/ball_mode

/datum/action/mecha/ball_mode
	name = "Toggle Ball Mode"
	toggle_icon_state = "ball_mode"

/datum/action/mecha/ball_mode/is_active()
	var/obj/mecha/combat/eidolon/mech = target
	return mech.rolling

/datum/action/mecha/ball_mode/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/combat/eidolon/mech = target
	mech.toggle_ball_mode()

/obj/mecha/combat/eidolon/salvaged // We can rebuild him.
	name = "\improper Salvaged Eidolon"
	desc = "A primitive replica of a mech of strange origin. This one appears to be constructed from salvaged parts."

	pass_flags = null

	force = 26

	move_delay = 0.5 SECONDS
	deflect_chance = 20
	damage_resistance = alist(brute = 15, fire = 90, bullet = 25, laser = 25, energy = 25, bomb = 80)

	starts_with = null

	wreckage = /obj/structure/mecha_wreckage/eidolon/wrecked // Double wrecked, he ain't getting up from that!

	salvaged = TRUE