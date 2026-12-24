/mob/living/Destroy()
	for_no_type_check(var/datum/action/action, actions?.Copy())
		if(action.target == src) // Nothing else is going to delete our own actions.
			qdel(action)
		else
			action.remove()
	return ..()

/mob/living/Exited(atom/movable/mover)
	. = ..()
	if(!isitem(mover))
		return
	var/obj/item/item = mover
	item.remove_actions(src)

//mob verbs are faster than object verbs. See above.
/mob/living/point(atom/A as mob|obj|turf in view())
	if(src.stat || !src.canmove || src.restrained())
		return FALSE
	if(src.has_trait(/decl/trait/fake_death))
		return FALSE
	if(!..())
		return FALSE

	usr.visible_message("<b>[src]</b> points to [A].")
	return TRUE


/*one proc, four uses
swapping: if it's 1, the mobs are trying to switch, if 0, non-passive is pushing passive
default behaviour is:
 - non-passive mob passes the passive version
 - passive mob checks to see if its mob_bump_flag is in the non-passive's mob_bump_flags
 - if si, the proc returns
*/
/mob/living/proc/can_move_mob(mob/living/swapped, swapping = 0, passive = 0)
	if(!swapped)
		return TRUE
	if(!passive)
		return swapped.can_move_mob(src, swapping, 1)
	else
		var/context_flags = 0
		if(swapping)
			context_flags = swapped.mob_swap_flags
		else
			context_flags = swapped.mob_push_flags
		if(!mob_bump_flag) //nothing defined, go wild
			return TRUE
		if(mob_bump_flag & context_flags)
			return TRUE
		return FALSE

// Returns TRUE if we're off of the ground, so that things on the floor can't reach us.
/mob/living/proc/is_airborne()
	return FALSE

/mob/living/Bump(atom/movable/AM, yes)
	spawn(0)
		if((!yes || now_pushing) || !loc)
			return
		now_pushing = 1
		if(isliving(AM))
			var/mob/living/tmob = AM
			var/held_by_others = FALSE // We can still push around anybody who we're grabbing ourselves.
			for(var/obj/item/grab/grab in tmob.grabbed_by)
				if(grab.assailant != src)
					held_by_others = TRUE
					break
			for(var/mob/living/M in range(tmob, 1))
				if(length(tmob.pinned) || ((M.pulling == tmob && (tmob.restrained() && !M.restrained() && M.stat == CONSCIOUS)) || held_by_others))
					if(!(world.time % 5))
						to_chat(src, SPAN_WARNING("[tmob] is restrained, you cannot push past."))
					now_pushing = 0
					return
				if(tmob.pulling == M && (M.restrained() && !tmob.restrained() && tmob.stat == CONSCIOUS))
					if(!(world.time % 5))
						to_chat(src, SPAN_WARNING("[tmob] is restraining [M], you cannot push past."))
					now_pushing = 0
					return

			//BubbleWrap: people in handcuffs are always switched around as if they were on 'help' intent to prevent a person being pulled from being seperated from their puller
			var/dense = 0
			if(loc.density)
				dense = 1
			for_no_type_check(var/atom/movable/mover, GET_TURF(src))
				if(mover == src)
					continue
				if(mover.density)
					if(mover.is_on_border())
						dense = !mover.CanPass(src, loc)
					else
						dense = 1
				if(dense)
					break

			//Leaping mobs just land on the tile, no pushing, no anything.
			if(status_flags & LEAPING)
				abstract_move(tmob.loc)
				status_flags &= ~LEAPING
				now_pushing = 0
				return

			if((tmob.mob_always_swap || (tmob.a_intent == INTENT_HELP || tmob.restrained()) && (a_intent == INTENT_HELP || src.restrained())) && tmob.canmove && canmove && !dense && can_move_mob(tmob, 1, 0)) // mutual brohugs all around!
				var/turf/oldloc = loc
				abstract_move(tmob.loc)
				tmob.forceMove(oldloc)
				now_pushing = 0
				for(var/mob/living/simple/slime/slime in view(1, tmob))
					if(slime.Victim == tmob)
						slime.UpdateFeed()
				return

			if(!can_move_mob(tmob, 0, 0))
				now_pushing = 0
				return
			if(ishuman(tmob) && (MUTATION_FAT in tmob.mutations))
				if(prob(40) && !(MUTATION_FAT in src.mutations))
					to_chat(src, SPAN_DANGER("You fail to push [tmob]'s fat ass out of the way."))
					now_pushing = 0
					return
			if(tmob.r_hand && istype(tmob.r_hand, /obj/item/shield/riot))
				if(prob(99))
					now_pushing = 0
					return
			if(tmob.l_hand && istype(tmob.l_hand, /obj/item/shield/riot))
				if(prob(99))
					now_pushing = 0
					return
			if(!(tmob.status_flags & CANPUSH))
				now_pushing = 0
				return

			tmob.LAssailant = src

		now_pushing = 0
		spawn(0)
			..()
			if(!ismovable(AM))
				return
			if(!now_pushing)
				now_pushing = 1

				if(!AM.anchored)
					if(pulling == AM)
						stop_pulling()
					var/t = get_dir(src, AM)
					AM.Move(get_step(AM, t))
				now_pushing = 0
			return
	return

/mob/living/verb/succumb()
	set hidden = 1
	if((src.health < 0 && src.health > -95.0))
		src.adjustOxyLoss(src.health + 200)
		src.health = 100 - src.getOxyLoss() - src.getToxLoss() - src.getFireLoss() - src.getBruteLoss()
		to_chat(src, SPAN_INFO("You have given up life and succumbed to death."))

/mob/living/proc/updatehealth()
	if(has_trait(/decl/trait/godmode))
		health = 100
		set_stat(CONSCIOUS)
	else
		health = maxHealth - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss() - getCloneLoss()

//This proc is used for mobs which are affected by pressure to calculate the amount of pressure that actually
//affects them once clothing is factored in. ~Errorage
/mob/living/proc/calculate_affecting_pressure(pressure)
	return 0

//sort of a legacy burn method for /electrocute, /shock, and the e_chair
/mob/living/proc/burn_skin(burn_amount)
	return FALSE

/mob/living/proc/adjustBodyTemp(actual, desired, incrementboost)
	var/temperature = actual
	var/difference = abs(actual - desired)	//get difference
	var/increments = difference / 10 //find how many increments apart they are
	var/change = increments * incrementboost	// Get the amount to change by (x per increment)

	// Too cold
	if(actual < desired)
		temperature += change
		if(actual > desired)
			temperature = desired
	// Too hot
	if(actual > desired)
		temperature -= change
		if(actual < desired)
			temperature = desired
//	if(ishuman(src))
		//to_world("[src] ~ [src.bodytemperature] ~ [temperature]")
	return temperature


// ++++ROCKDTBEN++++ MOB PROCS -- Ask me before touching.
// Stop! ... Hammertime! ~Carn
// I touched them without asking... I'm soooo edgy ~Erro (added nodamage checks)

/mob/living/proc/getBruteLoss()
	return bruteloss

/mob/living/proc/adjustBruteLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	bruteloss = min(max(bruteloss + amount, 0), (maxHealth * 2))

/mob/living/proc/getOxyLoss()
	return oxyloss

/mob/living/proc/adjustOxyLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	oxyloss = min(max(oxyloss + amount, 0), (maxHealth * 2))

/mob/living/proc/setOxyLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	oxyloss = amount

/mob/living/proc/getToxLoss()
	return toxloss

/mob/living/proc/adjustToxLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	toxloss = min(max(toxloss + amount, 0), (maxHealth * 2))

/mob/living/proc/setToxLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	toxloss = amount

/mob/living/proc/getFireLoss()
	return fireloss

/mob/living/proc/adjustFireLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	fireloss = min(max(fireloss + amount, 0), (maxHealth * 2))

/mob/living/proc/getCloneLoss()
	return cloneloss

/mob/living/proc/adjustCloneLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	cloneloss = min(max(cloneloss + amount, 0), (maxHealth * 2))

/mob/living/proc/setCloneLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	cloneloss = amount

/mob/living/proc/getBrainLoss()
	return brainloss

/mob/living/proc/adjustBrainLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	brainloss = min(max(brainloss + amount, 0), (maxHealth * 2))

/mob/living/proc/setBrainLoss(amount)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	brainloss = amount

// How worn out we are, which is separate from our health. See /datum/status_effect/stamina_loss.
/mob/living/proc/get_stamina_loss()
	var/datum/status_effect/stamina_loss/effect = get_status_effect(/datum/status_effect/stamina_loss)
	return effect?.amount || 0

// Wears us out, up to the provided limit.
/mob/living/proc/take_stamina_damage(amount, limit = STAMINA_LOSS_MAX)
	if(amount <= 0 || stat == DEAD || has_trait(/decl/trait/godmode))
		return
	var/datum/status_effect/incapacitating/exhausted/exhaustion = get_status_effect(/datum/status_effect/incapacitating/exhausted)
	if(isnotnull(exhaustion) && !exhaustion.take_hit(amount))
		return

	apply_status_effect(/datum/status_effect/stamina_loss, STAMINA_RECOVERY_TIME)
	var/datum/status_effect/stamina_loss/effect = get_status_effect(/datum/status_effect/stamina_loss)
	effect?.add_damage(amount, limit)

/mob/living/proc/getMaxHealth()
	return maxHealth

/mob/living/proc/setMaxHealth(newMaxHealth)
	maxHealth = newMaxHealth

// ++++ROCKDTBEN++++ MOB PROCS //END


/mob/proc/get_contents()


//Finds everything a mob is holding, including what's inside of bags, pockets, gifts and packages.
/mob/living/get_contents()
	. = list()
	. += contents
	for(var/obj/O in contents)
		. += O.return_inv()

/mob/living/proc/check_contents_for(A)
	var/list/L = src.get_contents()

	for(var/obj/B in L)
		if(B.type == A)
			return TRUE
	return FALSE


/mob/living/proc/electrocute_act(shock_damage, obj/source, siemens_coeff = 1.0)
	  return 0 //only carbon liveforms have this proc

/mob/living/emp_act(severity)
	var/list/L = src.get_contents()
	for(var/obj/O in L)
		O.emp_act(severity)
	..()

/mob/living/proc/get_organ_target()
	var/mob/shooter = src
	var/t = shooter.get_target_zone()
	if((t in list("eyes", "mouth")))
		t = "head"
	var/obj/item/organ/external/def_zone = ran_zone(t)
	return def_zone


// heal ONE external organ, organ gets randomly selected from damaged ones.
/mob/living/proc/heal_organ_damage(brute, burn)
	adjustBruteLoss(-brute)
	adjustFireLoss(-burn)
	src.updatehealth()

// damage ONE external organ, organ gets randomly selected from damaged ones.
/mob/living/proc/take_organ_damage(brute, burn)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	adjustBruteLoss(brute)
	adjustFireLoss(burn)
	src.updatehealth()

// heal MANY external organs, in random order
/mob/living/proc/heal_overall_damage(brute, burn)
	adjustBruteLoss(-brute)
	adjustFireLoss(-burn)
	src.updatehealth()

// damage MANY external organs, in random order
/mob/living/proc/take_overall_damage(brute, burn, used_weapon = null)
	if(has_trait(/decl/trait/godmode))
		return FALSE	//godmode
	adjustBruteLoss(brute)
	adjustFireLoss(burn)
	src.updatehealth()

/mob/living/proc/restore_all_organs()
	return



/mob/living/proc/revive()
	rejuvenate()
	buckled = initial(src.buckled)
	if(iscarbon(src))
		var/mob/living/carbon/C = src

		if(C.handcuffed && !initial(C.handcuffed))
			C.drop_from_inventory(C.handcuffed)
		C.handcuffed = initial(C.handcuffed)

		if(C.legcuffed && !initial(C.legcuffed))
			C.drop_from_inventory(C.legcuffed)
		C.legcuffed = initial(C.legcuffed)
	BITSET(hud_updateflag, HEALTH_HUD)
	BITSET(hud_updateflag, STATUS_HUD)
	ExtinguishMob()
	fire_stacks = 0

/mob/living/proc/rejuvenate()
	// shut down various types of badness
	setToxLoss(0)
	setOxyLoss(0)
	setCloneLoss(0)
	setBrainLoss(0)
	SetParalysis(0)
	SetStunned(0)
	SetWeakened(0)
	remove_status_effect(/datum/status_effect/stamina_loss)

	// shut down ongoing problems
	radiation = 0
	bodytemperature = T20C
	cure_disabilities()

	// fix blindness and deafness
	blinded = 0
	set_blindness(0)
	set_blurriness(0)
	set_deafness(0)
	ear_damage = 0

	// fix their speech
	set_stuttering(0)
	set_slurring(0)
	set_silence(0)

	// fix their mind
	set_confusion(0)
	set_drowsiness(0)
	remove_status_effect(/datum/status_effect/mental/druggy)
	set_dizziness(0)
	set_jitteriness(0)
	set_hallucinations(0)

	heal_overall_damage(getBruteLoss(), getFireLoss())

	// fix all of our organs
	restore_all_organs()

	if(stat == DEAD)
		tod = null

	// restore us to conciousness
	set_stat(CONSCIOUS)

	// make the icons look correct
	regenerate_icons()

	BITSET(hud_updateflag, HEALTH_HUD)
	BITSET(hud_updateflag, STATUS_HUD)
	return

/mob/living/proc/UpdateDamageIcon()
	return


/mob/living/proc/Examine_OOC()
	set category = PANEL_OOC
	set name = "Examine Meta-Info (OOC)"
	set src in view()

	if(CONFIG_GET(/decl/configuration_entry/allow_metadata))
		if(client)
			to_chat(usr, "[src]'s Metainfo:<br>[client.prefs.metadata]")
		else
			to_chat(usr, "[src] does not have any stored infomation!")
	else
		to_chat(usr, "OOC Metadata is not supported by this server!")

	return

/mob/living/Move(a, b, flag)
	if(buckled)
		return

	if(restrained())
		stop_pulling()


	var/t7 = 1
	if(restrained())
		for(var/mob/living/M in range(src, 1))
			if((M.pulling == src && M.stat == CONSCIOUS && !M.restrained()))
				t7 = null
	if((t7 && (pulling && ((get_dist(src, pulling) <= 1 || pulling.loc == loc)))))
		var/turf/T = loc
		. = ..()

		if(pulling?.loc)
			if(!isturf(pulling.loc))
				stop_pulling()
				return

		/////
		if(isnotnull(pulling) && pulling.anchored)
			stop_pulling()
			return

		if(!restrained())
			var/diag = get_dir(src, pulling)
			if((diag - 1) & diag)
			else
				diag = null
			if((get_dist(src, pulling) > 1 || diag))
				if(isliving(pulling))
					var/mob/living/M = pulling
					var/ok = 1
					if(locate(/obj/item/grab, M.grabbed_by))
						if(prob(75))
							var/obj/item/grab/G = pick(M.grabbed_by)
							if(istype(G, /obj/item/grab))
								M.visible_message(SPAN_WARNING("[G.affecting] has been pulled from [G.assailant]'s grip by [src]!"))
								//G = null
								qdel(G)
						else
							ok = 0
						if(length(M.grabbed_by))
							ok = 0
					if(ok)
						var/atom/movable/t = M.pulling
						M.stop_pulling()

						//this is the gay blood on floor shit -- Added back -- Skie
						if(M.lying && (prob(M.getBruteLoss() / 6)))
							var/turf/location = M.loc
							if(isopenturf(location))
								location.add_blood(M)
						//pull damage with injured people
							if(prob(25))
								M.adjustBruteLoss(1)
								visible_message(SPAN_WARNING("\The [M]'s wounds open more from being dragged!"))
						if(M.pull_damage())
							if(prob(25))
								M.adjustBruteLoss(2)
								visible_message(SPAN_WARNING("\The [M]'s wounds worsen terribly from being dragged!"))
								var/turf/location = M.loc
								if(isopenturf(location))
									location.add_blood(M)
									if(ishuman(M))
										var/mob/living/carbon/human/H = M
										var/blood_volume = round(H.vessel.get_reagent_amount(/datum/reagent/blood))
										if(blood_volume > 0)
											H.vessel.remove_reagent(/datum/reagent/blood, 1)


						pulling.Move(T)
						M?.start_pulling(t)
				else
					if(pulling)
						pulling.Move(T)
	else
		stop_pulling()
		. = ..()
	if(isnotnull(s_active) && !s_active.stays_open_for(src))
		s_active.close(src)

	if(update_slimes)
		for(var/mob/living/simple/slime/M in view(1, src))
			M.UpdateFeed(src)

/mob/living/verb/resist()
	set category = PANEL_IC
	set name = "Resist"

	if(!isliving(usr) || usr.next_move > world.time)
		return
	usr.next_move = world.time + 20

	var/mob/living/L = usr

	//Getting out of someone's inventory.
	if(istype(src.loc, /obj/item/holder))
		var/obj/item/holder/H = src.loc	//Get our item holder.
		var/mob/M = H.loc						//Get our mob holder (if any).
		if(istype(M))
			to_chat(M, "[H] wriggles out of your grip!")
			to_chat(src, "You wriggle out of [M]'s grip!")
		else if(isitem(H.loc))
			to_chat(src, "You struggle free of [H.loc].")
		H.release()
		return

	//Resisting control by an alien mind.
	if(istype(src.loc, /mob/living/simple/borer))
		var/mob/living/simple/borer/B = src.loc
		var/mob/living/captive_brain/H = src

		to_chat(H, SPAN_DANGER("You begin doggedly resisting the parasite's control (this will take approximately sixty seconds)."))
		to_chat(B.host, SPAN_DANGER("You feel the captive mind of [src] begin to resist your control."))

		spawn(rand(350, 450) + B.host.brainloss)
			if(!B || !B.controlling)
				return

			B.host.adjustBrainLoss(rand(5, 10))
			to_chat(H, SPAN_DANGER("With an immense exertion of will, you regain control of your body!"))
			to_chat(B.host, SPAN_DANGER("You feel control of the host brain ripped from your grasp, and retract your probosci before the wild neural impulses can damage you."))
			B.controlling = 0

			B.ckey = B.host.ckey
			B.host.ckey = H.ckey

			H.ckey = null
			H.name = "host brain"
			H.real_name = "host brain"

			B.host.verbs -= /mob/living/carbon/proc/release_control
			B.host.verbs -= /mob/living/carbon/proc/punish_host
			B.host.verbs -= /mob/living/carbon/proc/spawn_larvae

			return

	//resisting grabs (as if it helps anyone...)
	if(!L.stat && !L.restrained())
		var/resisting = 0
		for(var/obj/O in L.requests)
			L.requests.Remove(O)
			qdel(O)
			resisting++
		for(var/obj/item/grab/G in usr.grabbed_by)
			resisting++
			switch(G.state)
				if(GRAB_PASSIVE)
					qdel(G)
				if(GRAB_AGGRESSIVE)
					if(prob(60)) //same chance of breaking the grab as disarm
						L.visible_message(SPAN_WARNING("[L] has broken free of [G.assailant]'s grip!"))
						qdel(G)
				if(GRAB_NECK)
					//If the you move when grabbing someone then it's easier for them to break free. Same if the affected mob is immune to stun.
					if(((world.time - G.assailant.l_move_time < 20 || !L.is_stunned()) && prob(15)) || prob(3))
						L.visible_message(SPAN_WARNING("[L] has broken free of [G.assailant]'s headlock!"))
						qdel(G)

		if(resisting)
			L.visible_message(SPAN_DANGER("[L] resists!"))

	//pulling out taser electrodes
	if(!L.incapacitated())
		var/datum/status_effect/tased/tased = L.get_status_effect(/datum/status_effect/tased)
		if(isnotnull(tased))
			tased.pull_out(L)
			return

	//unbuckling yourself
	if(L.buckled && (L.last_special <= world.time))
		if(iscarbon(L))
			var/mob/living/carbon/C = L
			if(C.handcuffed)
				C.next_move = world.time + 100
				C.last_special = world.time + 100
				C.visible_message(
					SPAN_DANGER("[usr] attempts to unbuckle themselves!"),
					SPAN_WARNING("You attempt to unbuckle yourself. (This will take around 2 minutes and you need to stand still.)")
				)
				spawn(0)
					if(do_after(usr, 1200))
						if(!C.buckled)
							return
						C.visible_message(
							SPAN_DANGER("[usr] manages to unbuckle themselves!"),
							SPAN_INFO("You successfully unbuckle yourself.")
						)
						C.buckled.manual_unbuckle(C)
		else
			L.buckled.manual_unbuckle(L)

	//Breaking out of a locker?
	else if(src.loc && (istype(src.loc, /obj/structure/closet)))
		var/breakout_time = 2 //2 minutes by default

		var/obj/structure/closet/C = L.loc
		if(C.opened)
			return //Door's open... wait, why are you in it's contents then?
		if(istype(L.loc, /obj/structure/closet/secure))
			var/obj/structure/closet/secure/SC = L.loc
			if(!SC.locked && !SC.welded)
				return //It's a secure closet, but isn't locked. Easily escapable from, no need to 'resist'
		else
			if(!C.welded)
				return //closed but not welded...
		//	else Meh, lets just keep it at 2 minutes for now
		//		breakout_time++ //Harder to get out of welded lockers than locked lockers

		//okay, so the closet is either welded or locked... resist!!!
		usr.next_move = world.time + 100
		L.last_special = world.time + 100
		L.visible_message(
			SPAN_DANGER("The [L.loc] begins to shake violently!"),
			SPAN_WARNING("You lean on the back of \the [C] and start pushing the door open. (This will take about [breakout_time] minutes.)")
		)

		spawn(0)
			if(do_after(usr, (breakout_time * 60 * 10))) //minutes * 60seconds * 10deciseconds
				if(!C || !L || L.stat != CONSCIOUS || L.loc != C || C.opened) //closet/user destroyed OR user dead/unconcious OR user no longer in closet OR closet opened
					return

				//Perform the same set of checks as above for weld and lock status to determine if there is even still a point in 'resisting'...
				if(istype(L.loc, /obj/structure/closet/secure))
					var/obj/structure/closet/secure/SC = L.loc
					if(!SC.locked && !SC.welded)
						return
				else
					if(!C.welded)
						return

				//Well then break it!
				if(istype(usr.loc, /obj/structure/closet/secure))
					var/obj/structure/closet/secure/SC = L.loc
					SC.desc = "It appears to be broken."
					SC.icon_state = SC.icon_off
					flick(SC.icon_broken, SC)
					sleep(10)
					flick(SC.icon_broken, SC)
					sleep(10)
					SC.broken = 1
					SC.locked = 0
					usr.visible_message(
						SPAN_DANGER("\the [usr] successfully broke out of \the [SC]!"),
						SPAN_WARNING("You successfully break out!")
					)
					if(istype(SC.loc, /obj/structure/big_delivery)) //Do this to prevent contents from being opened into nullspace (read: bluespace)
						var/obj/structure/big_delivery/BD = SC.loc
						BD.attack_hand(usr)
					SC.open()
				else
					C.welded = 0
					usr.visible_message(
						SPAN_DANGER("\the [usr] successfully broke out of \the [C]!"),
						SPAN_WARNING("You successfully break out!")
					)
					if(istype(C.loc, /obj/structure/big_delivery)) //nullspace ect.. read the comment above
						var/obj/structure/big_delivery/BD = C.loc
						BD.attack_hand(usr)
					C.open()

	//drop && roll or breaking out of handcuffs
	else if(iscarbon(L))
		var/mob/living/carbon/CM = L
		if(CM.on_fire && CM.canmove)
			CM.fire_stacks -= 5
			CM.Weaken(3)
			CM.spin(32, 2)
			CM.visible_message(
				SPAN_DANGER("[CM] rolls on the floor, trying to put themselves out!"),
				SPAN_NOTICE("You stop, drop, and roll!")
			)
			sleep(30)
			if(fire_stacks <= 0)
				CM.visible_message(
					SPAN_DANGER("[CM] has successfully extinguished themselves!"),
					SPAN_NOTICE("You extinguish yourself.")
				)
				ExtinguishMob()
			return
		if(CM.handcuffed && CM.canmove && (CM.last_special <= world.time))
			CM.next_move = world.time + 100
			CM.last_special = world.time + 100
			if(MUTATION_HULK in usr.mutations) //Don't want to do a lot of logic gating here.
				CM.visible_message(
					SPAN_DANGER("[CM] is trying to break the handcuffs!"),
					SPAN_WARNING("You attempt to break your handcuffs. (This will take around 5 seconds and you need to stand still.)")
				)
				spawn(0)
					if(do_after(CM, 50))
						if(!CM.handcuffed || CM.buckled)
							return
						CM.visible_message(
							SPAN_DANGER("[CM] manages to break the handcuffs!"),
							SPAN_WARNING("You successfully break your handcuffs.")
						)
						CM.say(pick(";RAAAAAAAARGH!", ";HNNNNNNNNNGGGGGGH!", ";GWAAAAAAAARRRHHH!", "NNNNNNNNGGGGGGGGHH!", ";AAAAAAARRRGH!"))
						qdel(CM.handcuffed)
						CM.handcuffed = null
						CM.update_inv_handcuffed()
			else
				var/obj/item/handcuffs/HC = CM.handcuffed
				var/breakouttime = 1200 //A default in case you are somehow handcuffed with something that isn't an /obj/item/handcuffs type
				var/displaytime = 2 //Minutes to display in the "this will take X minutes."
				if(istype(HC)) //If you are handcuffed with actual handcuffs... Well what do I know, maybe someone will want to handcuff you with toilet paper in the future...
					breakouttime = HC.breakouttime
					displaytime = breakouttime / 600 //Minutes
				CM.visible_message(
					SPAN_DANGER("[usr] attempts to remove \the [HC]!"),
					SPAN_WARNING("You attempt to remove \the [HC]. (This will take around [displaytime] minutes and you need to stand still.)")
				)
				spawn(0)
					if(do_after(CM, breakouttime))
						if(!CM.handcuffed || CM.buckled)
							return // time leniency for lag which also might make this whole thing pointless but the server lags so hard that 40s isn't lenient enough - Quarxink
						CM.visible_message(
							SPAN_DANGER("[CM] manages to remove the handcuffs!"),
							SPAN_INFO("You successfully remove \the [CM.handcuffed].")
						)
						CM.drop_from_inventory(CM.handcuffed)

		else if(CM.legcuffed && CM.canmove && (CM.last_special <= world.time))
			CM.next_move = world.time + 100
			CM.last_special = world.time + 100
			if(MUTATION_HULK in usr.mutations) //Don't want to do a lot of logic gating here.
				CM.visible_message(
					SPAN_DANGER("[CM] is trying to break the legcuffs!"),
					SPAN_WARNING("You attempt to break your legcuffs. (This will take around 5 seconds and you need to stand still.)")
				)
				spawn(0)
					if(do_after(CM, 50))
						if(!CM.legcuffed || CM.buckled)
							return
						CM.visible_message(
							SPAN_DANGER("[CM] manages to break the legcuffs!"),
							SPAN_WARNING("You successfully break your legcuffs.")
						)
						CM.say(pick(";RAAAAAAAARGH!", ";HNNNNNNNNNGGGGGGH!", ";GWAAAAAAAARRRHHH!", "NNNNNNNNGGGGGGGGHH!", ";AAAAAAARRRGH!"))
						qdel(CM.legcuffed)
						CM.legcuffed = null
						CM.update_inv_legcuffed()
			else
				var/obj/item/legcuffs/HC = CM.legcuffed
				var/breakouttime = 1200 //A default in case you are somehow legcuffed with something that isn't an /obj/item/legcuffs type
				var/displaytime = 2 //Minutes to display in the "this will take X minutes."
				if(istype(HC)) //If you are legcuffed with actual legcuffs... Well what do I know, maybe someone will want to legcuff you with toilet paper in the future...
					breakouttime = HC.breakouttime
					displaytime = breakouttime / 600 //Minutes
				CM.visible_message(
					SPAN_DANGER("[usr] attempts to remove \the [HC]!"),
					SPAN_WARNING("You attempt to remove \the [HC]. (This will take around [displaytime] minutes and you need to stand still.)")
				)
				spawn(0)
					if(do_after(CM, breakouttime))
						if(!CM.legcuffed || CM.buckled)
							return // time leniency for lag which also might make this whole thing pointless but the server lags so hard that 40s isn't lenient enough - Quarxink
						CM.visible_message(
							SPAN_DANGER("[CM] manages to remove the legcuffs!"),
							SPAN_INFO("You successfully remove \the [CM.legcuffed].")
						)
						CM.drop_from_inventory(CM.legcuffed)
						CM.legcuffed = null
						CM.update_inv_legcuffed()

/mob/living/verb/lay_down()
	set category = PANEL_IC
	set name = "Rest"

	resting = !resting
	to_chat(src, SPAN_INFO("You are now [resting ? "resting" : "getting up"]."))

/mob/living/proc/handle_ventcrawl(obj/machinery/atmospherics/unary/vent_pump/vent_found = null, ignore_items = 0) // -- TLE -- Merged by Carn
	if(stat)
		to_chat(src, "You must be conscious to do this!")
		return
	if(lying)
		to_chat(src, "You can't vent crawl while you're stunned!")
		return

	var/special_fail_msg = can_use_vents()
	if(special_fail_msg)
		to_chat(src, SPAN_WARNING("[special_fail_msg]"))
		return

	if(vent_found) // one was passed in, probably from vent/AltClick()
		if(vent_found.welded)
			to_chat(src, "That vent is welded shut.")
			return
		if(!vent_found.Adjacent(src))
			return // don't even acknowledge that
	else
		for(var/obj/machinery/atmospherics/unary/vent_pump/v in range(1, src))
			if(!v.welded)
				if(v.Adjacent(src))
					vent_found = v
	if(!vent_found)
		to_chat(src, "You'll need a non-welded vent to crawl into!")
		return

	if(!vent_found.network || !length(vent_found.network.normal_members))
		to_chat(src, "This vent is not connected to anything.")
		return

	var/list/vents = list()
	for(var/obj/machinery/atmospherics/unary/vent_pump/temp_vent in vent_found.network.normal_members)
		if(temp_vent.welded)
			continue
		if(temp_vent in loc)
			continue
		var/turf/T = GET_TURF(temp_vent)

		if(isnull(T) || T.z != loc.z)
			continue

		var/i = 1
		var/index = "[T.loc.name]\[[i]\]"
		while(index in vents)
			i++
			index = "[T.loc.name]\[[i]\]"
		vents[index] = temp_vent
	if(!length(vents))
		to_chat(src, SPAN_WARNING("There are no available vents to travel to, they could be welded."))
		return

	var/obj/selection = input(src, "Select a destination.", "Duct System") as null | anything in sortAssoc(vents)
	if(!selection)
		return

	if(!vent_found.Adjacent(src))
		to_chat(src, "Never mind, you left.")
		return

	if(!ignore_items)
		special_fail_msg = get_vent_item_problem()
		if(special_fail_msg)
			to_chat(src, SPAN_WARNING("[special_fail_msg]"))
			return

	if(isslime(src))
		var/mob/living/simple/slime/S = src
		if(S.Victim)
			to_chat(src, SPAN_WARNING("You'll have to let [S.Victim] go or finish eating \him first."))
			return

	var/obj/machinery/atmospherics/unary/vent_pump/target_vent = vents[selection]
	if(!target_vent)
		return

	visible_message("<B>[src] scrambles into the ventilation ducts!</B>")
	abstract_move(target_vent)

	var/travel_time = round(get_dist(loc, target_vent.loc) / 2)

	spawn(travel_time)

		if(!target_vent)
			return
		for(var/mob/O in hearers(target_vent, null))
			O.show_message("You hear something squeezing through the ventilation ducts.",2)

		sleep(travel_time)

		if(!target_vent)
			return
		if(target_vent.welded)			//the vent can be welded while alien scrolled through the list or travelled.
			target_vent = vent_found 	//travel back. No additional time required.
			to_chat(src, SPAN_WARNING("The vent you were heading to appears to be welded."))
		abstract_move(target_vent.loc)
		var/area/new_area = GET_AREA(src)
		new_area?.Entered(src)

// Returns the reason why we can't crawl through vents, or null if we can.
/mob/living/proc/can_use_vents()
	if(!(/mob/living/proc/ventcrawl in verbs))
		return "You can't fit into that vent."
	if(istype(loc, /obj/item/holder))
		return "You can't reach a vent while you're being carried!"
	if(!isturf(loc))
		return "You can't reach a vent from in here!"
	return null

// Returns the reason why what we've got on us stops us from fitting into a vent, or null if it doesn't.
/mob/living/proc/get_vent_item_problem()
	for(var/obj/item/carried_item in contents)
		if(is_own_organ(carried_item))
			continue
		if(!istype(carried_item, /obj/item/implant) && !istype(carried_item, /obj/item/clothing/mask/facehugger)) // If it's not an implant or a facehugger.
			return "You can't be carrying items or have items equipped when vent crawling!"
	return null

/mob/living/proc/has_brain()
	return TRUE

/mob/living/carbon/proc/spin(spintime, speed)
	spawn()
		var/D = dir
		while(spintime >= speed)
			sleep(speed)
			switch(D)
				if(NORTH)
					D = EAST
				if(SOUTH)
					D = WEST
				if(EAST)
					D = SOUTH
				if(WEST)
					D = NORTH
			set_dir(D)
			spintime -= speed
	return