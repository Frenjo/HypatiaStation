/mob/living/bot/security/ed209
	name = "\improper ED-209 security robot"
	desc = "A security robot. He looks less than thrilled."
	icon = 'icons/mob/bot/ed209.dmi'
	icon_state = "ed2090"
	density = TRUE

	health = 100
	maxHealth = 100

	model_version = "2.5"
	sight_range = 12
	idcheck = TRUE

	var/lastfired = 0
	var/shot_delay = 3 //.3 seconds between shots
	var/lasercolor = ""
	var/disabled = FALSE //A holder for if it needs to be disabled, if true it will not seach for targets, shoot at targets, or move, currently only used for lasertag
	var/projectile = null//Holder for projectile type, to avoid so many else if chains

	//var/lasers = 0

/mob/living/bot/security/ed209/New(loc, created_name, created_lasercolor)
	. = ..()
	if(created_name)
		name = created_name
	if(created_lasercolor)
		lasercolor = created_lasercolor
		update_state_icon()

/mob/living/bot/security/ed209/initialise()
	. = ..()
	if(lasercolor)
		shot_delay = 6//Longer shot delay because JESUS CHRIST
		check_records = FALSE//Don't actively target people set to arrest
		arrest_type = TRUE//Don't even try to cuff
		req_access = list(ACCESS_MAINT_TUNNELS)
		if(lasercolor == "b" && name == "ED-209 Security Robot")//Picks a name if there isn't already a custome one
			name = pick("BLUE BALLER", "SANIC", "BLUE KILLDEATH MURDERBOT")
		if(lasercolor == "r" && name == "ED-209 Security Robot")
			name = pick("RED RAMPAGE", "RED ROVER", "RED KILLDEATH MURDERBOT")

/mob/living/bot/security/ed209/get_icon_prefix()
	return "[lasercolor]ed209"

/mob/living/bot/security/ed209/turn_on()
	. = ..()
	mode = SECBOT_IDLE

/mob/living/bot/security/ed209/get_behaviour_controls()
	return lasercolor ? get_patrol_control() : ..()

/mob/living/bot/security/ed209/allowed(mob/user)
	. = ..()
	if(!.)
		return FALSE
	if(lasercolor && ishuman(user)) // Opposing team cannot operate it.
		var/mob/living/carbon/human/humie = user
		if(lasercolor == "b" && istype(humie.wear_suit, /obj/item/clothing/suit/laser_tag/red))
			return FALSE
		else if(lasercolor == "r" && istype(humie.wear_suit, /obj/item/clothing/suit/laser_tag/blue))
			return FALSE

/mob/living/bot/security/ed209/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(. && isnull(target) && W.force) // Retaliates against whoever hit it.
		target = user
		if(lasercolor) // To make up for the fact that lasertag bots don't hunt.
			shootAt(user)
		mode = SECBOT_HUNT

/mob/living/bot/security/ed209/Emag(mob/user)
	. = ..()
	if(open && !locked)
		projectile = null

/mob/living/bot/security/ed209/act()
	set background = BACKGROUND_ENABLED

	var/list/mob/living/carbon/targets = list()
	for(var/mob/living/carbon/C in view(12, src)) //Let's find us a target
		if(C.stat || C.lying || assess_carbon(C) < 4)
			continue
		if(get_dist(src, C) <= 1)
			continue
		targets.Add(C)
	if(length(targets))
		//speak("selected target: " + t.real_name)
		shootAt(pick(targets))

	if(lasercolor && (mode == SECBOT_HUNT || mode == SECBOT_PREP_ARREST || mode == SECBOT_ARREST)) //Lasertag bots do not tase or arrest anyone, just patrol and shoot and whatnot
		mode = SECBOT_IDLE
		return

	..()

// Tasers exhaust people instead of knocking them down, so that counts as well.
/mob/living/bot/security/ed209/has_target_escaped()
	return ..() && (get_dist(src, target) > 1 || !target.is_exhausted())

/mob/living/bot/security/ed209/patrol_step()
	. = ..()
	if(. && lasercolor)
		sleep(20)

/mob/living/bot/security/ed209/look_for_perp()
	if(!disabled)
		..()

/mob/living/bot/security/ed209/play_alert_sound()
	if(!lasercolor)
		playsound(src, pick('sound/voice/ed209_20sec.ogg', 'sound/voice/EDPlaceholder.ogg'), 50, 0)

/mob/living/bot/security/ed209/get_threat_level(mob/living/suspect)
	if(lasercolor && suspect.lying)
		return 0//Does not shoot at people lyind down when in lasertag mode, because it's just annoying, and they can fire once they get up.
	return ..()

/mob/living/bot/security/ed209/assess_lesser_form(mob/living/carbon/suspect)
	return isnotnull(suspect.client) && IS_GAME_MODE(/datum/game_mode/monkey) ? 4 : 0

/mob/living/bot/security/ed209/assess_perp(mob/living/carbon/human/perp)
	. = ..()
	if(emagged != 2 && idcheck && !lasercolor && allowed(perp))
		return 0//Corrupt cops cannot exist beep boop

/mob/living/bot/security/ed209/assess_equipment(mob/living/carbon/human/perp)
	switch(lasercolor)//Lasertag turrets target the opposing team, how great is that? -Sieve
		if("b")
			return assess_tag_equipment(perp, /obj/item/clothing/suit/laser_tag/red, /obj/item/gun/energy/laser/tag/red)
		if("r")
			return assess_tag_equipment(perp, /obj/item/clothing/suit/laser_tag/blue, /obj/item/gun/energy/laser/tag/blue)

	if(!idcheck && isnotnull(perp.id_store) && !istype(perp.id_store.get_id(), /obj/item/card/id/syndicate))
		return 0

	. = ..()
	// Shotguns and any melee weapon besides a baton are fine in somebody's left hand, but not their right.
	if(istype(perp.l_hand, /obj/item/gun/projectile/shotgun) || (istype(perp.l_hand, /obj/item/melee) && !istype(perp.l_hand, /obj/item/melee/baton)))
		. -= 4

//They will not, however shoot at people who have guns, because it gets really fucking annoying
/mob/living/bot/security/ed209/proc/assess_tag_equipment(mob/living/carbon/human/perp, suit_type, gun_type)
	. = 0
	if(istype(perp.wear_suit, suit_type))
		. += 4
	if(istype(perp.r_hand, gun_type) || istype(perp.l_hand, gun_type))
		. += 4
	if(istype(perp.belt, gun_type))
		. += 2

/mob/living/bot/security/ed209/drop_parts(turf/T)
	var/obj/item/ed209_assembly/Sa = new /obj/item/ed209_assembly(T)
	Sa.build_step = 1
	Sa.add_overlay("hs_hole")
	Sa.created_name = name
	..()

	if(!lasercolor)
		var/obj/item/gun/energy/taser/G = new /obj/item/gun/energy/taser(T)
		G.power_supply.charge = 0
	else if(lasercolor == "b")
		var/obj/item/gun/energy/laser/tag/blue/G = new /obj/item/gun/energy/laser/tag/blue(T)
		G.power_supply.charge = 0
	else if(lasercolor == "r")
		var/obj/item/gun/energy/laser/tag/red/G = new /obj/item/gun/energy/laser/tag/red(T)
		G.power_supply.charge = 0

	if(prob(50))
		new /obj/item/robot_part/l_leg(T)
		if(prob(25))
			new /obj/item/robot_part/r_leg(T)
	if(prob(25))//50% chance for a helmet OR vest
		if(prob(50))
			new /obj/item/clothing/head/helmet(T)
		else
			if(!lasercolor)
				new /obj/item/clothing/suit/armor/vest(T)
			if(lasercolor == "b")
				new /obj/item/clothing/suit/laser_tag/blue(T)
			if(lasercolor == "r")
				new /obj/item/clothing/suit/laser_tag/red(T)

/mob/living/bot/security/ed209/proc/shootAt(mob/target)
	if(isnotnull(get_component(/datum/component/taser_wire))) // We're already tasing somebody.
		return
	if(lastfired && world.time - lastfired < shot_delay)
		return
	lastfired = world.time
	var/turf/T = loc
	var/atom/U = (ismovable(target) ? target.loc : target)
	if(!U || !T)
		return
	while(!isturf(U))
		U = U.loc
	if(!isturf(T))
		return

	//if(lastfired && world.time - lastfired < 100)
	//	playsound(loc, 'ed209_shoot.ogg', 50, 0)

	if(!projectile)
		if(!lasercolor)
			if(emagged == 2)
				projectile = /obj/projectile/energy/beam/laser
			else
				projectile = /obj/projectile/energy/electrode
		else if(lasercolor == "b")
			if(emagged == 2)
				projectile = /obj/projectile/energy/beam/laser/tag/omni
			else
				projectile = /obj/projectile/energy/beam/laser/tag/blue
		else if(lasercolor == "r")
			if(emagged == 2)
				projectile = /obj/projectile/energy/beam/laser/tag/omni
			else
				projectile = /obj/projectile/energy/beam/laser/tag/red

	if(!isturf(U))
		return
	var/obj/projectile/shot_type = projectile
	if(get_dist(src, target) > initial(shot_type.range))
		return
	var/obj/projectile/A = new shot_type(loc)
	A.launch(target, src)

/mob/living/bot/security/ed209/keep_tasing(atom/movable/shooter, seconds)
	return on && !disabled

/mob/living/bot/security/ed209/emp_act(severity)
	if(severity == 2 && prob(70))
		..(severity - 1)
	else
		var/obj/effect/overlay/pulse2 = new /obj/effect/overlay(loc)
		pulse2.icon = 'icons/effects/effects.dmi'
		pulse2.icon_state = "empdisable"
		pulse2.name = "emp sparks"
		pulse2.anchored = TRUE
		pulse2.set_dir(pick(GLOBL.cardinal))
		QDEL_IN(pulse2, 1 SECOND)
		var/list/mob/living/carbon/targets = list()
		for(var/mob/living/carbon/C in view(12, src))
			if(C.stat == DEAD)
				continue
			targets.Add(C)
		if(length(targets))
			if(prob(50))
				var/mob/toshoot = pick(targets)
				if(toshoot)
					targets -= toshoot
					if(prob(50) && emagged < 2)
						emagged = 2
						shootAt(toshoot)
						emagged = 0
					else
						shootAt(toshoot)
			else if(prob(50))
				if(length(targets))
					var/mob/toarrest = pick(targets)
					if(toarrest)
						target = toarrest
						mode = SECBOT_HUNT

/mob/living/bot/security/ed209/bullet_act(obj/projectile/proj)
	if(lasercolor == "b" && !disabled)
		if(istype(proj, /obj/projectile/energy/beam/laser/tag/red))
			disabled = TRUE
			qdel(proj)
			sleep(100)
			disabled = FALSE
		else
			..()
	else if(lasercolor == "r" && !disabled)
		if(istype(proj, /obj/projectile/energy/beam/laser/tag/blue))
			disabled = TRUE
			qdel(proj)
			sleep(100)
			disabled = FALSE
		else
			..()
	else
		..()

/mob/living/bot/security/ed209/bluetag
	icon_state = "bed2090"

/mob/living/bot/security/ed209/bluetag/New()//If desired, you spawn red and bluetag bots easily
	SHOULD_CALL_PARENT(FALSE)

	new /mob/living/bot/security/ed209(GET_TURF(src), null, "b")
	qdel(src)

/mob/living/bot/security/ed209/redtag
	icon_state = "red2090"

/mob/living/bot/security/ed209/redtag/New()
	SHOULD_CALL_PARENT(FALSE)

	new /mob/living/bot/security/ed209(GET_TURF(src), null, "r")
	qdel(src)


// ED-209 Assembly
/obj/item/ed209_assembly
	name = "ED-209 assembly"
	desc = "Some sort of bizarre assembly."
	icon = 'icons/mob/bot/ed209.dmi'
	icon_state = "ed209_frame"
	item_state = "ed209_frame"

	var/build_step = 0
	var/created_name = "ED-209 Security Robot" //To preserve the name if it's a unique securitron I guess
	var/lasercolor = ""

/obj/item/ed209_assembly/initialise()
	. = ..()
	add_component(/datum/component/renameable/unfinished, nameof(created_name))

/obj/item/ed209_assembly/attack_tool(obj/item/tool, mob/user)
	switch(build_step)
		if(3)
			if(iswelder(tool))
				var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(welder.do_job(tool, user, src, message = SPAN_INFO("You weld the armour to [src]."), volume = 100))
					build_step++
					name = "shielded frame assembly"
				return TRUE

		if(6)
			if(iscable(tool))
				var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(cable.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("You start to wire [src]..."), amount = 1) && build_step == 6 && cable.use_up(tool, 1))
					build_step++
					to_chat(user, SPAN_NOTICE("You wire \the [src]."))
					name = "wired ED-209 assembly"
				else
					to_chat(user, SPAN_WARNING("You fail to wire \the [src]."))
				return TRUE

		if(8)
			if(isscrewdriver(tool))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("You start attaching the gun to [src]..."), volume = 100) && build_step == 8)
					build_step++
					name = "armed [name]"
					to_chat(user, SPAN_NOTICE("You attach the gun to [src]."))
				else
					to_chat(user, SPAN_WARNING("You fail to attach the gun to [src]."))
				return TRUE

	return ..()

/obj/item/ed209_assembly/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE

	switch(build_step)
		if(0)
			if(istype(I, /obj/item/robot_part/r_leg))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the robot right leg to [src]."))
				name = "legs/frame assembly"
				item_state = "ed209_leg"
				icon_state = "ed209_leg"
				return TRUE

		if(1)
			if(istype(I, /obj/item/robot_part/l_leg))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the robot left leg to [src]."))
				item_state = "ed209_legs"
				icon_state = "ed209_legs"
				return TRUE

		if(2)
			if(istype(I, /obj/item/clothing/suit/laser_tag/red))
				lasercolor = "r"
			else if(istype(I, /obj/item/clothing/suit/laser_tag/blue))
				lasercolor = "b"
			if(lasercolor || istype(I, /obj/item/clothing/suit/armor/vest))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the armour to [src]."))
				name = "vest/legs/frame assembly"
				item_state = "[lasercolor]ed209_shell"
				icon_state = "[lasercolor]ed209_shell"
				return TRUE

		if(4)
			if(istype(I, /obj/item/clothing/head/helmet))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the helmet to [src]."))
				name = "covered and shielded frame assembly"
				item_state = "[lasercolor]ed209_hat"
				icon_state = "[lasercolor]ed209_hat"
				return TRUE

		if(5)
			if(isprox(I))
				user.drop_item()
				qdel(I)
				build_step++
				to_chat(user, SPAN_INFO("You add the prox sensor to [src]."))
				name = "covered, shielded and sensored frame assembly"
				item_state = "[lasercolor]ed209_prox"
				icon_state = "[lasercolor]ed209_prox"
				return TRUE

		if(7)
			var/gun_type = list("b" = /obj/item/gun/energy/laser/tag/blue, "r" = /obj/item/gun/energy/laser/tag/red, "" = /obj/item/gun/energy/taser)[lasercolor]
			if(isnotnull(gun_type) && istype(I, gun_type))
				name = "[list("b" = "bluetag", "r" = "redtag", "" = "taser")[lasercolor]] ED-209 assembly"
				build_step++
				to_chat(user, SPAN_INFO("You add [I] to [src]."))
				item_state = "[lasercolor]ed209_taser"
				icon_state = "[lasercolor]ed209_taser"
				user.drop_item()
				qdel(I)
				return TRUE

		if(9)
			if(istype(I, /obj/item/cell))
				build_step++
				to_chat(user, SPAN_INFO("You complete the ED-209."))
				new /mob/living/bot/security/ed209(GET_TURF(src), created_name, lasercolor)
				user.drop_item()
				qdel(I)
				user.drop_from_inventory(src)
				qdel(src)
				return TRUE

	return FALSE