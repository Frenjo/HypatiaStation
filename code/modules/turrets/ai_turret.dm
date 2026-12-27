/area/turret_protected
	name = "Turret Protected Area"
	var/list/turretTargets = list()

/area/turret_protected/proc/subjectDied(target)
	if(isliving(target))
		if(!issilicon(target))
			var/mob/living/L = target
			if(L.stat)
				if(L in turretTargets)
					src.Exited(L)

/area/turret_protected/Entered(O)
	..()
	//if( master && master != src )
	//	return master.Entered(O)

	if(iscarbon(O))
		turretTargets |= O
	else if(ismecha(O))
		var/obj/mecha/Mech = O
		if(Mech.occupant)
			turretTargets |= Mech
	else if(issimple(O))
		turretTargets |= O
	return TRUE

/area/turret_protected/Exited(O)
	//if( master && master != src )
	//	return master.Exited(O)

	if(ismob(O) && !issilicon(O))
		turretTargets -= O
	else if(ismecha(O))
		turretTargets -= O
	..()
	return TRUE

/*
 * AI Turret
 *
 * Shoots anything in its area that isn't a silicon. It can only be controlled by the area's turret control panel.
 */
/obj/machinery/turret/ai
	var/lasers = FALSE // Whether it's set to lethal.
	var/lasertype = 1
		// 1 = lasers
		// 2 = cannons
		// 3 = pulse
		// 4 = change (HONK)
		// 5 = bluetag
		// 6 = redtag
	var/atom/movable/cur_target
	var/targeting_active = FALSE
	var/area/turret_protected/protected_area

/obj/machinery/turret/ai/Destroy()
	cur_target = null
	protected_area = null
	return ..()

/obj/machinery/turret/ai/process()
	if(stat & NOPOWER) // It needs power to pop down.
		return
	return ..()

/obj/machinery/turret/ai/process_targets()
	protected_area = get_protected_area()
	if(isnull(protected_area) || !length(protected_area.turretTargets))
		pop_down()
		return

	if(!check_target(cur_target))
		cur_target = get_new_target()
	if(isnull(cur_target))
		pop_down()
		return

	if(!popping)
		if(raised)
			keep_shooting()
		else
			pop_up()
	if(prob(15))
		playsound(src, pick('sound/effects/turret/move1.wav', 'sound/effects/turret/move2.wav'), 60, 1)

/obj/machinery/turret/ai/proc/get_protected_area()
	var/area/turret_protected/TP = GET_AREA(src)
	if(istype(TP))
		return TP
	return null

/obj/machinery/turret/ai/proc/check_target(atom/movable/T)
	if(isnull(T) || !(T in protected_area.turretTargets))
		return FALSE

	var/area/area_T = GET_AREA(T)
	if(isnull(area_T) || area_T.type != protected_area.type)
		protected_area.Exited(T)
		return FALSE // If the guy is somehow not in the turret's area (teleportation), get them out the damn list. --NEO

	if(iscarbon(T))
		var/mob/living/carbon/MC = T
		return !MC.stat && (!MC.lying || lasers)
	if(ismecha(T))
		var/obj/mecha/ME = T
		return isnotnull(ME.occupant)
	if(issimple(T))
		var/mob/living/simple/A = T
		return !A.stat && lasers
	return FALSE

/obj/machinery/turret/ai/proc/get_new_target()
	var/list/new_targets = list()
	for(var/atom/movable/possible_target in protected_area.turretTargets.Copy()) // Checking them can remove them from it.
		if(check_target(possible_target))
			new_targets.Add(possible_target)
	return length(new_targets) ? pick(new_targets) : null

// Keeps on shooting until the target's gone, as that's faster than this processes.
/obj/machinery/turret/ai/proc/keep_shooting()
	set waitfor = FALSE

	if(targeting_active)
		return
	targeting_active = TRUE
	while(!GC_DESTROYED(src) && is_active() && check_target(cur_target))
		set_dir(get_dir(src, cur_target))
		shoot_at(cur_target)
		sleep(shot_delay)
	targeting_active = FALSE

/obj/machinery/turret/ai/pop_up()
	. = ..()
	if(.)
		playsound(src, 'sound/effects/turret/open.wav', 60, 1)
		update_power_state(USE_POWER_ACTIVE)

/obj/machinery/turret/ai/pop_down()
	. = ..()
	if(.)
		playsound(src, 'sound/effects/turret/open.wav', 60, 1)
		update_power_state(USE_POWER_IDLE)

/obj/machinery/turret/ai/get_shot_type()
	if(!lasers)
		return /obj/projectile/energy/electrode/ai_turret
	switch(lasertype)
		if(2)
			return /obj/projectile/energy/beam/laser/heavy
		if(3)
			return /obj/projectile/energy/beam/pulse
		if(4)
			return /obj/projectile/change
		if(5)
			return /obj/projectile/energy/beam/laser/tag/blue
		if(6)
			return /obj/projectile/energy/beam/laser/tag/red
	return /obj/projectile/energy/beam/laser

/obj/machinery/turret/ai/get_shot_power()
	return lasers ? 500 : shot_power

/obj/machinery/turret/ai/has_orange_prism()
	return lasers

// Called by the turret control panel.
/obj/machinery/turret/ai/proc/setState(enabled, lethal)
	src.enabled = enabled
	lasers = lethal
	update_icon()

/obj/machinery/turret/ai/attack_hand(mob/living/carbon/human/user)
	if(!istype(user))
		return ..()

	if(user.species.can_shred(user) && !(stat & BROKEN))
		playsound(src, 'sound/weapons/melee/slash.ogg', 25, 1, -1)
		visible_message(SPAN_DANGER("[user] has slashed at [src]!"))
		take_damage(15)

/obj/machinery/turret/ai/attack_animal(mob/living/M)
	if(M.melee_damage_upper == 0)
		return
	if(stat & BROKEN)
		to_chat(M, SPAN_WARNING("That object is useless to you."))
		return
	visible_message(SPAN_DANGER("[M] [M.attacktext] [src]!"))
	M.attack_log += "\[[time_stamp()]\] <font color='red'>attacked [src.name]</font>"
	take_damage(M.melee_damage_upper)

/obj/machinery/turret/ai/take_weapon_damage(obj/item/W)
	playsound(src, 'sound/weapons/melee/smash.ogg', 60, 1)
	spark_system.start()
	..()

/obj/machinery/turret/ai/bullet_act(obj/projectile/bullet)
	if(bullet.damage_type == BRUTE || bullet.damage_type == BURN)
		return ..()

/obj/machinery/turret/ai/emp_act(severity)
	if(severity == 1)
		disable_for(rand(6 SECONDS, 60 SECONDS))
	..()

/obj/machinery/turret/ai/ex_act(severity)
	if(severity < EX_ACT_LIGHT)
		take_damage(health)

/obj/machinery/turret/ai/die()
	. = ..()
	density = FALSE
	QDEL_IN(src, 1.6 SECONDS)