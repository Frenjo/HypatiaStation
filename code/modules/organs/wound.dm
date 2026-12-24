
/****************************************************
					WOUNDS
****************************************************/
/datum/wound
	// number representing the current stage
	var/current_stage = 0

	// description of the wound
	var/desc = ""

	// amount of damage this wound causes
	var/damage = 0
	// ticks of bleeding left.
	var/bleed_timer = 0
	// amount of damage the current wound type requires(less means we need to apply the next healing stage)
	var/min_damage = 0

	// is the wound bandaged?
	var/tmp/bandaged = 0
	// Similar to bandaged, but works differently
	var/tmp/clamped = 0
	// is the wound salved?
	var/tmp/salved = 0
	// is the wound disinfected?
	var/disinfected = 0
	var/created = 0
	// number of wounds of this type
	var/amount = 1
	// amount of germs in the wound
	var/germ_level = 0

	/*  These are defined by the wound type and should not be changed */

	// stages such as "cut", "deep cut", etc.
	var/list/stages
	// internal wounds can only be fixed through surgery
	var/internal = 0
	// maximum stage at which bleeding should still happen, counted from the right rather than the left of the list
	// 1 means all stages except the last should bleed
	var/max_bleeding_stage = 1
	// one of CUT, BRUISE, BURN
	var/damage_type = CUT
	// whether this wound needs a bandage/salve to heal at all
	// the maximum amount of damage that this wound can have and still autoheal
	var/autoheal_cutoff = 15

	// helper lists
	var/tmp/list/desc_list = list()
	var/tmp/list/damage_list = list()

/datum/wound/New(damage)
	created = world.time

	// reading from a list("stage" = damage) is pretty difficult, so build two separate
	// lists from them instead
	for(var/V in stages)
		desc_list += V
		damage_list += stages[V]

	src.damage = damage

	max_bleeding_stage = length(desc_list) - max_bleeding_stage

	// initialize with the appropriate stage
	src.init_stage(damage)

	bleed_timer += damage

// Returns a new wound that's exactly the same as us.
/datum/wound/proc/get_copy()
	RETURN_TYPE(/datum/wound)

	var/datum/wound/copy = new type(damage)
	copy.current_stage = current_stage
	copy.desc = desc
	copy.bleed_timer = bleed_timer
	copy.min_damage = min_damage
	copy.bandaged = bandaged
	copy.clamped = clamped
	copy.salved = salved
	copy.disinfected = disinfected
	copy.created = created
	copy.amount = amount
	copy.germ_level = germ_level
	return copy

// returns TRUE if there's a next stage, FALSE otherwise
/datum/wound/proc/init_stage(initial_damage)
	current_stage = length(stages)

	while(src.current_stage > 1 && src.damage_list[current_stage-1] <= initial_damage / src.amount)
		src.current_stage--

	src.min_damage = damage_list[current_stage]
	src.desc = desc_list[current_stage]

// the amount of damage per wound
/datum/wound/proc/wound_damage()
	return src.damage / src.amount

// checks whether the wound has been appropriately treated
// always returns TRUE for wounds that are too minor to need treatment
/datum/wound/proc/is_treated()
	if(src.wound_damage() <= autoheal_cutoff)
		return TRUE

	if(damage_type == BRUISE || damage_type == CUT)
		return bandaged
	else if(damage_type == BURN)
		return salved

// Checks whether other other can be merged into src.
/datum/wound/proc/can_merge(datum/wound/other)
	if(other.type != src.type)
		return FALSE
	if(other.current_stage != src.current_stage)
		return FALSE
	if(other.damage_type != src.damage_type)
		return FALSE
	if(!(other.is_treated()) != !(src.is_treated()))
		return FALSE
	if(!(other.bandaged) != !(src.bandaged))
		return FALSE
	if(!(other.clamped) != !(src.clamped))
		return FALSE
	if(!(other.salved) != !(src.salved))
		return FALSE
	if(!(other.disinfected) != !(src.disinfected))
		return FALSE
	//if (other.germ_level != src.germ_level) return 0
	return TRUE

/datum/wound/proc/merge_wound(datum/wound/other)
	src.damage += other.damage
	src.amount += other.amount
	src.bleed_timer += other.bleed_timer
	src.germ_level = max(src.germ_level, other.germ_level)
	src.created = max(src.created, other.created)	//take the newer created time

// checks if wound is considered open for external infections
// untreated cuts (and bleeding bruises) and burns are possibly infectable, chance higher if wound is bigger
/datum/wound/proc/infection_check()
	if(is_treated() && damage < 10)
		return FALSE
	if(disinfected)
		return FALSE
	var/dam_coef = round(damage/10)
	switch (damage_type)
		if(BRUISE)
			return prob(dam_coef * 5) && bleeding() //bruises only infectable if bleeding
		if(BURN)
			return prob(dam_coef * 10)
		if(CUT)
			return prob(dam_coef * 20)

	return FALSE
	
// heal the given amount of damage, and if the given amount of damage was more
// than what needed to be healed, return how much heal was left
// set @heals_internal to also heal internal organ damage
/datum/wound/proc/heal_damage(amount, heals_internal = 0)
	if(src.internal && !heals_internal)
		// heal nothing
		return amount

	var/healed_damage = min(src.damage, amount)
	amount -= healed_damage
	src.damage -= healed_damage

	while(src.wound_damage() < damage_list[current_stage] && current_stage < length(desc_list))
		current_stage++
	desc = desc_list[current_stage]
	src.min_damage = damage_list[current_stage]

	// return amount of healing still leftover, can be used for other wounds
	return amount

// opens the wound again
/datum/wound/proc/open_wound(damage)
	src.damage += damage
	bleed_timer += damage

	while(src.current_stage > 1 && src.damage_list[current_stage-1] <= src.damage / src.amount)
		src.current_stage--

	src.desc = desc_list[current_stage]
	src.min_damage = damage_list[current_stage]

// returns whether this wound can absorb the given amount of damage.
// this will prevent large amounts of damage being trapped in less severe wound types
/datum/wound/proc/can_worsen(damage_type, damage)
	if(src.damage_type != damage_type)
		return FALSE	//incompatible damage types

	if(src.amount > 1)
		return FALSE

	//with 1.5*, a shallow cut will be able to carry at most 30 damage,
	//37.5 for a deep cut
	//52.5 for a flesh wound, etc.
	var/max_wound_damage = 1.5 * src.damage_list[1]
	if(src.damage + damage > max_wound_damage)
		return FALSE

	return TRUE

/datum/wound/proc/bleeding()
	// internal wounds don't bleed in the sense of this function
	return((damage > 30 || bleed_timer > 0) && !(bandaged||clamped) && (damage_type == BRUISE && damage >= 20 || damage_type == CUT && damage >= 5) && current_stage <= max_bleeding_stage && !src.internal)

/** CUTS **/
/datum/wound/cut/small
	// link wound descriptions to amounts of damage
	max_bleeding_stage = 2
	stages = list("ugly ripped cut" = 20, "ripped cut" = 10, "cut" = 5, "healing cut" = 2, "small scab" = 0)
	damage_type = CUT

/datum/wound/cut/deep
	max_bleeding_stage = 3
	stages = list("ugly deep ripped cut" = 25, "deep ripped cut" = 20, "deep cut" = 15, "clotted cut" = 8, "scab" = 2, "fresh skin" = 0)
	damage_type = CUT

/datum/wound/cut/flesh
	max_bleeding_stage = 3
	stages = list("ugly ripped flesh wound" = 35, "ugly flesh wound" = 30, "flesh wound" = 25, "blood soaked clot" = 15, "large scab" = 5, "fresh skin" = 0)
	damage_type = CUT

/datum/wound/cut/gaping
	max_bleeding_stage = 2
	stages = list("gaping wound" = 50, "large blood soaked clot" = 25, "large clot" = 15, "small angry scar" = 5, "small straight scar" = 0)
	damage_type = CUT

/datum/wound/cut/gaping_big
	max_bleeding_stage = 2
	stages = list("big gaping wound" = 60, "healing gaping wound" = 40, "large angry scar" = 10, "large straight scar" = 0)
	damage_type = CUT

/datum/wound/cut/massive
	max_bleeding_stage = 2
	stages = list("massive wound" = 70, "massive healing wound" = 50, "massive angry scar" = 10,  "massive jagged scar" = 0)
	damage_type = CUT

/** BRUISES **/
/datum/wound/bruise
	stages = list("monumental bruise" = 80, "huge bruise" = 50, "large bruise" = 30, "moderate bruise" = 20, "small bruise" = 10, "tiny bruise" = 5)
	max_bleeding_stage = 3
	autoheal_cutoff = 30
	damage_type = BRUISE

/*
/datum/wound/bruise/monumental

// implement sub-paths by starting at a later stage

/datum/wound/bruise/tiny
	current_stage = 5
	needs_treatment = 0

/datum/wound/bruise/small
	current_stage = 4
	needs_treatment = 0

/datum/wound/bruise/moderate
	current_stage = 3
	needs_treatment = 0

/datum/wound/bruise/large
	current_stage = 2

/datum/wound/bruise/huge
	current_stage = 1
*/

/** BURNS **/
/datum/wound/burn/moderate
	stages = list("ripped burn" = 10, "moderate burn" = 5, "moderate salved burn" = 2, "fresh skin" = 0)
	damage_type = BURN

/datum/wound/burn/large
	stages = list("ripped large burn" = 20, "large burn" = 15, "large salved burn" = 5, "fresh skin" = 0)
	damage_type = BURN

/datum/wound/burn/severe
	stages = list("ripped severe burn" = 35, "severe burn" = 30, "severe salved burn" = 10, "burn scar" = 0)
	damage_type = BURN

/datum/wound/burn/deep
	stages = list("ripped deep burn" = 45, "deep burn" = 40, "deep salved burn" = 15,  "large burn scar" = 0)
	damage_type = BURN

/datum/wound/burn/carbonised
	stages = list("carbonised area" = 50, "treated carbonised area" = 20, "massive burn scar" = 0)
	damage_type = BURN

/datum/wound/internal_bleeding
	internal = 1
	stages = list("severed vein" = 30, "cut vein" = 20, "damaged vein" = 10, "bruised vein" = 5)
	autoheal_cutoff = 5
	max_bleeding_stage = 0	//all stages bleed. It's called internal bleeding after all.