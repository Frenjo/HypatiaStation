/*
 * Hivebot Door
 *
 * Opens for its own hive's mainframe and hivebots, and nobody else. It isn't connected to anything, so it doesn't need any power
 * and there's nothing in it to hack. Anybody else has to pry it open or break it.
 */
/obj/machinery/door/airlock/hivebot
	name = "hivebot door"
	desc = "A heavy steel door. There aren't any panels or controls on it."
	door_colour = "#666666"
	trim_colour = "#585800"
	rim_colour = "#626200"
	window_colour = "#ffcc00"
	stripe_colour = "#686800"
	stripe_highlight_colour = "#696969"
	opening_light_colour = "#01f100"
	deny_light_colour = "#d81414"
	bolts_light_colour = "#d81414"

	power_state = USE_POWER_OFF
	machinery_flags = 0
	can_short_out = FALSE
	can_rcd_deconstruct = FALSE // Only a hivebot builder can take these down.

	var/datum/hivebot_hive/hivebot_hive = null
	var/max_health = 300
	var/health = 300
	var/next_attack_warning = 0

/obj/machinery/door/airlock/hivebot/glass
	name = "hivebot glass door"
	desc = "A heavy steel door with tinted windows. There aren't any panels or controls on it."
	opacity = FALSE

	glass = TRUE

/obj/machinery/door/airlock/hivebot/Destroy()
	hivebot_hive = null
	return ..()

/obj/machinery/door/airlock/hivebot/get_examine_text(mob/user)
	. = ..()
	if(health < max_health / 2)
		. += SPAN_DANGER("It looks severely damaged!")
	else if(health < max_health)
		. += SPAN_WARNING("It looks slightly damaged.")

/*
 * Access
 */
/obj/machinery/door/airlock/hivebot/allowed(mob/M)
	return isnotnull(hivebot_hive) && !hivebot_hive.is_outsider(M)

// IDs don't mean anything to us.
/obj/machinery/door/airlock/hivebot/check_access(obj/item/I)
	return FALSE

/obj/machinery/door/airlock/hivebot/check_access_list(list/L)
	return FALSE

/obj/machinery/door/airlock/hivebot/canAIControl()
	return FALSE

/obj/machinery/door/airlock/hivebot/attack_ai(mob/user)
	if(operating)
		return
	if(!allowed(user))
		to_chat(user, SPAN_WARNING("\The [src] isn't responding to you."))
		if(density)
			deny()
	else if(density)
		open()
	else
		close()

// We aren't connected to the area's power, and we don't have any electronics.
/obj/machinery/door/airlock/hivebot/power_change()
	return

/obj/machinery/door/airlock/hivebot/use_power(amount, chan = -1)
	return

/obj/machinery/door/airlock/hivebot/emp_act(severity)
	return

/*
 * Tools
 */
/obj/machinery/door/airlock/hivebot/attack_tool(obj/item/tool, mob/user)
	if(istype(tool, /obj/item/pai_cable))
		to_chat(user, SPAN_WARNING("There's nowhere on \the [src] to plug in \the [tool]."))
		return TRUE
	return ..()

/obj/machinery/door/airlock/hivebot/pry(obj/item/tool, mob/user)
	if(!density || operating)
		return
	if(welded)
		to_chat(user, SPAN_WARNING("\The [src] is welded shut."))
		return
	if(!can_force_with(tool))
		to_chat(user, SPAN_WARNING("You need to be wielding \the [tool] to do that."))
		return

	user.visible_message(
		SPAN_WARNING("[user] starts to pry open \the [src]."),
		SPAN_NOTICE("You start to pry open \the [src]."),
		SPAN_WARNING("You hear metal straining.")
	)
	playsound(src, 'sound/items/Crowbar.ogg', 100, 1)
	hivebot_hive?.report_outsider(user, SPAN_DANGER("Somebody is prying open your [name]!"))
	if(do_after(user, 15 SECONDS, src) && !GC_DESTROYED(src) && density && !welded && !operating)
		open(TRUE)

/*
 * Damage
 */
/obj/machinery/door/airlock/hivebot/proc/take_damage(amount)
	if(amount <= 0 || GC_DESTROYED(src))
		return
	health -= amount
	if(health <= 0)
		hivebot_hive?.tell_player(SPAN_DANGER("Your [name] has been destroyed!"))
		visible_message(SPAN_DANGER("\The [src] breaks apart!"))
		qdel(src)
		return
	if(world.time >= next_attack_warning)
		hivebot_hive?.warn_of_damage(src, health, max_health)
		next_attack_warning = world.time + 10 SECONDS

/obj/machinery/door/airlock/hivebot/bullet_act(obj/projectile/bullet)
	if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
		hivebot_hive?.call_for_help(src, bullet.firer)
		take_damage(bullet.damage)
	. = ..()

/obj/machinery/door/airlock/hivebot/attack_by(obj/item/I, mob/user)
	// Weapons hit closed doors in attack_weapon() instead of trying to open them.
	if(density && (user.a_intent == INTENT_DISARM || user.a_intent == INTENT_HARM))
		return FALSE
	return ..()

/obj/machinery/door/airlock/hivebot/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(. && (W.damtype == BRUTE || W.damtype == BURN))
		playsound(src, 'sound/effects/grillehit.ogg', 80, 1)
		hivebot_hive?.call_for_help(src, user)
		take_damage(W.force)

/obj/machinery/door/airlock/hivebot/attack_animal(mob/living/simple/user)
	if(user.melee_damage_upper == 0)
		return
	visible_message(SPAN_DANGER("[user] [user.attacktext] \the [src]!"))
	hivebot_hive?.call_for_help(src, user)
	take_damage(rand(user.melee_damage_lower, user.melee_damage_upper))

/obj/machinery/door/airlock/hivebot/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			take_damage(max_health)
		if(EX_ACT_HEAVY)
			take_damage(rand(100, 200))
		if(EX_ACT_LIGHT)
			take_damage(rand(20, 60))

/obj/machinery/door/airlock/hivebot/meteorhit(obj/M)
	take_damage(150)

/obj/machinery/door/airlock/hivebot/blob_act()
	take_damage(rand(20, 40))