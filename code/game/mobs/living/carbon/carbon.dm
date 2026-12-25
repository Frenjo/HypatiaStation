/mob/living/carbon/begin_life()
	. = ..()
	if(!.)
		return

	// Increase germ_level regularly
	if(germ_level < GERM_LEVEL_AMBIENT && prob(80))	//if you're just standing there, you shouldn't get more germs beyond an ambient level
		germ_level++

/mob/living/carbon/finish_life()
	. = ..()
	// Grabbing
	for(var/obj/item/grab/G in src)
		G.process()

// Works out what we can see through walls and in the dark. Humans have their own way of doing this.
/mob/living/carbon/proc/update_sight()
	if(stat == DEAD || (MUTATION_XRAY in mutations))
		sight |= SEE_TURFS
		sight |= SEE_MOBS
		sight |= SEE_OBJS
		see_in_dark = 8
		see_invisible = SEE_INVISIBLE_LEVEL_TWO
	else if(stat != DEAD)
		sight &= ~SEE_TURFS
		sight &= ~SEE_MOBS
		sight &= ~SEE_OBJS
		see_in_dark = 2
		see_invisible = SEE_INVISIBLE_LIVING

/mob/living/carbon/handle_regular_hud_updates()
	if(isnull(client))
		return FALSE

	update_sight()
	hud_used?.update_elements()

	client.screen.Remove(GLOBL.global_hud.blurry, GLOBL.global_hud.druggy, GLOBL.global_hud.vimpaired)

	if(stat != DEAD && !blinded)
		if(has_trait(/decl/trait/nearsighted))
			client.screen += GLOBL.global_hud.vimpaired

		if(has_blurry_eyes())
			client.screen += GLOBL.global_hud.blurry

		if(is_druggy())
			client.screen += GLOBL.global_hud.druggy

	if(stat != DEAD)
		if(machine)
			if(!machine.check_eye(src))
				reset_view(null)
		else
			if(client && !client.adminobs)
				reset_view(null)

	return TRUE

/mob/living/carbon/Move(NewLoc, direct)
	. = ..()
	if(.)
		if(nutrition && stat != DEAD && gets_hungry())
			nutrition -= HUNGER_FACTOR/10
			if(IS_RUNNING(src))
				nutrition -= HUNGER_FACTOR / 10
		if((MUTATION_FAT in mutations) && IS_RUNNING(src) && bodytemperature <= 360)
			bodytemperature += 2

		// Moving around increases germ_level faster
		if(germ_level < GERM_LEVEL_MOVE_CAP && prob(8))
			germ_level++

/mob/living/carbon/relaymove(mob/user, direction)
	if(user in src.stomach_contents)
		if(prob(40))
			for(var/mob/M in hearers(4, src))
				if(isnotnull(M.client))
					M.show_message(SPAN_WARNING("You hear something rumbling inside [src]'s stomach..."), 2)
			var/obj/item/I = user.get_active_hand()
			if(I?.force)
				var/d = rand(round(I.force / 4), I.force)
				take_stomach_damage(d)
				user.visible_message(SPAN_DANGER("[user] attacks [src]'s stomach wall with the [I.name]!"))
				playsound(user.loc, 'sound/effects/attackblob.ogg', 50, 1)

				if(prob(getBruteLoss() - 50))
					for(var/atom/movable/A in stomach_contents)
						A.forceMove(loc)
						stomach_contents.Remove(A)
					gib()

/mob/living/carbon/gib()
	for(var/mob/M in src)
		if(is_own_nymph(M)) // We'll split apart into these when we die.
			continue
		if(M in stomach_contents)
			stomach_contents.Remove(M)
		M.forceMove(loc)
		visible_message(SPAN_DANGER("[M] bursts out of [src]!"))
	. = ..(null, 1)

/mob/living/carbon/attack_hand(mob/living/carbon/M)
	if(!iscarbon(M))
		return

	var/obj/item/organ/external/temp = M.get_active_hand_organ()
	if(temp && !temp.is_usable())
		to_chat(M, SPAN_WARNING("You can't use your [temp.display_name]!"))
		return

	for(var/datum/disease/D in viruses)
		if(D.spread_by_touch())
			M.contract_disease(D, 0, 1, CONTACT_HANDS)

	for(var/datum/disease/D in M.viruses)
		if(D.spread_by_touch())
			contract_disease(D, 0, 1, CONTACT_HANDS)

/mob/living/carbon/attack_paw(mob/living/carbon/M)
	if(!iscarbon(M))
		return

	for(var/datum/disease/D in viruses)
		if(D.spread_by_touch())
			M.contract_disease(D, 0, 1, CONTACT_HANDS)

	for(var/datum/disease/D in M.viruses)
		if(D.spread_by_touch())
			contract_disease(D, 0, 1, CONTACT_HANDS)

/mob/living/carbon/electrocute_act(shock_damage, obj/source, siemens_coeff = 1.0)
	if(has_trait(/decl/trait/godmode))
		return 0	//godmode
	shock_damage *= siemens_coeff
	if(shock_damage < 1)
		return 0
	take_overall_damage(0, shock_damage, used_weapon = "Electrocution")
	//src.burn_skin(shock_damage)
	//src.adjustFireLoss(shock_damage) //burn_skin will do this for us
	//src.updatehealth()
	visible_message(
		SPAN_WARNING("[src] was shocked by the [source]!"), \
		SPAN_DANGER("You feel a powerful shock course through your body!"), \
		SPAN_WARNING("You hear a heavy electrical crack.") \
	)
//	if(src.stunned < shock_damage)	src.stunned = shock_damage
	Stun(10)//This should work for now, more is really silly and makes you lay there forever
//	if(src.weakened < 20*siemens_coeff)	src.weakened = 20*siemens_coeff
	Weaken(10)
	return shock_damage

/mob/living/carbon/rejuvenate()
	. = ..()
	nutrition = 400

// Returns TRUE if we need to eat.
/mob/living/carbon/proc/gets_hungry()
	return TRUE

/mob/living/carbon/proc/swap_hand()
	var/obj/item/item_in_hand = get_active_hand()
	if(item_in_hand?.is_wielded()) //this segment checks if the item in your hand is twohanded.
		to_chat(usr, SPAN_WARNING("Your other hand is too busy holding the [item_in_hand.name]."))
		return
	hand = !hand
	if(hud_used.l_hand_hud_object && hud_used.r_hand_hud_object)
		if(hand)	//This being 1 means the left hand is in use
			hud_used.l_hand_hud_object.icon_state = "hand_active"
			hud_used.r_hand_hud_object.icon_state = "hand_inactive"
		else
			hud_used.l_hand_hud_object.icon_state = "hand_inactive"
			hud_used.r_hand_hud_object.icon_state = "hand_active"
	return

/mob/living/carbon/proc/activate_hand(selhand) //0 or "r" or "right" for right hand; 1 or "l" or "left" for left hand.
	if(istext(selhand))
		selhand = lowertext(selhand)

		if(selhand == "right" || selhand == "r")
			selhand = 0
		if(selhand == "left" || selhand == "l")
			selhand = 1

	if(selhand != src.hand)
		swap_hand()

// Called when somebody that we've swallowed attacks us from the inside.
/mob/living/carbon/proc/take_stomach_damage(amount)
	take_organ_damage(amount)

/mob/living/carbon/proc/help_shake_act(mob/living/carbon/M)
	if(health < CONFIG_GET(/decl/configuration_entry/health_threshold_crit))
		return

	var/datum/status_effect/tased/tased = get_status_effect(/datum/status_effect/tased)
	if(isnotnull(tased))
		tased.pull_out(M)
		return

	var/t_him = "it"
	if(gender == MALE)
		t_him = "him"
	else if(gender == FEMALE)
		t_him = "her"
	AdjustSleeping(-5)
	if(!is_sleeping())
		resting = 0
	AdjustParalysis(-3)
	AdjustStunned(-3)
	AdjustWeakened(-3)
	playsound(src, 'sound/weapons/melee/thudswoosh.ogg', 50, 1, -1)
	M.visible_message(
		SPAN_INFO("[M] shakes [src] trying to wake [t_him] up!"), \
		SPAN_INFO("You shake [src] trying to wake [t_him] up!"), \
	)

// Helps us to breathe for a bit if we're in critical condition.
/mob/living/carbon/proc/receive_cpr(mob/living/carbon/M)
	set waitfor = FALSE

	if(receiving_cpr)
		to_chat(M, SPAN_WARNING("Somebody's already performing CPR on [src]!"))
		return

	receiving_cpr = TRUE
	visible_message(SPAN_DANGER("[M] is trying to perform CPR on [src]!"))
	var/finished = handled_by(M, HUMAN_STRIP_DELAY)
	receiving_cpr = FALSE
	if(!finished)
		return
	if(health <= CONFIG_GET(/decl/configuration_entry/health_threshold_dead) || health >= CONFIG_GET(/decl/configuration_entry/health_threshold_crit))
		return

	adjustOxyLoss(-min(getOxyLoss(), 5)) //Pre-merge level, less healing, more prevention of dieing.
	updatehealth()
	M.visible_message(
		SPAN_WARNING("[M] performs CPR on [src]!"),
		SPAN_INFO("You perform CPR on [src]!")
	)
	to_chat(src, SPAN_INFO_B("You feel a breath of fresh air enter your lungs. It feels good."))
	to_chat(M, SPAN_WARNING("Repeat at least every 7 seconds."))

/mob/living/carbon/proc/eyecheck()
	return 0

// ++++ROCKDTBEN++++ MOB PROCS -- Ask me before touching.
// Stop! ... Hammertime! ~Carn

// Turns us into the person that the provided DNA came from, without changing the original.
/mob/living/carbon/proc/copy_dna(datum/dna/source)
	dna = source.Clone()
	on_dna_copied()
	UpdateAppearance()
	domutcheck(src, null)

// Lets us take on the name and species that are in our new DNA.
/mob/living/carbon/proc/on_dna_copied()
	real_name = dna.real_name

// Returns TRUE if something stops us from slipping over.
/mob/living/carbon/proc/is_slip_proof()
	return FALSE

// Takes our brain out and moves it to the provided location, then returns it.
// Returns null if it's already been taken. Anybody who doesn't have brain organs gives an ordinary one.
/mob/living/carbon/proc/take_brain(atom/new_loc)
	RETURN_TYPE(/obj/item/organ/internal/brain)
	if(brain_op_stage == 4)
		return null
	brain_op_stage = 4
	return new /obj/item/organ/internal/brain(new_loc)

// ++++ROCKDTBEN++++ MOB PROCS //END

/mob/living/carbon/clean_blood()
	. = ..()
	update_icons()	//apply the now updated overlays to the mob


//Throwing stuff

/mob/living/carbon/proc/toggle_throw_mode()
	if(in_throw_mode)
		throw_mode_off()
	else
		throw_mode_on()

/mob/living/carbon/proc/throw_mode_off()
	in_throw_mode = FALSE
	hud_used?.throw_icon?.icon_state = "act_throw_off"

/mob/living/carbon/proc/throw_mode_on()
	in_throw_mode = TRUE
	hud_used?.throw_icon?.icon_state = "act_throw_on"

/mob/proc/throw_item(atom/target)
	return

/mob/living/carbon/throw_item(atom/target)
	throw_mode_off()
	if(stat || isnull(target))
		return
	if(target.type == /atom/movable/screen)
		return

	var/atom/movable/item = get_active_hand()
	if(isnull(item))
		return

	if(istype(item, /obj/item/grab))
		var/obj/item/grab/G = item
		item = G.thrown() //throw the person instead of the grab
	else if(istype(item, /obj/item/holder))
		var/obj/item/holder/holder = item
		item = holder.release() // Whoever's being held gets thrown too.

	if(ismob(item))
		var/turf/start_T = GET_TURF(src) //Get the start and target tile for the descriptors
		var/turf/end_T = GET_TURF(target)
		if(isnotnull(start_T) && isnotnull(end_T))
			var/mob/M = item
			var/start_T_descriptor = "<font color='#6b5d00'>tile at [start_T.x], [start_T.y], [start_T.z] in area [GET_AREA(start_T)]</font>"
			var/end_T_descriptor = "<font color='#6b4400'>tile at [end_T.x], [end_T.y], [end_T.z] in area [GET_AREA(end_T)]</font>"

			M.attack_log += "\[[time_stamp()]\] <font color='orange'>Has been thrown by [name] ([ckey]) from [start_T_descriptor] with the target [end_T_descriptor]</font>"
			attack_log += "\[[time_stamp()]\] <font color='red'>Has thrown [M.name] ([M.ckey]) from [start_T_descriptor] with the target [end_T_descriptor]</font>"
			msg_admin_attack("[name] ([ckey]) has thrown [M.name] ([M.ckey]) from [start_T_descriptor] with the target [end_T_descriptor] (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[x];Y=[y];Z=[z]'>JMP</a>)")

	if(isnull(item))
		return // Grab processing has a chance of returning null.

	if(isitem(item))
		drop_from_inventory(item)
	else
		item.reset_plane_and_layer()
		item.forceMove(loc)

	//actually throw it!
	if(!GC_DESTROYED(item)) // Some things delete themselves when they're dropped.
		visible_message(SPAN_WARNING("[src] has thrown [item]."))

		if(isnull(lastarea))
			lastarea = GET_AREA(src)
		if(isspace(loc) || !lastarea.has_gravity)
			inertia_dir = get_dir(target, src)
			step(src, inertia_dir)

		item.throw_at(target, item.throw_range, item.throw_speed)

/mob/living/carbon/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	..()
	bodytemperature = max(bodytemperature, BODYTEMP_HEAT_DAMAGE_LIMIT + 10)

/mob/living/carbon/restrained()
	if(isnotnull(handcuffed))
		return TRUE
	return ..()

// Tries to get us out of whatever is in our handcuff or legcuff slot, which takes a while.
/mob/living/carbon/proc/break_out_of(slot, cuff_name)
	next_move = world.time + 100
	last_special = world.time + 100

	// Not every carbon mob lists its cuff slots, so this asks the slot itself.
	var/decl/inventory_slot/cuff_slot = GET_DECL_INSTANCE(slot)
	var/obj/item/cuffs = cuff_slot.get_item(src)
	if(MUTATION_HULK in mutations)
		visible_message(
			SPAN_DANGER("[src] is trying to break the [cuff_name]!"),
			SPAN_WARNING("You attempt to break your [cuff_name]. (This will take around 5 seconds and you need to stand still.)")
		)
		spawn(0)
			if(do_after(src, 5 SECONDS))
				cuffs = cuff_slot.get_item(src)
				if(isnull(cuffs) || buckled)
					return
				visible_message(
					SPAN_DANGER("[src] manages to break the [cuff_name]!"),
					SPAN_WARNING("You successfully break your [cuff_name].")
				)
				say(pick(";RAAAAAAAARGH!", ";HNNNNNNNNNGGGGGGH!", ";GWAAAAAAAARRRHHH!", "NNNNNNNNGGGGGGGGHH!", ";AAAAAAARRRGH!"))
				qdel(cuffs)
		return

	var/breakout_time = 2 MINUTES // A default in case we're somehow cuffed with something else, maybe someone will want to handcuff you with toilet paper in the future...
	if(istype(cuffs, /obj/item/handcuffs))
		breakout_time = astype(cuffs, /obj/item/handcuffs).breakouttime
	else if(istype(cuffs, /obj/item/legcuffs))
		breakout_time = astype(cuffs, /obj/item/legcuffs).breakouttime
	visible_message(
		SPAN_DANGER("[src] attempts to remove \the [cuffs]!"),
		SPAN_WARNING("You attempt to remove \the [cuffs]. (This will take around [breakout_time / (1 MINUTE)] minutes and you need to stand still.)")
	)
	spawn(0)
		if(do_after(src, breakout_time))
			cuffs = cuff_slot.get_item(src)
			if(isnull(cuffs) || buckled)
				return // time leniency for lag which also might make this whole thing pointless but the server lags so hard that 40s isn't lenient enough - Quarxink
			visible_message(
				SPAN_DANGER("[src] manages to remove the [cuff_name]!"),
				SPAN_INFO("You successfully remove \the [cuffs].")
			)
			drop_from_inventory(cuffs)

// Wanders around and does the odd emote if there's nobody controlling us.
// The emotes are a list of /decl/emote typepaths.
/mob/living/carbon/proc/idle_about(wander_chance, list/idle_emotes)
	if(isnotnull(client) || stat != CONSCIOUS)
		return
	if(prob(wander_chance) && canmove && isturf(loc) && isnull(pulledby)) // We won't move if we're being pulled.
		step(src, pick(GLOBL.cardinal))
	if(length(idle_emotes) && prob(1))
		var/decl/emote/idle_emote = GET_DECL_INSTANCE(pick(idle_emotes))
		idle_emote.do_emote(src)

// Returns the typepath of the species whose viruses we can catch, which is our greater form's if we're a lesser form.
/mob/living/carbon/proc/get_virus_species()
	return null

//generates realistic-ish pulse output based on preset levels
/mob/living/carbon/proc/get_pulse(method)	//method 0 is for hands, 1 is for machines, more accurate
	var/temp = 0								//see setup.dm:694
	switch(pulse)
		if(PULSE_NONE)
			return "0"
		if(PULSE_SLOW)
			temp = rand(40, 60)
			return num2text(method ? temp : temp + rand(-10, 10))
		if(PULSE_NORM)
			temp = rand(60, 90)
			return num2text(method ? temp : temp + rand(-10, 10))
		if(PULSE_FAST)
			temp = rand(90, 120)
			return num2text(method ? temp : temp + rand(-10, 10))
		if(PULSE_2FAST)
			temp = rand(120, 160)
			return num2text(method ? temp : temp + rand(-10, 10))
		if(PULSE_THREADY)
			return method ? ">250" : "extremely weak and fast, patient's artery feels like a thread"
//			output for machines^	^^^^^^^output for people^^^^^^^^^

/mob/living/carbon/verb/mob_sleep()
	set category = PANEL_IC
	set name = "Sleep"

	if(usr.is_sleeping())
		to_chat(usr, SPAN_WARNING("You are already sleeping."))
		return
	if(alert(src, "You sure you want to sleep for a while?", "Sleep", "Yes", "No") == "Yes")
		usr.Sleeping(20) //Short nap

/mob/living/carbon/Bump(atom/movable/AM, yes)
	if(now_pushing || !yes)
		return
	..()
	if(iscarbon(AM) && prob(10))
		spread_disease_to(AM, "Contact")

//Brain slug proc for voluntary removal of control.
/mob/living/carbon/proc/release_control()
	set category = "Alien"
	set name = "Release Control"
	set desc = "Release control of your host's body."

	var/mob/living/simple/borer/B = has_brain_worms()
	if(isnull(B))
		return

	if(B.controlling)
		to_chat(src, SPAN_DANGER("You withdraw your probosci, releasing control of [B.host_brain]."))
		to_chat(B.host_brain, SPAN_DANGER("Your vision swims as the alien parasite releases control of your body."))
		B.ckey = ckey
		B.controlling = FALSE
	if(isnotnull(B.host_brain.ckey))
		ckey = B.host_brain.ckey
		B.host_brain.ckey = null
		B.host_brain.name = "host brain"
		B.host_brain.real_name = "host brain"

	verbs.Remove(/mob/living/carbon/proc/release_control)
	verbs.Remove(/mob/living/carbon/proc/punish_host)
	verbs.Remove(/mob/living/carbon/proc/spawn_larvae)

//Brain slug proc for tormenting the host.
/mob/living/carbon/proc/punish_host()
	set category = "Alien"
	set name = "Torment host"
	set desc = "Punish your host with agony."

	var/mob/living/simple/borer/B = has_brain_worms()
	if(isnull(B))
		return

	if(B.host_brain.ckey)
		to_chat(src, SPAN_DANGER("You send a punishing spike of psychic agony lancing into your host's brain."))
		to_chat(B.host_brain, SPAN_DANGER("<FONT size=3>Horrific, burning agony lances through you, ripping a soundless scream from your trapped mind!</FONT>"))

//Check for brain worms in head.
/mob/proc/has_brain_worms()
	for(var/I in contents)
		if(istype(I, /mob/living/simple/borer))
			return I

	return 0

/mob/living/carbon/proc/spawn_larvae()
	set category = "Alien"
	set name = "Reproduce"
	set desc = "Spawn several young."

	var/mob/living/simple/borer/B = has_brain_worms()
	if(isnull(B))
		return

	if(B.chemicals >= 100)
		to_chat(src, SPAN_DANGER("Your host twitches and quivers as you rapdly excrete several larvae from your sluglike body."))
		visible_message(SPAN_DANGER("[src] heaves violently, expelling a rush of vomit and a wriggling, sluglike creature!"))
		B.chemicals -= 100

		new /obj/effect/decal/cleanable/vomit(GET_TURF(src))
		playsound(loc, 'sound/effects/splat.ogg', 50, 1)
		new /mob/living/simple/borer(GET_TURF(src))
	else
		to_chat(src, "You do not have enough chemicals stored to reproduce.")