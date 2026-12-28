/****************************************************
				EXTERNAL ORGANS
****************************************************/
/obj/item/organ/external
	icon = 'icons/mob/human_races/r_human.dmi'

	var/icon_name = null
	var/body_part = null
	var/icon_position = 0

	var/damage_state = "00"
	var/brute_dam = 0
	var/burn_dam = 0
	var/max_damage = 0
	var/last_dam = -1

	var/display_name
	var/list/wounds = list()
	var/number_wounds = 0 // cache the number of wounds, which is NOT wounds.len!

	var/tmp/perma_injury = 0
	var/tmp/destspawn = 0 //Has it spawned the broken limb?
	var/tmp/amputated = 0 //Whether this has been cleanly amputated, thus causing no pain
	var/min_broken_damage = 30

	var/obj/item/organ/external/parent
	var/list/obj/item/organ/external/children

	// Internal organs of this body part
	var/list/obj/item/organ/internal/internal_organs

	var/broken_description

	var/status = 0
	var/open = 0
	var/stage = 0
	var/cavity = 0
	var/sabotaged = 0 //If a prosthetic limb is emagged, it will detonate when it fails.
	var/robot_part_type = null // The typepath of the robot part that falls off instead of us if we're robotic, if there is one.

	var/list/datum/autopsy_data/autopsy_data = list()
	var/list/trace_chemicals = list() // traces of chemicals in the organ,
									  // links chemical IDs to number of ticks for which they'll stay in the blood

	var/obj/item/hidden = null
	var/list/implants = list()

	var/rot_ticks = 0 // How many ticks we've been rotting for since we came off or our owner died, see organ_decay.dm.

	// how often wounds should be updated, a higher number means less often
	var/wound_update_accuracy = 1


// Making one inside of somebody attaches it to them, unless it has just come off of somebody else.
/obj/item/organ/external/New(atom/new_loc, mob/living/carbon/human/lost_by)
	. = ..()
	if(istype(lost_by))
		on_severed(lost_by)
	else if(ishuman(new_loc))
		attach(new_loc)

/obj/item/organ/external/Destroy()
	for(var/obj/item/implant/implant in implants)
		implant.part = null
	implants.Cut()
	internal_organs = null
	hidden = null
	return ..()

/obj/item/organ/external/attach(mob/living/carbon/human/new_owner)
	. = ..()
	owner.organs += src
	owner.organs_by_name[organ_tag] = src
	parent = owner.organs_by_name[parent_organ]
	if(isnotnull(parent))
		LAZYADD(parent.children, src)

/obj/item/organ/external/remove()
	if(isnull(owner))
		return
	if(isnotnull(parent))
		LAZYREMOVE(parent.children, src)
		parent = null
	for_no_type_check(var/obj/item/organ/external/child, children)
		child.parent = null
	children = null
	owner.organs -= src
	owner.bad_external_organs -= src
	if(owner.organs_by_name[organ_tag] == src)
		owner.organs_by_name -= organ_tag
	return ..()

// Swaps us with another limb of the same kind, which takes our place on our owner.
// This doesn't move us anywhere, so we should be moved or deleted afterwards.
/obj/item/organ/external/proc/replace_with(obj/item/organ/external/new_limb)
	var/mob/living/carbon/human/H = owner
	var/position = H.organs.Find(src)
	var/list/obj/item/organ/external/attached_limbs = children?.Copy()
	remove()

	new_limb.forceMove(H)
	new_limb.attach(H)
	H.organs.Remove(new_limb)
	H.organs.Insert(position, new_limb)
	H.bad_external_organs |= new_limb
	for_no_type_check(var/obj/item/organ/external/limb, attached_limbs)
		limb.parent = new_limb
		LAZYADD(new_limb.children, limb)

// Swaps us with a new limb of the provided type, which takes on our injuries if keep_injuries is TRUE.
// Anything that's still inside of us is kept.
/obj/item/organ/external/proc/swap_type(new_type, keep_injuries)
	RETURN_TYPE(/obj/item/organ/external)

	var/obj/item/organ/external/new_limb = new new_type(null)
	if(keep_injuries)
		copy_injuries_to(new_limb)
	move_items_to(new_limb)
	new_limb.internal_organs = internal_organs
	internal_organs = null
	replace_with(new_limb)
	qdel(src)
	return new_limb

// Moves any implants, shrapnel and hidden items over to the limb that's replacing us.
/obj/item/organ/external/proc/move_items_to(obj/item/organ/external/new_limb)
	for(var/obj/item/implant/implant in implants)
		implant.part = new_limb
	new_limb.implants += implants
	new_limb.hidden = hidden
	implants.Cut()
	hidden = null

/****************************************************
			   DAMAGE PROCS
****************************************************/

/obj/item/organ/external/emp_act(severity)
	if(isnull(owner) || !(status & ORGAN_ROBOT))	//meatbags do not care about EMP
		return
	var/probability = 30
	var/damage = 15
	if(severity == 2)
		probability = 1
		damage = 3
	if(prob(probability))
		droplimb(1)
	else
		take_damage(damage, 0, 1, 1, used_weapon = "EMP")

/obj/item/organ/external/proc/take_damage(brute, burn, sharp, edge, used_weapon = null, list/forbidden_limbs = list())
	if((brute <= 0) && (burn <= 0))
		return 0

	if(isnull(owner) || status & ORGAN_DESTROYED)
		return 0
	if(owner.limbs_modify_damage())
		brute *= owner.species.brute_mod || 1
		burn *= owner.species.burn_mod || 1
	else if(status & ORGAN_ROBOT)
		brute *= 0.66 //~2/3 damage for ROBOLIMBS
		burn *= 0.66 //~2/3 damage for ROBOLIMBS

	//If limb took enough damage, try to cut or tear it off
	if(body_part != UPPER_TORSO && body_part != LOWER_TORSO) //as hilarious as it is, getting hit on the chest too much shouldn't effectively gib you.
		if(CONFIG_GET(/decl/configuration_entry/limbs_can_break) && brute_dam >= max_damage * (CONFIG_GET(/decl/configuration_entry/organ_health_multiplier) / 100))
			if((edge && prob(5 * brute)) || (brute > 20 && prob(2 * brute)))
				droplimb(1)
				return

	// High brute damage or sharp objects may damage internal organs
	if(internal_organs != null) if((sharp && brute >= 5) || brute >= 10) if(prob(5))
		// Damage an internal organ
		var/obj/item/organ/internal/I = pick(internal_organs)
		I.take_damage(brute / 2)
		brute -= brute / 2

	if(status & ORGAN_BROKEN && prob(40) && brute)
		owner.emote("scream")	//getting hit on broken hand hurts
	if(used_weapon)
		add_autopsy_data("[used_weapon]", brute + burn)

	var/can_cut = (prob(brute * 2) || sharp) && !(status & ORGAN_ROBOT)
	// If the limbs can break, make sure we don't exceed the maximum damage a limb can take before breaking
	if((brute_dam + burn_dam + brute + burn) < max_damage || !CONFIG_GET(/decl/configuration_entry/limbs_can_break))
		if(brute)
			if(can_cut)
				createwound(CUT, brute)
			else
				createwound(BRUISE, brute)
		if(burn)
			createwound(BURN, burn)
	else
		//If we can't inflict the full amount of damage, spread the damage in other ways
		//How much damage can we actually cause?
		var/can_inflict = max_damage * (CONFIG_GET(/decl/configuration_entry/organ_health_multiplier) / 100) - (brute_dam + burn_dam)
		if(can_inflict)
			if(brute > 0)
				//Inflict all burte damage we can
				if(can_cut)
					createwound(CUT, min(brute, can_inflict))
				else
					createwound(BRUISE, min(brute, can_inflict))
				var/temp = can_inflict
				//How much mroe damage can we inflict
				can_inflict = max(0, can_inflict - brute)
				//How much brute damage is left to inflict
				brute = max(0, brute - temp)

			if(burn > 0 && can_inflict)
				//Inflict all burn damage we can
				createwound(BURN, min(burn, can_inflict))
				//How much burn damage is left to inflict
				burn = max(0, burn - can_inflict)
		//If there are still hurties to dispense
		if(burn || brute)
			if(status & ORGAN_ROBOT)
				update_damages()
				droplimb(1) //Robot limbs just kinda fail at full damage.
				if(isnull(owner)) // We've come off.
					return TRUE
			else
				//List organs we can pass it to
				var/list/obj/item/organ/external/possible_points = list()
				if(parent)
					possible_points += parent
				if(children)
					possible_points += children
				if(length(forbidden_limbs))
					possible_points -= forbidden_limbs
				if(length(possible_points))
					//And pass the pain around
					var/obj/item/organ/external/target = pick(possible_points)
					target.take_damage(brute, burn, sharp, edge, used_weapon, forbidden_limbs + src)

	// sync the organ's damage with its wounds
	src.update_damages()
	if(isnull(owner)) // The damage that we passed on tore off a limb that we're attached to.
		return TRUE
	owner.updatehealth()

	var/result = update_icon()
	return result

/obj/item/organ/external/proc/heal_damage(brute, burn, internal = 0, robo_repair = 0)
	if(status & ORGAN_ROBOT && !robo_repair)
		return

	//Heal damage on the individual wounds
	for(var/datum/wound/W in wounds)
		if(brute == 0 && burn == 0)
			break

		// heal brute damage
		if(W.damage_type == CUT || W.damage_type == BRUISE)
			brute = W.heal_damage(brute)
		else if(W.damage_type == BURN)
			burn = W.heal_damage(burn)

	if(internal)
		status &= ~ORGAN_BROKEN
		perma_injury = 0

	//Sync the organ's damage with its wounds
	src.update_damages()
	owner.updatehealth()

	var/result = update_icon()
	return result

/*
This function completely restores a damaged organ to perfect condition.
*/
/obj/item/organ/external/proc/rejuvenate()
	damage_state = "00"
	if(status & 128)	//Robotic organs stay robotic.  Fix because right click rejuvenate makes IPC's organs organic.
		status = 128
	else
		status = 0
	perma_injury = 0
	brute_dam = 0
	burn_dam = 0

	// handle internal organs
	for(var/obj/item/organ/internal/current_organ in internal_organs)
		current_organ.rejuvenate()

	// remove embedded objects and drop them on the floor
	for(var/obj/implanted_object in implants)
		if(!istype(implanted_object, /obj/item/implant))	// We don't want to remove REAL implants. Just shrapnel etc.
			implanted_object.forceMove(owner.loc)
			implants -= implanted_object
			owner.unpin(implanted_object)

	owner.updatehealth()


/obj/item/organ/external/proc/createwound(type = CUT, damage)
	if(damage == 0)
		return

	//moved this before the open_wound check so that having many small wounds for example doesn't somehow protect you from taking internal damage

	//Possibly trigger an internal wound, too.
	var/local_damage = brute_dam + burn_dam + damage
	if(damage > 15 && type != BURN && local_damage > 30 && prob(damage) && !(status & ORGAN_ROBOT))
		var/datum/wound/internal_bleeding/I = new (15)
		wounds += I
		owner.custom_pain("You feel something rip in your [display_name]!", 1)

		// first check whether we can widen an existing wound
	if(length(wounds) > 0 && prob(max(50 + (number_wounds - 1) * 10, 90)))
		if((type == CUT || type == BRUISE) && damage >= 5)
			//we need to make sure that the wound we are going to worsen is compatible with the type of damage...
			var/list/compatible_wounds = list()
			for(var/datum/wound/W in wounds)
				if(W.can_worsen(type, damage))
					compatible_wounds += W

			if(length(compatible_wounds))
				var/datum/wound/W = pick(compatible_wounds)
				W.open_wound(damage)
				if(prob(25))
					//maybe have a separate message for BRUISE type damage?
					owner.visible_message(
						SPAN_WARNING("The wound on [owner.name]'s [display_name] widens with a nasty ripping voice."),
						SPAN_WARNING("The wound on your [display_name] widens with a nasty ripping voice."),
						"You hear a nasty ripping noise, as if flesh is being torn apart."
					)
				return

	//Creating wound
	var/wound_type = get_wound_type(type, damage)
	if(wound_type)
		var/datum/wound/W = new wound_type(damage)

		//Check whether we can add the wound to an existing wound
		for(var/datum/wound/other in wounds)
			if(other.can_merge(W))
				other.merge_wound(W)
				W = null // to signify that the wound was added
				break
		if(W)
			wounds += W

/obj/item/organ/external/proc/get_wound_type(type = CUT, damage)
	//if you look a the names in the wound's stages list for each wound type you will see the logic behind these values
	switch(type)
		if(CUT)
			if(damage <= 5)
				return /datum/wound/cut/small
			if(damage <= 15)
				return /datum/wound/cut/deep
			if(damage <= 25)
				return /datum/wound/cut/flesh
			if(damage <= 50)
				return /datum/wound/cut/gaping
			if(damage <= 60)
				return /datum/wound/cut/gaping_big
			return /datum/wound/cut/massive
		if(BRUISE)
			return /datum/wound/bruise
		if(BURN)
			if(damage <= 5)
				return /datum/wound/burn/moderate
			if(damage <= 15)
				return /datum/wound/burn/large
			if(damage <= 30)
				return /datum/wound/burn/severe
			if(damage <= 40)
				return /datum/wound/burn/deep
			return /datum/wound/burn/carbonised

/****************************************************
			   PROCESSING & UPDATING
****************************************************/

//Determines if we even need to process this organ.

/obj/item/organ/external/proc/need_process()
	if(status && status != ORGAN_ROBOT) // If it's robotic, that's fine it will have a status.
		return TRUE
	if(brute_dam || burn_dam)
		return TRUE
	if(last_dam != brute_dam + burn_dam) // Process when we are fully healed up.
		last_dam = brute_dam + burn_dam
		return TRUE
	else
		last_dam = brute_dam + burn_dam
	if(germ_level)
		return TRUE
	return FALSE

// This is called by handle_organs() while we're on somebody, or by the object process while we're not.
/obj/item/organ/external/process()
	if(isnull(owner))
		return process_loose()

	// Process wounds, doing healing etc. Only do this every few ticks to save processing power
	if(owner.life_tick % wound_update_accuracy == 0)
		update_wounds()

	//Chem traces slowly vanish
	if(owner.life_tick % 10 == 0)
		for(var/chemID in trace_chemicals)
			trace_chemicals[chemID] = trace_chemicals[chemID] - 1
			if(trace_chemicals[chemID] <= 0)
				trace_chemicals.Remove(chemID)

	//Dismemberment
	if(status & ORGAN_DESTROYED)
		if(!destspawn && CONFIG_GET(/decl/configuration_entry/limbs_can_break))
			droplimb()
		return
	if(parent)
		if(parent.status & ORGAN_DESTROYED)
			status |= ORGAN_DESTROYED
			owner.update_body(1)
			return

	//Bone fracurtes
	if(CONFIG_GET(/decl/configuration_entry/bones_can_break) && brute_dam > min_broken_damage * (CONFIG_GET(/decl/configuration_entry/organ_health_multiplier) / 100) && !(status & ORGAN_ROBOT))
		src.fracture()
	if(!(status & ORGAN_BROKEN))
		perma_injury = 0

	//Infections
	update_germs()
	return

//Updating germ levels. Handles organ germ levels and necrosis.
/*
The INFECTION_LEVEL values defined in setup.dm control the time it takes to reach the different
infection levels. Since infection growth is exponential, you can adjust the time it takes to get
from one germ_level to another using the rough formula:
desired_germ_level = initial_germ_level*e^(desired_time_in_seconds/1000)
So if I wanted it to take an average of 15 minutes to get from level one (100) to level two
I would set INFECTION_LEVEL_TWO to 100*e^(15*60/1000) = 245. Note that this is the average time,
the actual time is dependent on RNG.
INFECTION_LEVEL_ONE		below this germ level nothing happens, and the infection doesn't grow
INFECTION_LEVEL_TWO		above this germ level the infection will start to spread to internal and adjacent organs
INFECTION_LEVEL_THREE	above this germ level the player will take additional toxin damage per second, and will die in minutes without
						antitox. also, above this germ level you will need to overdose on spaceacillin to reduce the germ_level.
Note that amputating the affected organ does in fact remove the infection from the
player's body, though, antitox and spaceacillin are easy enough to get I doubt it will ever be needed.
*/
/obj/item/organ/external/proc/update_germs()
	if(status & (ORGAN_ROBOT|ORGAN_DESTROYED)) //Robotic limbs shouldn't be infected, nor should nonexistant limbs.
		germ_level = 0
		return

	if(owner.bodytemperature >= 170)	//cryo stops germs from moving and doing their bad stuffs
		//Syncing germ levels with external wounds
		for(var/datum/wound/W in wounds)
						//Open wounds can become infected
			if(owner.germ_level > W.germ_level && W.infection_check())
				W.germ_level++

			//Infected wounds raise the organ's germ level
			W.germ_level = max(W.germ_level, germ_level)	//Wounds get all the germs
			if(W.germ_level > germ_level)	//Badly infected wounds raise internal germ levels
				germ_level++

		var/antibiotics = owner.reagents.get_reagent_amount(/datum/reagent/spaceacillin)
		if(germ_level > 0 && antibiotics > 5)
			if(prob(4 * antibiotics)) germ_level--	//the higher the germ level the more antibiotics you'll need.

		if(germ_level >= INFECTION_LEVEL_ONE)
			//having an infection raises your body temperature
			var/fever_temperature = (owner.species.heat_level_1 - owner.species.body_temperature - 1)* min(germ_level / INFECTION_LEVEL_THREE, 1) + owner.species.body_temperature
			if(owner.bodytemperature < fever_temperature)
				//to_world("fever: [owner.bodytemperature] < [fever_temperature], raising temperature.")
				owner.bodytemperature++

			if(prob(round(germ_level / 10)))
				germ_level++
				if(prob(5))	//adjust this to tweak how fast people take toxin damage from infections
					owner.adjustToxLoss(1)

		if(germ_level >= INFECTION_LEVEL_TWO)
			//spread the infection
			for(var/obj/item/organ/internal/I in internal_organs)
				if(I.germ_level < germ_level)
					I.germ_level++

			if(children)	//To child organs
				for(var/obj/item/organ/external/child in children)
					if(child.germ_level < germ_level && !(child.status & ORGAN_ROBOT))
						if(child.germ_level < INFECTION_LEVEL_ONE * 2 || prob(30))
							child.germ_level++

			if(parent)
				if(parent.germ_level < germ_level && !(parent.status & ORGAN_ROBOT))
					if(parent.germ_level < INFECTION_LEVEL_ONE * 2 || prob(30))
						parent.germ_level++

		if(germ_level >= INFECTION_LEVEL_THREE && antibiotics < 30)	//overdosing is necessary to stop severe infections
			if(!(status & ORGAN_DEAD))
				status |= ORGAN_DEAD
				to_chat(owner, SPAN_NOTICE("You can't feel your [display_name] anymore..."))
			germ_level++
			owner.adjustToxLoss(1)

//Updating wounds. Handles wound natural I had some free spachealing, internal bleedings and infections
/obj/item/organ/external/proc/update_wounds()
	if((status & ORGAN_ROBOT)) //Robotic limbs don't heal or get worse.
		return

	for(var/datum/wound/W in wounds)
		// wounds can disappear after 10 minutes at the earliest
		if(W.damage <= 0 && W.created + 10 * 10 * 60 <= world.time)
			wounds -= W
			continue
			// let the GC handle the deletion of the wound

		// Internal wounds get worse over time. Low temperatures (cryo) stop them.
		if(W.internal && !W.is_treated() && owner.bodytemperature >= 170)
			var/bicardose = owner.reagents.get_reagent_amount(/datum/reagent/bicaridine)
			if(!bicardose)	//bicard stops internal wounds from growing bigger with time, and also stop bleeding
				W.open_wound(0.1 * wound_update_accuracy)
				owner.vessel.remove_reagent(/datum/reagent/blood, 0.05 * W.damage * wound_update_accuracy)
			if(bicardose >= 30)	//overdose of bicaridine begins healing IB
				W.damage = max(0, W.damage - 0.2)

			if(!owner.reagents.has_reagent(/datum/reagent/inaprovaline)) //This little copypaste will allow inaprovaline to work too, giving it a much needed buff to help medical.
				W.open_wound(0.1 * wound_update_accuracy)
				owner.vessel.remove_reagent(/datum/reagent/blood, 0.05 * W.damage * wound_update_accuracy)

			owner.vessel.remove_reagent(/datum/reagent/blood, 0.02 * W.damage * wound_update_accuracy)
			if(prob(1 * wound_update_accuracy))
				owner.custom_pain("You feel a stabbing pain in your [display_name]!", 1)

		// slow healing
		var/heal_amt = 0

		// if damage >= 50 AFTER treatment then it's probably too severe to heal within the timeframe of a round.
		if(W.is_treated() && W.wound_damage() < 50)
			heal_amt += 0.5

		//we only update wounds once in [wound_update_accuracy] ticks so have to emulate realtime
		heal_amt = heal_amt * wound_update_accuracy
		//configurable regen speed woo, no-regen hardcore or instaheal hugbox, choose your destiny
		heal_amt = heal_amt * (CONFIG_GET(/decl/configuration_entry/organ_regeneration_multiplier) / 100)
		// amount of healing is spread over all the wounds
		heal_amt = heal_amt / (length(wounds) + 1)
		// making it look prettier on scanners
		heal_amt = round(heal_amt,0.1)
		W.heal_damage(heal_amt)

		// Salving also helps against infection
		if(W.germ_level > 0 && W.salved && prob(2))
			W.germ_level = 0
			W.disinfected = 1

	// sync the organ's damage with its wounds
	src.update_damages()
	if(update_icon())
		owner.UpdateDamageIcon(1)

//Updates brute_damn and burn_damn from wound damages. Updates BLEEDING status.
/obj/item/organ/external/proc/update_damages()
	number_wounds = 0
	brute_dam = 0
	burn_dam = 0
	status &= ~ORGAN_BLEEDING
	var/clamped = 0
	for(var/datum/wound/W in wounds)
		if(W.damage_type == CUT || W.damage_type == BRUISE)
			brute_dam += W.damage
		else if(W.damage_type == BURN)
			burn_dam += W.damage

		if(!(status & ORGAN_ROBOT) && W.bleeding())
			W.bleed_timer--
			status |= ORGAN_BLEEDING

		clamped |= W.clamped

		number_wounds += W.amount

	if(open && !clamped)	//things tend to bleed if they are CUT OPEN
		status |= ORGAN_BLEEDING


// new damage icon system
// adjusted to set damage_state to brute/burn code only (without r_name0 as before)
/obj/item/organ/external/update_icon()
	var/n_is = damage_state_text()
	if(n_is != damage_state)
		damage_state = n_is
		return TRUE
	return FALSE

// new damage icon system
// returns just the brute/burn damage code
/obj/item/organ/external/proc/damage_state_text()
	if(status & ORGAN_DESTROYED)
		return "--"

	var/tburn = 0
	var/tbrute = 0

	if(burn_dam ==0)
		tburn =0
	else if(burn_dam < (max_damage * 0.25 / 2))
		tburn = 1
	else if(burn_dam < (max_damage * 0.75 / 2))
		tburn = 2
	else
		tburn = 3

	if(brute_dam == 0)
		tbrute = 0
	else if(brute_dam < (max_damage * 0.25 / 2))
		tbrute = 1
	else if(brute_dam < (max_damage * 0.75 / 2))
		tbrute = 2
	else
		tbrute = 3
	return "[tbrute][tburn]"

/****************************************************
			   DISMEMBERMENT
****************************************************/

//Recursive setting of all child organs to amputated
/obj/item/organ/external/proc/setAmputatedTree()
	for(var/obj/item/organ/external/O in children)
		O.amputated=amputated
		O.setAmputatedTree()

//Handles dismemberment
// We come off ourselves, leaving a stand-in behind to mark where we were. Robotic limbs leave a robot part and stay behind as the stand-in instead.
// Our owner's body isn't redrawn if redraw_body is FALSE, for when several limbs are coming off at once.
/obj/item/organ/external/proc/droplimb(override = 0, no_explode = 0, redraw_body = TRUE)
	if(destspawn || isnull(owner))
		return
	if(override)
		status |= ORGAN_DESTROYED
	if(!(status & ORGAN_DESTROYED) || body_part == UPPER_TORSO)
		return

	var/mob/living/carbon/human/H = owner
	status &= ~(ORGAN_BLEEDING | ORGAN_SPLINTED)

	// If any limbs are attached to this, they come off as well.
	for_no_type_check(var/obj/item/organ/external/child, children?.Copy())
		child.droplimb(1, redraw_body = FALSE)

	var/obj/item/dropped = null	//Dropped limb object
	if(body_part == LOWER_TORSO)
		status &= ~ORGAN_BROKEN
		destspawn = 1
		to_chat(H, SPAN_WARNING("You are now sterile."))
	else if((status & ORGAN_ROBOT) && body_part != HEAD)
		status &= ~ORGAN_BROKEN
		destspawn = 1
		for(var/implant in implants)
			qdel(implant)
		if(isnotnull(robot_part_type))
			dropped = new robot_part_type(H.loc)
	else
		come_off()
		dropped = src

	switch(body_part)
		if(HEAD)
			H.drop_from_inventory(H.glasses)
			H.drop_from_inventory(H.head)
			H.drop_from_inventory(H.l_ear)
			H.drop_from_inventory(H.r_ear)
			H.drop_from_inventory(H.wear_mask)
		if(HAND_RIGHT, HAND_LEFT)
			H.drop_from_inventory(H.gloves)
			H.drop_from_inventory(body_part == HAND_LEFT ? H.l_hand : H.r_hand)
		if(FOOT_RIGHT, FOOT_LEFT)
			H.drop_from_inventory(H.shoes)
	if(redraw_body)
		H.update_body(1)
	if(isnull(dropped))
		return

	//Robotic limbs explode if sabotaged.
	if(status & ORGAN_ROBOT && !no_explode && sabotaged)
		H.visible_message(SPAN_WARNING("\The [H]'s [display_name] explodes violently!"),\
		SPAN_DANGER("Your [display_name] explodes!"),\
		"You hear an explosion followed by a scream!")
		explosion(GET_TURF(H), -1, -1, 2, 3)
		make_sparks(5, FALSE, H, H)

	H.visible_message(SPAN_WARNING("[H.name]'s [display_name] flies off in an arc."),\
	"<span class='moderate'><b>Your [display_name] goes flying off!</b></span>",\
	"You hear a terrible sound of ripping tendons and flesh.")

	//Throw organs around
	step(dropped, pick(GLOBL.cardinal))

	// OK so maybe your limb just flew off, but if it was attached to a pair of cuffs then hooray! Freedom!
	release_restraints(H)

	if(dropped == src)
		on_taken_out()

/****************************************************
			   HELPERS
****************************************************/

/obj/item/organ/external/proc/release_restraints(mob/living/carbon/human/H)
	if(H.handcuffed && (body_part in list(ARM_LEFT, ARM_RIGHT, HAND_LEFT, HAND_RIGHT)))
		H.visible_message(\
			"\The [H.handcuffed.name] falls off of [H.name].",\
			"\The [H.handcuffed.name] falls off you.")

		H.drop_from_inventory(H.handcuffed)

	if(H.legcuffed && (body_part in list(FOOT_LEFT, FOOT_RIGHT, LEG_LEFT, LEG_RIGHT)))
		H.visible_message(\
			"\The [H.legcuffed.name] falls off of [H.name].",\
			"\The [H.legcuffed.name] falls off you.")

		H.drop_from_inventory(H.legcuffed)

/obj/item/organ/external/proc/bandage()
	var/rval = 0
	src.status &= ~ORGAN_BLEEDING
	for(var/datum/wound/W in wounds)
		if(W.internal)
			continue
		rval |= !W.bandaged
		W.bandaged = 1
	return rval

/obj/item/organ/external/proc/clamp_bleeding()
	var/rval = 0
	src.status &= ~ORGAN_BLEEDING
	for(var/datum/wound/W in wounds)
		if(W.internal)
			continue
		rval |= !W.clamped
		W.clamped = 1
	return rval

/obj/item/organ/external/proc/salve()
	var/rval = 0
	for(var/datum/wound/W in wounds)
		rval |= !W.salved
		W.salved = 1
	return rval

/obj/item/organ/external/proc/fracture()
	if(status & ORGAN_BROKEN)
		return
	if(isnotnull(owner.species) && !owner.species.has_bones)
		return
	owner.visible_message(\
		SPAN_WARNING("You hear a loud cracking sound coming from \the [owner]."),\
		SPAN_DANGER("Something feels like it shattered in your [display_name]!"),\
		"You hear a sickening crack.")

	if(isnotnull(owner.species) && !HAS_SPECIES_FLAGS(owner.species, SPECIES_FLAG_NO_PAIN))
		owner.emote("scream")

	status |= ORGAN_BROKEN
	broken_description = pick("broken", "fracture", "hairline fracture")
	perma_injury = brute_dam

	// Fractures have a chance of getting you out of restraints
	if(prob(25))
		release_restraints(owner)

/obj/item/organ/external/proc/robotize()
	src.status &= ~ORGAN_BROKEN
	src.status &= ~ORGAN_BLEEDING
	src.status &= ~ORGAN_SPLINTED
	src.status &= ~ORGAN_CUT_AWAY
	src.status &= ~ORGAN_ATTACHABLE
	src.status &= ~ORGAN_DESTROYED
	src.status |= ORGAN_ROBOT
	src.destspawn = 0
	for(var/obj/item/organ/external/T in children)
		if(T)
			T.robotize()

/obj/item/organ/external/proc/mutate()
	src.status |= ORGAN_MUTATED
	owner.update_body()

/obj/item/organ/external/proc/unmutate()
	src.status &= ~ORGAN_MUTATED
	owner.update_body()

/obj/item/organ/external/proc/get_damage()	//returns total damage
	return max(brute_dam + burn_dam - perma_injury, perma_injury)	//could use health?

/obj/item/organ/external/proc/has_infected_wound()
	for(var/datum/wound/W in wounds)
		if(W.germ_level > 150)
			return TRUE
	return FALSE

/obj/item/organ/external/proc/get_icon(gender = "")
	if(status & ORGAN_ROBOT && !(owner.species && HAS_SPECIES_FLAGS(owner.species, SPECIES_FLAG_IS_SYNTHETIC)))
		var/has_robotic_icon = isnotnull(owner.species.robotic_icon)
		var/icon/robotic = new /icon(has_robotic_icon ? owner.species.robotic_icon : owner.race_icon, "[icon_name][gender ? "_[gender]" : ""]")
		if(!has_robotic_icon)
			robotic.MapColors(rgb(77, 77, 77), rgb(150, 150, 150), rgb(28, 28, 28), rgb(0, 0, 0))
		return robotic

	if(status & ORGAN_MUTATED)
		return new /icon(owner.deform_icon, "[icon_name][gender ? "_[gender]" : ""]")

	return new /icon(owner.race_icon, "[icon_name][gender ? "_[gender]" : ""]")


/obj/item/organ/external/proc/is_usable()
	return !(status & (ORGAN_DESTROYED|ORGAN_MUTATED|ORGAN_DEAD))

/obj/item/organ/external/proc/is_broken()
	return ((status & ORGAN_BROKEN) && !(status & ORGAN_SPLINTED))

/obj/item/organ/external/proc/is_malfunctioning()
	return ((status & ORGAN_ROBOT) && prob(brute_dam + burn_dam))

//for arms and hands
/obj/item/organ/external/proc/process_grasp(obj/item/c_hand, hand_name)
	if(!c_hand)
		return

	if(is_broken())
		owner.drop_from_inventory(c_hand)
		var/emote_scream = pick("screams in pain and", "lets out a sharp cry and", "cries out and")
		owner.emote("me", 1, "[(isnotnull(owner.species) && HAS_SPECIES_FLAGS(owner.species, SPECIES_FLAG_NO_PAIN)) ? "" : emote_scream ] drops what they were holding in their [hand_name]!")
	else if(is_malfunctioning())
		owner.drop_from_inventory(c_hand)
		owner.emote("me", 1, "drops what they were holding, their [hand_name] malfunctioning!")
		make_sparks(5, FALSE, src, src)

/****************************************************
			   ORGAN DEFINES
****************************************************/

/obj/item/organ/external/chest
	name = "chest"
	icon_state = "torso_m"
	organ_tag = "chest"
	icon_name = "torso"
	display_name = "chest"
	max_damage = 75
	min_broken_damage = 40
	body_part = UPPER_TORSO


/obj/item/organ/external/groin
	name = "groin"
	icon_state = "groin_m"
	organ_tag = "groin"
	parent_organ = "chest"
	icon_name = "groin"
	display_name = "groin"
	max_damage = 50
	min_broken_damage = 30
	body_part = LOWER_TORSO


/obj/item/organ/external/l_arm
	name = "left arm"
	icon_state = "l_arm"
	organ_tag = "l_arm"
	robot_part_type = /obj/item/robot_part/l_arm
	parent_organ = "chest"
	display_name = "left arm"
	icon_name = "l_arm"
	max_damage = 50
	min_broken_damage = 20
	body_part = ARM_LEFT

/obj/item/organ/external/l_arm/process()
	. = ..()
	process_grasp(owner?.l_hand, "left hand")


/obj/item/organ/external/l_leg
	name = "left leg"
	icon_state = "l_leg"
	organ_tag = "l_leg"
	robot_part_type = /obj/item/robot_part/l_leg
	parent_organ = "groin"
	display_name = "left leg"
	icon_name = "l_leg"
	max_damage = 50
	min_broken_damage = 20
	body_part = LEG_LEFT
	icon_position = LEFT


/obj/item/organ/external/r_arm
	name = "right arm"
	icon_state = "r_arm"
	organ_tag = "r_arm"
	robot_part_type = /obj/item/robot_part/r_arm
	parent_organ = "chest"
	display_name = "right arm"
	icon_name = "r_arm"
	max_damage = 50
	min_broken_damage = 20
	body_part = ARM_RIGHT

/obj/item/organ/external/r_arm/process()
	. = ..()
	process_grasp(owner?.r_hand, "right hand")


/obj/item/organ/external/r_leg
	name = "right leg"
	icon_state = "r_leg"
	organ_tag = "r_leg"
	robot_part_type = /obj/item/robot_part/r_leg
	parent_organ = "groin"
	display_name = "right leg"
	icon_name = "r_leg"
	max_damage = 50
	min_broken_damage = 20
	body_part = LEG_RIGHT
	icon_position = RIGHT


/obj/item/organ/external/l_foot
	name = "left foot"
	icon_state = "l_foot"
	organ_tag = "l_foot"
	parent_organ = "l_leg"
	display_name = "left foot"
	icon_name = "l_foot"
	max_damage = 30
	min_broken_damage = 15
	body_part = FOOT_LEFT
	icon_position = LEFT


/obj/item/organ/external/r_foot
	name = "right foot"
	icon_state = "r_foot"
	organ_tag = "r_foot"
	parent_organ = "r_leg"
	display_name = "right foot"
	icon_name = "r_foot"
	max_damage = 30
	min_broken_damage = 15
	body_part = FOOT_RIGHT
	icon_position = RIGHT


/obj/item/organ/external/r_hand
	name = "right hand"
	icon_state = "r_hand"
	organ_tag = "r_hand"
	parent_organ = "r_arm"
	display_name = "right hand"
	icon_name = "r_hand"
	max_damage = 30
	min_broken_damage = 15
	body_part = HAND_RIGHT

/obj/item/organ/external/r_hand/process()
	. = ..()
	process_grasp(owner?.r_hand, "right hand")


/obj/item/organ/external/l_hand
	name = "left hand"
	icon_state = "l_hand"
	organ_tag = "l_hand"
	parent_organ = "l_arm"
	display_name = "left hand"
	icon_name = "l_hand"
	max_damage = 30
	min_broken_damage = 15
	body_part = HAND_LEFT

/obj/item/organ/external/l_hand/process()
	. = ..()
	process_grasp(owner?.l_hand, "left hand")


/obj/item/organ/external/head
	name = "head"
	icon_state = "head_m"
	organ_tag = "head"
	parent_organ = "chest"
	icon_name = "head"
	display_name = "head"
	max_damage = 75
	min_broken_damage = 40
	body_part = HEAD
	var/disfigured = FALSE // Makes everybody see our owner as unknown, until their face is fixed.

	// These are only used after we've come off.
	var/mob/living/brain/brainmob
	var/obj/item/organ/internal/brain/brain = null // The brain that's inside of us, or null if it's been taken out.
	var/brain_op_stage = 0

/obj/item/organ/external/head/get_icon()
	if(!owner)
	 return ..()
	var/g = "m"
	if(owner.gender == FEMALE)
		g = "f"
	if(status & ORGAN_MUTATED)
		. = new /icon(owner.deform_icon, "[icon_name]_[g]")
	else
		. = new /icon(owner.race_icon, "[icon_name]_[g]")

/obj/item/organ/external/head/take_damage(brute, burn, sharp, edge, used_weapon = null, list/forbidden_limbs = list())
	. = ..(brute, burn, sharp, edge, used_weapon, forbidden_limbs)
	if(!disfigured && isnotnull(owner))
		if(brute_dam > 40)
			if(prob(50))
				disfigure("brute")
		if(burn_dam > 40)
			disfigure("burn")

/obj/item/organ/external/head/copy_injuries_to(obj/item/organ/external/new_limb)
	..()
	var/obj/item/organ/external/head/new_head = new_limb
	new_head.disfigured = disfigured

/obj/item/organ/external/head/proc/disfigure(type = "brute")
	if(disfigured || isnull(owner))
		return
	if(type == "brute")
		owner.visible_message(SPAN_WARNING("You hear a sickening cracking sound coming from \the [owner]'s face."),	\
		SPAN_DANGER("Your face becomes unrecognizible mangled mess!"),	\
		SPAN_WARNING("You hear a sickening crack."))
	else
		owner.visible_message(SPAN_WARNING("[owner]'s face melts away, turning into mangled mess!"),	\
		SPAN_DANGER("Your face melts off!"),	\
		SPAN_WARNING("You hear a sickening sizzle."))
	disfigured = TRUE

/****************************************************
			   SEVERED LIMBS
****************************************************/

// Takes us off of our owner along with everything that's inside of us, and leaves a stand-in for the missing limb behind.
/obj/item/organ/external/proc/come_off()
	var/mob/living/carbon/human/H = owner
	for(var/mob/living/simple/borer/worm in implants?.Copy()) // These would rather stay with the rest of the body.
		if(worm.controlling)
			H.release_control()
		worm.detatch()

	var/obj/item/organ/external/stand_in = create_stand_in()
	on_severed(H)

	var/list/obj/item/organ/internal/loose_organs = internal_organs?.Copy()
	for_no_type_check(var/obj/item/organ/internal/organ, loose_organs)
		organ.remove()
		organ.forceMove(src)
	internal_organs = loose_organs

	for(var/obj/item/item in implants)
		H.unpin(item)
		item.forceMove(src)
		if(istype(item, /obj/item/implant))
			var/obj/item/implant/implant = item
			implant.imp_in = null
			implant.implanted = FALSE
	hidden?.forceMove(src)
	BITSET(H.hud_updateflag, IMPSHIELD_HUD)
	BITSET(H.hud_updateflag, IMPLOYAL_HUD)

	if(H.stat != DEAD) // They could have been dead for a while before being revived.
		rot_ticks = 0
	replace_with(stand_in)
	status &= ~ORGAN_DESTROYED
	forceMove(H.loc)
	if(can_decay())
		START_PROCESSING(PCobj, src)

/obj/item/organ/external/on_taken_out()
	for_no_type_check(var/obj/item/organ/internal/organ, internal_organs?.Copy())
		organ.on_taken_out()
		if(GC_DESTROYED(organ))
			LAZYREMOVE(internal_organs, organ)
	if(!(status & ORGAN_ROBOT))
		..()

// Whatever's inside of us is left behind.
/obj/item/organ/external/turn_into_nymph()
	while(isnotnull(take_out_next_item()))
		continue
	..()

// Returns a new limb that's marked as destroyed, for keeping track of where we used to be.
// It has the same injuries as us, as whoever we've come off of is still hurt by them.
/obj/item/organ/external/proc/create_stand_in()
	RETURN_TYPE(/obj/item/organ/external)

	var/obj/item/organ/external/stand_in = new type(null)
	copy_injuries_to(stand_in)
	stand_in.status = (status | ORGAN_DESTROYED) & ~ORGAN_BROKEN
	stand_in.destspawn = 1
	return stand_in

/obj/item/organ/external/proc/copy_injuries_to(obj/item/organ/external/new_limb)
	new_limb.status = status
	new_limb.destspawn = destspawn
	new_limb.amputated = amputated
	new_limb.open = open
	new_limb.stage = stage
	new_limb.cavity = cavity
	new_limb.damage_state = damage_state
	new_limb.brute_dam = brute_dam
	new_limb.burn_dam = burn_dam
	new_limb.last_dam = last_dam
	new_limb.perma_injury = perma_injury
	new_limb.number_wounds = number_wounds
	new_limb.germ_level = germ_level
	new_limb.autopsy_data = autopsy_data.Copy()
	new_limb.trace_chemicals = trace_chemicals.Copy()
	for_no_type_check(var/datum/wound/wound, wounds)
		new_limb.wounds += wound.get_copy()

// Puts us back on to somebody in place of the limb that they're missing, along with everything that's inside of us.
/obj/item/organ/external/proc/insert_into(mob/living/carbon/human/H)
	name = initial(name)
	icon = initial(icon)
	icon_state = initial(icon_state)
	transform = null
	cut_overlays()

	STOP_PROCESSING(PCobj, src)
	if(can_decay())
		germ_level = get_rot_germs()
	rot_ticks = 0

	var/obj/item/organ/external/old_limb = H.organs_by_name[organ_tag]
	old_limb.replace_with(src)
	qdel(old_limb)

	var/list/obj/item/organ/internal/loose_organs = internal_organs
	internal_organs = null
	for_no_type_check(var/obj/item/organ/internal/organ, loose_organs)
		organ.insert_into(H)
	for(var/obj/item/item in implants)
		if(istype(item, /obj/item/implant))
			var/obj/item/implant/implant = item
			implant.imp_in = H
			implant.implanted = TRUE
		else
			H.embedded_flag = 1
			H.verbs |= /mob/living/proc/yank_out_object
		item.forceMove(H)
	hidden?.forceMove(H)
	BITSET(H.hud_updateflag, IMPSHIELD_HUD)
	BITSET(H.hud_updateflag, IMPLOYAL_HUD)

	H.update_body()
	H.updatehealth()
	H.UpdateDamageIcon()

// Returns TRUE if there's an incision which lets somebody reach inside of us.
/obj/item/organ/external/proc/is_cut_open()
	return open > 0

/obj/item/organ/external/head/is_cut_open()
	return ..() || brain_op_stage > 0

// This uses the same tools as cutting somebody open and searching inside of them does.
/obj/item/organ/external/attack_by(obj/item/I, mob/user)
	var/decl/surgery_step/cutting = GET_DECL_INSTANCE(/decl/surgery_step/generic/cut_open)
	var/decl/surgery_step/searching = GET_DECL_INSTANCE(/decl/surgery_step/cavity/implant_removal)
	if(searching.tool_quality(I))
		if(is_cut_open())
			search_inside(user, I, searching.tool_quality(I))
		else
			to_chat(user, SPAN_WARNING("You'd need to cut \the [src] open first."))
		return TRUE
	if(cutting.tool_quality(I) && !is_cut_open())
		cut_open(user, I, cutting.tool_quality(I))
		return TRUE
	return ..()

/obj/item/organ/external/proc/cut_open(mob/user, obj/item/tool, quality)
	user.visible_message(
		SPAN_INFO("[user] starts cutting \the [src] open with \the [tool]."),
		SPAN_INFO("You start cutting \the [src] open with \the [tool].")
	)
	if(!do_after(user, 3 SECONDS, src) || is_cut_open())
		return
	if(!prob(quality))
		to_chat(user, SPAN_WARNING("Your hand slips, and \the [tool] barely scratches \the [src]!"))
		return
	user.visible_message(
		SPAN_INFO_B("[user] cuts \the [src] open with \the [tool]."),
		SPAN_INFO_B("You cut \the [src] open with \the [tool].")
	)
	open = 1

/obj/item/organ/external/proc/search_inside(mob/user, obj/item/tool, quality)
	user.visible_message(
		SPAN_INFO("[user] starts poking around inside of \the [src] with \the [tool]."),
		SPAN_INFO("You start poking around inside of \the [src] with \the [tool].")
	)
	if(!do_after(user, 4 SECONDS, src))
		return
	if(!prob(quality))
		to_chat(user, SPAN_WARNING("Your hand slips, and you lose your grip on whatever's inside of \the [src]!"))
		return
	var/obj/item/found = take_out_next_item()
	if(isnull(found))
		to_chat(user, SPAN_INFO_B("There's nothing inside of \the [src]."))
		return
	user.visible_message(
		SPAN_INFO_B("[user] takes something out of \the [src] with \the [tool]."),
		SPAN_INFO_B("You take \the [found] out of \the [src] with \the [tool].")
	)

// Moves something that's inside of us out on to the floor and returns it, or returns null if we're empty.
// This leaves any organs until last, and brains have to be cut out by themselves.
/obj/item/organ/external/proc/take_out_next_item()
	RETURN_TYPE(/obj/item)

	var/obj/item/found = null
	if(length(implants))
		found = implants[1]
		implants -= found
		if(istype(found, /obj/item/implant))
			var/obj/item/implant/implant = found
			implant.part = null
	else if(isnotnull(hidden))
		found = hidden
		hidden = null
	else if(length(internal_organs))
		found = internal_organs[1]
		LAZYREMOVE(internal_organs, found)
	found?.forceMove(GET_TURF(src))
	return found

// Called when we've just come off of somebody, to make us look like we belong to them.
/obj/item/organ/external/proc/on_severed(mob/living/carbon/human/H)
	if(H.dna)
		if(!blood_DNA)
			blood_DNA = list()
		blood_DNA[H.dna.unique_enzymes] = H.dna.b_type

	//Forming icon for the limb

	//Setting base icon for this mob's race
	var/icon/base
	if(H.species && H.species.icobase)
		base = icon(H.species.icobase)
	else
		base = icon('icons/mob/human_races/r_human.dmi')

	if(base)
		//Changing limb's skin tone to match owner
		if(isnull(H.species) || HAS_SPECIES_FLAGS(H.species, SPECIES_FLAG_HAS_SKIN_TONE))
			if(H.s_tone >= 0)
				base.Blend(rgb(H.s_tone, H.s_tone, H.s_tone), ICON_ADD)
			else
				base.Blend(rgb(-H.s_tone,  -H.s_tone,  -H.s_tone), ICON_SUBTRACT)

	if(base)
		//Changing limb's skin color to match owner
		if(isnull(H.species) || HAS_SPECIES_FLAGS(H.species, SPECIES_FLAG_HAS_SKIN_COLOUR))
			base.Blend(rgb(H.r_skin, H.g_skin, H.b_skin), ICON_ADD)

	icon = base
	dir = SOUTH
	src.transform = turn(src.transform, rand(70,130))

/obj/item/organ/external/head/on_severed(mob/living/carbon/human/H)
	icon_state = H.gender == MALE ? "head_m" : "head_f"
	. = ..()
	//Add (facial) hair.
	if(H.f_style)
		var/datum/sprite_accessory/facial_hair_style = GLOBL.facial_hair_styles_list[H.f_style]
		if(facial_hair_style && (H.species.type in facial_hair_style.species_allowed))
			var/icon/facial = new/icon("icon" = facial_hair_style.icon, "icon_state" = "[facial_hair_style.icon_state]_s")
			if(facial_hair_style.do_colouration)
				facial.Blend(rgb(H.r_facial, H.g_facial, H.b_facial), ICON_ADD)

			add_overlay(facial) // icon.Blend(facial, ICON_OVERLAY)

	if(H.h_style && !(H.head && HAS_INV_FLAGS(H.head, INV_FLAG_BLOCK_HEAD_HAIR)))
		var/datum/sprite_accessory/hair_style = GLOBL.hair_styles_list[H.h_style]
		if(hair_style && (H.species.type in hair_style.species_allowed))
			var/icon/hair = new/icon("icon" = hair_style.icon, "icon_state" = "[hair_style.icon_state]_s")
			if(hair_style.do_colouration)
				hair.Blend(rgb(H.r_hair, H.g_hair, H.b_hair), ICON_ADD)

			add_overlay(hair) //icon.Blend(hair, ICON_OVERLAY)
	spawn(5)
	if(brainmob && brainmob.client)
		brainmob.client.screen.len = null //clear the hud

	//if(ishuman(H))
	//	if(H.gender == FEMALE)
	//		H.icon_state = "head_f"
	//	H.add_overlay(H.generate_head_icon())
	transfer_identity(H)

	name = "[H.real_name]'s head"

	H.regenerate_icons()

	brainmob?.death()

/obj/item/organ/external/head/proc/transfer_identity(mob/living/carbon/human/H)//Same deal as the regular brain proc. Used for human-->head
	// Without a brain, their mind isn't in their head, so it stays with the rest of them.
	if(!H.species.needs_organ_function(/decl/organ_function/thought) && !H.has_brain())
		return

	brainmob = new(src)
	brainmob.name = H.real_name
	brainmob.real_name = H.real_name
	brainmob.dna = H.dna.Clone()
	brainmob.timeofhostdeath = H.timeofdeath
	if(H.mind)
		H.mind.transfer_to(brainmob)
	brainmob.container = src

	brain_op_stage = H.brain_op_stage // Any surgery carries on from where it was left.
	brain = H.take_brain(src)

/obj/item/organ/external/head/insert_into(mob/living/carbon/human/H)
	. = ..()
	brainmob?.mind?.transfer_to(H)
	QDEL_NULL(brainmob)
	H.brain_op_stage = brain_op_stage
	brain?.insert_into(H)
	brain = null

/obj/item/organ/external/head/attack_by(obj/item/I, mob/user)
	if(isnull(brainmob)) // Whoever we came from doesn't have a brain to cut out.
		return ..()

	if(istype(I, /obj/item/scalpel))
		switch(brain_op_stage)
			if(0)
				for(var/mob/O in (oviewers(brainmob) - user))
					O.show_message(SPAN_WARNING("[brainmob] is beginning to have \his head cut open with [I] by [user]."), 1)
				to_chat(brainmob, SPAN_WARNING("[user] begins to cut open your head with [I]!"))
				to_chat(user, SPAN_WARNING("You cut [brainmob]'s head open with [I]!"))
				brain_op_stage = 1
				return TRUE

			if(2)
				for(var/mob/O in (oviewers(brainmob) - user))
					O.show_message(SPAN_WARNING("[brainmob] is having \his connections to the brain delicately severed with [I] by [user]."), 1)
				to_chat(brainmob, SPAN_WARNING("[user] begins to cut open your head with [I]!"))
				to_chat(user, SPAN_WARNING("You cut [brainmob]'s head open with [I]!"))
				brain_op_stage = 3.0
				return TRUE

	else if(istype(I, /obj/item/circular_saw))
		switch(brain_op_stage)
			if(1)
				for(var/mob/O in (oviewers(brainmob) - user))
					O.show_message(SPAN_WARNING("[brainmob] has \his head sawed open with [I] by [user]."), 1)
				to_chat(brainmob, SPAN_WARNING("[user] begins to saw open your head with [I]!"))
				to_chat(user, SPAN_WARNING("You saw [brainmob]'s head open with [I]!"))
				brain_op_stage = 2
				return TRUE

			if(3)
				for(var/mob/O in (oviewers(brainmob) - user))
					O.show_message(SPAN_WARNING("[brainmob] has \his spine's connection to the brain severed with [I] by [user]."), 1)
				to_chat(brainmob, SPAN_WARNING("[user] severs your brain's connection to the spine with [I]!"))
				to_chat(user, SPAN_WARNING("You sever [brainmob]'s brain's connection to the spine with [I]!"))

				user.attack_log += "\[[time_stamp()]\]<font color='red'> Debrained [brainmob.name] ([brainmob.ckey]) with [I.name] (INTENT: [uppertext(user.a_intent)])</font>"
				brainmob.attack_log += "\[[time_stamp()]\]<font color='orange'> Debrained by [user.name] ([user.ckey]) with [I.name] (INTENT: [uppertext(user.a_intent)])</font>"
				msg_admin_attack("[user] ([user.ckey]) debrained [brainmob] ([brainmob.ckey]) (INTENT: [uppertext(user.a_intent)]) (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[user.x];Y=[user.y];Z=[user.z]'>JMP</a>)")

				if(isnotnull(brain))
					brain.forceMove(loc)
					user.put_in_hands(brain.finish_removal(brainmob))
					brain = null

				brain_op_stage = 4.0
				return TRUE

	return ..()
