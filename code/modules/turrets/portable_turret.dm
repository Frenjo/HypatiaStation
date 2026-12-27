/*
 * Portable Turret
 *
 * Built from steel, a proximity sensor and an energy gun, which decides what it shoots.
 * It decides for itself who's a threat, and can be unsecured and moved around while it's switched off.
 */
/obj/machinery/turret/portable
	raised_layer = 4
	cover_name = "turret"
	usable_through_cover = TRUE

	shot_delay = 1.5 SECONDS

	req_access = list(ACCESS_SECURITY)

	var/locked = TRUE // Whether the behaviour controls are locked.

	// The gun.
	var/installation = null // The type of gun that it was built with. Without one, it uses taser shots.
	var/gun_charge = 0 // The charge that the gun had, for if it gets salvaged.
	var/projectile = null
	var/eprojectile = null // What it shoots once it's been emagged.
	var/orange_prism = FALSE
	var/last_fired = 0

	// Laser tag.
	var/lasercolor = "" // Which team it's on, either "b", "r" or nothing.
	var/enemy_vest = null
	var/enemy_gun = null
	var/enemy_shot = null
	var/tagged_until = 0 // It can't do anything for a while after being hit by the other team.

	// Who it shoots at.
	var/check_records = TRUE // Whether it can use the security records.
	var/criminals = TRUE // Whether it can shoot people on arrest, this needs check_records too.
	var/auth_weapons = FALSE // Whether it can shoot people that have a weapon they aren't authorised to have.
	var/stun_all = FALSE // Whether it shoots everyone who isn't security or a head of staff.
	var/check_anomalies = TRUE // Whether it can shoot at unidentified lifeforms, such as aliens.
	var/shoot_non_silicons = FALSE // Whether it shoots at anything that isn't an AI or a cyborg.
	var/provoked_until = 0 // After being attacked, it shoots at everyone nearby without access for a while.

/obj/machinery/turret/portable/initialise()
	. = ..()
	set_up_gun()

// Decides what it shoots, depending on which gun is installed.
/obj/machinery/turret/portable/proc/set_up_gun()
	shot_sound = null
	orange_prism = FALSE
	switch(installation)
		if(null)
			projectile = /obj/projectile/energy/electrode
			eprojectile = /obj/projectile/energy/beam/laser
			shot_power = 200
			shot_sound = 'sound/weapons/gun/taser.ogg'

		if(/obj/item/gun/energy/laser/tag/blue)
			projectile = /obj/projectile/energy/beam/laser/tag/blue
			set_up_laser_tag("b", /obj/item/clothing/suit/laser_tag/red, /obj/item/gun/energy/laser/tag/red, /obj/projectile/energy/beam/laser/tag/red)

		if(/obj/item/gun/energy/laser/tag/red)
			projectile = /obj/projectile/energy/beam/laser/tag/red
			set_up_laser_tag("r", /obj/item/clothing/suit/laser_tag/blue, /obj/item/gun/energy/laser/tag/blue, /obj/projectile/energy/beam/laser/tag/blue)

		if(/obj/item/gun/energy/laser/practice)
			projectile = /obj/projectile/energy/beam/laser/practice
			eprojectile = /obj/projectile/energy/beam/laser
			orange_prism = TRUE
			shot_power = 100

		if(/obj/item/gun/energy/pulse_rifle)
			projectile = /obj/projectile/energy/beam/pulse
			eprojectile = projectile
			orange_prism = TRUE
			shot_power = 700

		if(/obj/item/gun/energy/staff)
			projectile = /obj/projectile/change
			eprojectile = projectile
			shot_power = 700

		if(/obj/item/gun/energy/ion)
			projectile = /obj/projectile/ion
			eprojectile = projectile
			shot_power = 700

		if(/obj/item/gun/energy/taser, /obj/item/gun/energy/stunrevolver)
			projectile = /obj/projectile/energy/electrode
			eprojectile = projectile
			shot_power = 200

		if(/obj/item/gun/energy/lasercannon)
			projectile = /obj/projectile/energy/beam/laser/heavy
			eprojectile = projectile
			orange_prism = TRUE
			shot_power = 600

		if(/obj/item/gun/energy/decloner)
			projectile = /obj/projectile/energy/declone
			eprojectile = projectile
			orange_prism = TRUE
			shot_power = 600

		if(/obj/item/gun/energy/crossbow/largecrossbow)
			projectile = /obj/projectile/energy/bolt/large
			eprojectile = projectile
			orange_prism = TRUE
			shot_power = 125

		if(/obj/item/gun/energy/crossbow)
			projectile = /obj/projectile/energy/bolt
			eprojectile = projectile
			orange_prism = TRUE
			shot_power = 50

		if(/obj/item/gun/energy/laser)
			projectile = /obj/projectile/energy/beam/laser
			eprojectile = projectile
			orange_prism = TRUE
			shot_power = 500

		else // Energy guns, along with anything that isn't listed.
			projectile = /obj/projectile/energy/electrode
			eprojectile = /obj/projectile/energy/beam/laser
			shot_power = 200

/obj/machinery/turret/portable/proc/set_up_laser_tag(team, vest_type, gun_type, shot_type)
	lasercolor = team
	icon_prefix = team
	enemy_vest = vest_type
	enemy_gun = gun_type
	enemy_shot = shot_type

	eprojectile = /obj/projectile/energy/beam/laser/tag/omni // This will stun everyone who's wearing a vest.
	orange_prism = TRUE
	shot_power = 100
	shot_delay = 3 SECONDS

	req_access = list(ACCESS_MAINT_TUNNELS)
	check_records = FALSE
	criminals = FALSE
	auth_weapons = TRUE
	stun_all = FALSE
	check_anomalies = FALSE

/obj/machinery/turret/portable/update_icon()
	if(!anchored && !(stat & BROKEN)) // It acts as its own cover.
		icon_state = "turretCover"
		return
	..()

/*
 * Control Window
 */
/obj/machinery/turret/portable/attack_hand(mob/user)
	. = ..()
	if(.)
		return

	if(lasercolor && ishuman(user)) // No switching off the other team's turrets.
		var/mob/living/carbon/human/H = user
		if(istype(H.wear_suit, enemy_vest))
			return

	var/dat = {"
<TT><B>Automatic Portable Turret Installation</B></TT><BR><BR>
Status: ["<A href='byond://?src=\ref[src];power=1'>[is_switched_on() ? "On" : "Off"]</A>"]<BR>"}

	if(!lasercolor) // Laser tag turrets have less options.
		dat += "Behaviour controls are [locked ? "locked" : "unlocked"]"
		if(can_change_behaviour(user))
			dat += {"<BR>
Check for Weapon Authorisation: ["<A href='byond://?src=\ref[src];operation=authweapon'>[auth_weapons ? "Yes" : "No"]</A>"]<BR>
Check Security Records: ["<A href='byond://?src=\ref[src];operation=checkrecords'>[check_records ? "Yes" : "No"]</A>"]<BR>
Neutralize Identified Criminals: ["<A href='byond://?src=\ref[src];operation=shootcrooks'>[criminals ? "Yes" : "No"]</A>"]<BR>
Neutralize All Non-Security and Non-Command Personnel: ["<A href='byond://?src=\ref[src];operation=shootall'>[stun_all ? "Yes" : "No"]</A>"]<BR>
Neutralize All Unidentified Life Signs: ["<A href='byond://?src=\ref[src];operation=checkxenos'>[check_anomalies ? "Yes" : "No"]</A>"]<BR>"}

	SHOW_BROWSER(user, "<HEAD><TITLE>Automatic Portable Turret Installation</TITLE></HEAD>[dat]", "window=autosec")
	onclose(user, "autosec")

/obj/machinery/turret/portable/proc/can_change_behaviour(mob/user)
	return !lasercolor && (!locked || issilicon(user))

// Only switching it on or off needs access, as the rest is locked separately.
/obj/machinery/turret/portable/can_access_topic(mob/user)
	return !issilicon(user) || allowed(user)

/obj/machinery/turret/portable/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("power"))
		if(!allowed(user))
			FEEDBACK_ACCESS_DENIED(user)
		else if(!anchored)
			to_chat(user, SPAN_WARNING("It has to be secured first!"))
		else
			enabled = !is_switched_on()
			disabled_until = 0
			update_icon()

	else if(topic.has("operation") && can_change_behaviour(user))
		switch(topic.get_str("operation"))
			if("authweapon")
				auth_weapons = !auth_weapons
			if("checkrecords")
				check_records = !check_records
			if("shootcrooks")
				criminals = !criminals
			if("shootall")
				stun_all = !stun_all
			if("checkxenos")
				check_anomalies = !check_anomalies

	updateUsrDialog()

// Nobody counts as a viewer of something that they can't see, so without this the window wouldn't refresh while the turret's inside its cover.
/obj/machinery/turret/portable/updateUsrDialog()
	var/old_invisibility = invisibility
	invisibility = 0
	..()
	invisibility = old_invisibility

/obj/machinery/turret/portable/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/card/id) || istype(I, /obj/item/pda))
		if(allowed(user))
			locked = !locked
			FEEDBACK_TOGGLE_CONTROLS_LOCK(user, locked)
			updateUsrDialog()
		else
			FEEDBACK_ACCESS_DENIED(user)
		return TRUE

	return ..()

/obj/machinery/turret/portable/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(stat & (BROKEN | NOPOWER))
		FEEDBACK_MACHINE_UNRESPONSIVE(user)
		return FALSE
	if(emagged)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE

	// Emagging the turret makes it go bonkers and stun everyone. It also makes the turret shoot much, much faster.
	to_chat(user, SPAN_WARNING("You short out \the [src]'s threat assessment circuits."))
	var/atom/visible_part = (invisibility && isnotnull(cover)) ? cover : src // The turret can't be seen while it's inside its cover.
	visible_part.visible_message(SPAN_WARNING("\The [src] hums oddly..."))
	emagged = TRUE
	enabled = TRUE
	disable_for(6 SECONDS) // 6 seconds for the traitor to gtfo of the area before the turret decides to ruin his shit.
	return TRUE

/*
 * Moving and Salvaging
 */
/obj/machinery/turret/portable/attack_tool(obj/item/tool, mob/user)
	if((stat & BROKEN) && iscrowbar(tool))
		// If the turret is destroyed, you can remove it with a crowbar to try and salvage its components.
		var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(!crowbar.do_job(tool, user, src, 2 SECONDS, "You begin prying the metal coverings off."))
			return TRUE

		if(prob(70))
			to_chat(user, "You remove the turret and salvage some components.")
			if(installation)
				var/obj/item/gun/energy/Gun = new installation(loc)
				Gun.power_supply.charge = gun_charge
				Gun.update_icon()
			if(prob(50))
				new /obj/item/stack/sheet/steel(loc, rand(1, 4))
			if(prob(50))
				new /obj/item/assembly/prox_sensor(loc)
		else
			to_chat(user, "You remove the turret but do not manage to salvage anything.")
		qdel(src)
		return TRUE

	if(iswrench(tool) && !is_switched_on())
		if(raised || popping)
			return TRUE

		// This code handles moving the turret around. After all, it's a portable turret!
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(!wrench.do_job(tool, user, src, message = "You [anchored ? "unsecure" : "secure"] the exterior bolts on the turret."))
			return TRUE

		anchored = !anchored
		if(anchored)
			invisibility = INVISIBILITY_LEVEL_TWO
			make_cover() // Otherwise it would be invisible until it next processes.
		else
			invisibility = 0
			QDEL_NULL(cover)
		update_icon()
		return TRUE

	return ..()

/*
 * Damage
 */
// Makes it shoot at everyone nearby who doesn't have access, for a while.
/obj/machinery/turret/portable/proc/provoke()
	if(!emagged && world.time >= provoked_until)
		provoked_until = world.time + 6 SECONDS

/obj/machinery/turret/portable/take_weapon_damage(obj/item/W)
	..()
	if(W.force * 0.5 > 1)
		provoke()

/obj/machinery/turret/portable/bullet_act(obj/projectile/bullet)
	if(is_switched_on())
		provoke()
	. = ..()
	if(lasercolor && istype(bullet, enemy_shot) && world.time >= tagged_until)
		tagged_until = world.time + 10 SECONDS

/obj/machinery/turret/portable/emp_act(severity)
	if(is_switched_on())
		// If the turret is on, the EMP no matter how severe disables the turret for a while
		// and scrambles its settings, with a slight chance of having an emag effect.
		check_records = pick(FALSE, TRUE)
		criminals = pick(FALSE, TRUE)
		auth_weapons = pick(FALSE, TRUE)
		stun_all = prob(20) // This is a pretty big deal, so it's least likely to get turned on.
		if(prob(5))
			emagged = TRUE
		disable_for(rand(6 SECONDS, 60 SECONDS))
	..()

// Any explosion breaks it, but only strong ones destroy it completely.
/obj/machinery/turret/portable/ex_act(severity)
	if(severity < EX_ACT_LIGHT)
		qdel(src)
	else
		take_damage(health)

/obj/machinery/turret/portable/die()
	. = ..()
	spark_system.start()

/*
 * Targeting
 */
/obj/machinery/turret/portable/process_targets()
	set background = BACKGROUND_ENABLED

	var/list/mob/living/targets = list()
	var/list/mob/living/secondary_targets = list() // These only get shot if there's nobody better.

	if(check_anomalies)
		for(var/mob/living/simple/C in view(7, src))
			if(!C.stat)
				targets.Add(C)

	for(var/mob/living/carbon/C in view(7, src))
		if(check_anomalies && isalien(C))
			if(!C.stat)
				targets.Add(C)
			continue

		if(emagged) // If emagged, HOLY SHIT EVERYONE IS DANGEROUS beep boop beep.
			targets.Add(C)
			continue

		if(C.stat || C.handcuffed) // If the perp is handcuffed or dead/dying, no need to bother really.
			continue

		if(shoot_non_silicons)
			if(!C.lying)
				targets.Add(C)
			else if(!lasercolor)
				secondary_targets.Add(C)
			continue

		if(C.is_lesser_form())
			continue
		if(ishuman(C) && assess_perp(C) < 4)
			continue

		if(C.lying)
			secondary_targets.Add(C)
		else
			targets.Add(C)

	if(!length(targets))
		targets = secondary_targets
	if(!length(targets))
		pop_down()
		return

	var/mob/living/target = pick(targets)
	if(target.stat == DEAD)
		return
	pop_up()
	set_dir(get_dir(src, target)) // Even if it can't shoot them yet, it still follows them.
	shoot_at(target)

// Returns how much of a threat somebody is, they'll be shot if it's at least 4.
/obj/machinery/turret/portable/proc/assess_perp(mob/living/carbon/human/perp)
	if(emagged)
		return 10
	if((stun_all || world.time < provoked_until) && !allowed(perp))
		return 10

	. = 0
	if(lasercolor) // Laser tag turrets target the opposing team, how great is that? -Sieve
		if(istype(perp.wear_suit, enemy_vest))
			. += 4
		if(istype(perp.r_hand, enemy_gun) || istype(perp.l_hand, enemy_gun))
			. += 4
		if(istype(perp.belt, enemy_gun))
			. += 2

	else if(auth_weapons && (isnull(perp.id_store) || istype(perp.id_store.get_id(), /obj/item/card/id/syndicate)))
		if(allowed(perp))
			return 0
		if(is_threatening_weapon(perp.l_hand))
			. += 4
		if(is_threatening_weapon(perp.r_hand))
			. += 4
		if(istype(perp.belt, /obj/item/gun) || istype(perp.belt, /obj/item/melee/baton))
			. += 2

	if(check_records && criminals && is_wanted(perp)) // It needs the records to know who the criminals are.
		return 4

/obj/machinery/turret/portable/proc/is_threatening_weapon(obj/item/weapon)
	if(istype(weapon, /obj/item/gun/projectile/shotgun))
		return FALSE
	return istype(weapon, /obj/item/gun) || istype(weapon, /obj/item/melee/baton)

// Returns TRUE if the security records say to arrest somebody.
/obj/machinery/turret/portable/proc/is_wanted(mob/living/carbon/human/perp)
	var/perpname = perp.name
	var/obj/item/card/id/id = perp.id_store?.get_id()
	if(isnotnull(id))
		perpname = id.registered_name

	for_no_type_check(var/datum/record/E, GLOBL.data_core.general)
		if(E.fields["name"] != perpname)
			continue
		for_no_type_check(var/datum/record/R, GLOBL.data_core.security)
			if(R.fields["id"] == E.fields["id"] && R.fields["criminal"] == "*Arrest*")
				return TRUE

	return FALSE

/*
 * Shooting
 */
/obj/machinery/turret/portable/pop_up()
	return world.time >= tagged_until ? ..() : FALSE

/obj/machinery/turret/portable/pop_down()
	return world.time >= tagged_until ? ..() : FALSE

/obj/machinery/turret/portable/shoot_at(atom/movable/target)
	if(!raised || world.time < tagged_until)
		return FALSE
	if(!emagged && last_fired && world.time < last_fired + shot_delay) // Emagged turrets shoot as fast as they can.
		return FALSE
	if(lasercolor && ishuman(target))
		var/mob/living/carbon/human/H = target
		if(H.lying)
			return FALSE

	. = ..()
	if(.)
		last_fired = world.time

/obj/machinery/turret/portable/get_shot_type()
	return emagged ? eprojectile : projectile

/obj/machinery/turret/portable/get_shot_power()
	return emagged ? shot_power * 2 : shot_power

/obj/machinery/turret/portable/get_aim_point(atom/movable/target)
	return target.loc

/obj/machinery/turret/portable/has_orange_prism()
	return orange_prism

/obj/machinery/turret/portable/keep_tasing(atom/movable/shooter, seconds)
	return world.time >= tagged_until ? ..() : FALSE

/*
 * Stationary Turret
 */
/obj/machinery/turret/portable/stationary
	emagged = TRUE
	installation = /obj/item/gun/energy/laser