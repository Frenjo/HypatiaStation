// AI (i.e. game AI, not the AI player) controlled bots

// Defines for security bots.
#define SECBOT_IDLE 		0		// idle
#define SECBOT_HUNT 		1		// found target, hunting
#define SECBOT_PREP_ARREST 	2		// at target, preparing to arrest
#define SECBOT_ARREST		3		// arresting target
#define SECBOT_START_PATROL	4		// start patrol
#define SECBOT_PATROL		5		// patrolling
#define SECBOT_SUMMON		6		// summoned by PDA

/mob/living/bot
	density = FALSE

	light_range = 3

	/// The ID card the bot has pinned to it
	var/obj/item/card/id/botcard
	/// What do you think it means?
	var/on = TRUE
	/// The bot's maintenance panel
	var/open = FALSE
	var/locked = TRUE

	/// Whether we're emagged. Can be 0, 1, or 2 for some reason
	var/emagged = 0

	var/fire_dam_coeff = 1
	var/brute_dam_coeff = 1

/mob/living/bot/New()
	SHOULD_CALL_PARENT(TRUE)

	. = ..()
	GLOBL.bot_list.Add(src)

/mob/living/bot/Destroy()
	GLOBL.bot_list.Remove(src)
	QDEL_NULL(botcard)
	return ..()

/mob/living/bot/proc/turn_on()
	if(stat)
		return FALSE

	on = TRUE
	set_light(initial(light_range))
	return TRUE

/mob/living/bot/proc/turn_off()
	on = FALSE
	set_light(0)

/mob/living/bot/restore_light()
	set_light(on ? initial(light_range) : 0)

/mob/living/bot/proc/explode()
	SHOULD_CALL_PARENT(TRUE)
	qdel(src)

/mob/living/bot/proc/Emag(mob/user)
	emagged = 1
	to_chat(user, SPAN_WARNING("You bypass [src]'s controls."))
	if(!locked && open)
		emagged = 2
	locked = FALSE

/mob/living/bot/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(issilicon(user) && !allowed(user)) // Not every silicon has access to the station.
		FEEDBACK_ACCESS_DENIED(user)
		return FALSE
	if(user.stat || user.restrained())
		return FALSE
	if(!issilicon(user) && (!in_range(src, user) || !isturf(loc)))
		return FALSE

/mob/living/bot/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	add_fingerprint(user)
	user.set_machine(src)
	if(topic.has("power") && allowed(user))
		if(on)
			turn_off()
		else
			if(!turn_on())
				to_chat(user, SPAN_WARNING("You can't switch on [src]."))
		visible_message(
			SPAN_INFO("[user] switches [src] [on ? "on" : "off"]."),
			SPAN_INFO("You hear a switch being clicked.")
		)
		updateUsrDialog()

/mob/living/bot/get_examine_text()
	. = ..()
	if(health >= maxHealth)
		return
	if(health > maxHealth / 3)
		. += SPAN_WARNING("Its parts look loose.")
	else
		. += SPAN_DANGER("Its parts look very loose!")

/mob/living/bot/attack_animal(mob/living/simple/user)
	if(user.melee_damage_upper == 0)
		return
	visible_message(SPAN_DANGER("[user] has [user.attacktext] [src]!"))
	user.attack_log += "\[[time_stamp()]\] <font color='red'>attacked [name]</font>"
	if(prob(10))
		new /obj/effect/decal/cleanable/blood/oil(loc)
	apply_damage(rand(user.melee_damage_lower, user.melee_damage_upper), user.melee_damage_type)

/mob/living/bot/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(emagged == 2)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE

	Emag(user)
	return TRUE

/mob/living/bot/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		if(locked)
			return TRUE
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, volume = 100))
			open = !open
			FEEDBACK_TOGGLE_MAINTENANCE_PANEL(user, open)
		return TRUE

	if(iswelder(tool))
		if(health >= maxHealth)
			to_chat(user, SPAN_NOTICE("[src] does not need repairs."))
			return TRUE
		if(!open)
			to_chat(user, SPAN_WARNING("You must open the maintenance panel first."))
			return TRUE
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(welder.do_job(
			tool, user, src,
			message = SPAN_INFO("You repair [src]!"),
			others_message = SPAN_WARNING("[user] repairs [src]!")
		))
			health = min(maxHealth, health + 10)
		return TRUE

	return ..()

/mob/living/bot/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/card/id) || istype(I, /obj/item/pda))
		toggle_lock(user)
		return TRUE

	return ..()

/mob/living/bot/attacked_by(obj/item/I, mob/living/user, def_zone)
	var/damage = I.force
	switch(I.damtype)
		if("fire")
			damage *= fire_dam_coeff
		if("brute")
			damage *= brute_dam_coeff

	visible_message(SPAN_DANGER("[src] has been attacked with \the [I] by [user]."))
	apply_damage(damage, I.damtype)
	return TRUE

/*
 * toggle_lock()
 *
 * Toggles the bot's control lock when swiped with an ID, if the user has access.
 */
/mob/living/bot/proc/toggle_lock(mob/user)
	if(!allowed(user))
		FEEDBACK_ACCESS_DENIED(user)
		return
	if(emagged)
		FEEDBACK_ERROR_GENERIC(user)
		return
	if(open)
		to_chat(user, SPAN_WARNING("Please close the access panel before locking it."))
		return

	locked = !locked
	FEEDBACK_TOGGLE_CONTROLS_LOCK(user, locked)
	updateUsrDialog()

/mob/living/bot/updatehealth()
	. = ..()
	if(health <= 0)
		explode()

/mob/living/bot/bullet_act(obj/projectile/bullet)
	if(bullet.damage_type != BRUTE && bullet.damage_type != BURN)
		return
	apply_damage(bullet.damage, bullet.damage_type)

/mob/living/bot/meteorhit()
	explode()

/mob/living/bot/blob_act()
	apply_damage(rand(20, 40) * fire_dam_coeff, BURN)

/mob/living/bot/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			explode()
			return
		if(EX_ACT_HEAVY)
			apply_damage(rand(5, 10) * fire_dam_coeff, BURN)
			apply_damage(rand(10, 20) * brute_dam_coeff, BRUTE)
			return

		if(EX_ACT_LIGHT)
			if(!prob(50))
				return
			apply_damage(rand(1, 5) * fire_dam_coeff, BURN)
			apply_damage(rand(1, 5) * brute_dam_coeff, BRUTE)
			return

/mob/living/bot/emp_act(severity)
	var/was_on = on
	stat |= EMPED
	var/obj/effect/overlay/pulse2 = new /obj/effect/overlay(loc)
	pulse2.icon = 'icons/effects/effects.dmi'
	pulse2.icon_state = "empdisable"
	pulse2.name = "emp sparks"
	pulse2.anchored = TRUE
	pulse2.set_dir(pick(GLOBL.cardinal))

	QDEL_IN(pulse2, 1 SECOND)
	if(on)
		turn_off()
	spawn(severity * 300)
		stat &= ~EMPED
		if(was_on)
			turn_on()

/mob/living/bot/attack_ai(mob/user)
	attack_hand(user)

/mob/living/bot/attack_hand(mob/living/user)
	if(!istype(user, /mob/living/carbon/human))
		return

	if(!astype(user, /mob/living/carbon/human).species.can_shred(user))
		return

	visible_message(SPAN_DANGER("[user] has slashed [src]!"))
	playsound(src, 'sound/weapons/melee/slice.ogg', 25, 1, -1)
	if(prob(10))
		new /obj/effect/decal/cleanable/blood/oil(loc)
	apply_damage(rand(15, 30) * brute_dam_coeff, BRUTE)


/******************************************************************/
// Navigation procs
// Used for A-star pathfinding

// Returns the surrounding cardinal turfs with open links
// Including through doors openable with the ID
/turf/proc/CardinalTurfsWithAccess(obj/item/card/id/card)
	var/list/L = list()
	//	for(var/turf/open/t in oview(src,1))
	for(var/d in GLOBL.cardinal)
		var/turf/open/T = get_step(src, d)
		if(istype(T) && !T.density)
			if(!LinkBlockedWithAccess(src, T, card))
				L.Add(T)
	return L

// Returns true if a link between A and B is blocked
// Movement through doors allowed if ID has access
/proc/LinkBlockedWithAccess(turf/A, turf/B, obj/item/card/id/card)
	if(A == null || B == null)
		return TRUE
	var/adir = get_dir(A, B)
	var/rdir = get_dir(B, A)
	if((adir & (NORTH | SOUTH)) && (adir & (EAST | WEST)))	//	diagonal
		var/iStep = get_step(A, adir & (NORTH | SOUTH))
		if(!LinkBlockedWithAccess(A, iStep, card) && !LinkBlockedWithAccess(iStep, B, card))
			return FALSE

		var/pStep = get_step(A, adir & (EAST|WEST))
		if(!LinkBlockedWithAccess(A, pStep, card) && !LinkBlockedWithAccess(pStep, B, card))
			return FALSE
		return TRUE

	if(DirBlockedWithAccess(A, adir, card))
		return TRUE

	if(DirBlockedWithAccess(B, rdir, card))
		return TRUE

	for(var/obj/O in B)
		if(O.density && !istype(O, /obj/machinery/door) && !O.is_on_border())
			return TRUE

	return FALSE

// Returns true if direction is blocked from loc
// Checks doors against access with given ID
/proc/DirBlockedWithAccess(turf/loc, dir, obj/item/card/id/card)
	for(var/obj/structure/window/D in loc)
		if(!D.density)
			continue
		if(D.dir == SOUTHWEST)
			return TRUE
		if(D.dir == dir)
			return TRUE

	for(var/obj/machinery/door/D in loc)
		if(!D.density)
			continue
		if(istype(D, /obj/machinery/door/window))
			if(isnotnull(dir) && isnotnull(D.dir))
				return !D.check_access(card)

			//if((dir & SOUTH) && (D.dir & (EAST|WEST)))		return !D.check_access(card)
			//if((dir & EAST ) && (D.dir & (NORTH|SOUTH)))	return !D.check_access(card)
		else
			return !D.check_access(card)	// it's a real, air blocking door
	return FALSE