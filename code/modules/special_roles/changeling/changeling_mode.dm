var/list/possible_changeling_IDs = list(
	"Alpha", "Beta", "Gamma", "Delta",
	"Epsilon", "Zeta", "Eta", "Theta",
	"Iota", "Kappa", "Lambda", "Mu",
	"Nu", "Xi", "Omicron", "Pi",
	"Rho", "Sigma", "Tau", "Upsilon",
	"Phi", "Chi", "Psi", "Omega"
)

/datum/game_mode/changeling
	name = "changeling"
	config_tag = "changeling"
	antagonist_roles = list(/decl/special_role/changeling)
	required_players = 2
	required_players_secret = 10
	recommended_enemies = 4

	uplink_welcome = "Syndicate Uplink Console:"
	uplink_uses = 10

	var/const/prob_int_murder_target = 50 // intercept names the assassination target half the time
	var/const/prob_right_murder_target_l = 25 // lower bound on probability of naming right assassination target
	var/const/prob_right_murder_target_h = 50 // upper bound on probability of naimg the right assassination target

	var/const/prob_int_item = 50 // intercept names the theft target half the time
	var/const/prob_right_item_l = 25 // lower bound on probability of naming right theft target
	var/const/prob_right_item_h = 50 // upper bound on probability of naming the right theft target

	var/const/prob_int_sab_target = 50 // intercept names the sabotage target half the time
	var/const/prob_right_sab_target_l = 25 // lower bound on probability of naming right sabotage target
	var/const/prob_right_sab_target_h = 50 // upper bound on probability of naming right sabotage target

	var/const/prob_right_killer_l = 25 //lower bound on probability of naming the right operative
	var/const/prob_right_killer_h = 50 //upper bound on probability of naming the right operative
	var/const/prob_right_objective_l = 25 //lower bound on probability of determining the objective correctly
	var/const/prob_right_objective_h = 50 //upper bound on probability of determining the objective correctly

/datum/game_mode/changeling/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Changeling!</B>"
	. += "<B>There are alien changelings on the station. Do not let the changelings succeed!</B>"

/*/datum/game_mode/changeling/check_finished()
	var/changelings_alive = 0
	for_no_type_check(var/datum/mind/changeling, changelings)
		if(!iscarbon(changeling.current))
			continue
		if(changeling.current.stat==2)
			continue
		changelings_alive++

	if (changelings_alive)
		changelingdeath = 0
		return ..()
	else
		if (!changelingdeath)
			changelingdeathtime = world.time
			changelingdeath = 1
		if(world.time-changelingdeathtime > TIME_TO_GET_REVIVED)
			return 1
		else
			return ..()
	return 0*/

/datum/changeling //stores changeling powers, changeling recharge thingie, changeling absorbed DNA and changeling ID (for changeling hivemind)
	var/list/datum/dna/absorbed_dna = list()
	var/absorbedcount = 0
	var/chem_charges = 20
	var/chem_recharge_rate = 0.5
	var/chem_storage = 50
	var/sting_range = 1
	var/datum/dna/sting_dna = null // Whose DNA we're going to give to whoever we use a transformation sting on.
	var/changelingID = "Changeling"
	var/geneticdamage = 0
	var/isabsorbing = 0
	var/geneticpoints = 5
	var/list/decl/changeling_power/purchasedpowers = list()
	var/mimicing = ""
	var/in_stasis = FALSE // Whether we're regenerating, which we can't use any powers during.

/datum/changeling/New(gender = FEMALE)
	..()
	var/honorific
	if(gender == FEMALE)
		honorific = "Ms."
	else
		honorific = "Mr."
	if(length(possible_changeling_IDs))
		changelingID = pick(possible_changeling_IDs)
		possible_changeling_IDs -= changelingID
		changelingID = "[honorific] [changelingID]"
	else
		changelingID = "[honorific] [rand(1, 999)]"
	purchasedpowers.Add(GET_DECL_INSTANCE(/decl/changeling_power/lesser_form/revert)) // However we become a monkey, we can always turn back.

// Called every time that our provided body processes life.
/datum/changeling/proc/regenerate(mob/living/carbon/body)
	var/upkeep = 0
	if(mimicing)
		upkeep += 0.5
	if(body.digitalcamo)
		upkeep += 0.5
	chem_charges = clamp(chem_charges + chem_recharge_rate - upkeep, 0, chem_storage)
	geneticdamage = max(0, geneticdamage - 1)

// Lets the provided body stop playing dead.
/datum/changeling/proc/end_stasis(mob/living/body)
	in_stasis = FALSE
	body.remove_trait(/decl/trait/fake_death, /decl/changeling_power/regenerative_stasis)

// Gives us the provided power. Returns FALSE if we already have it.
/datum/changeling/proc/gain_power(decl/changeling_power/power)
	if(power in purchasedpowers)
		return FALSE
	purchasedpowers.Add(power)
	power.on_gain(src)
	return TRUE

// Adds the provided DNA to our collection. Returns FALSE if we already have it.
/datum/changeling/proc/add_dna(datum/dna/new_dna)
	if(isnull(new_dna) || has_matching_dna(absorbed_dna, new_dna))
		return FALSE
	absorbed_dna.Add(new_dna)
	return TRUE

// Returns TRUE if the provided list has the same person's DNA in it, as it's often a copy instead of the same datum.
/proc/has_matching_dna(list/datum/dna/samples, datum/dna/dna)
	for_no_type_check(var/datum/dna/sample, samples)
		if(sample.real_name == dna.real_name && sample.unique_enzymes == dna.unique_enzymes && sample.uni_identity == dna.uni_identity)
			return TRUE
	return FALSE

// Returns the provided DNA by name, with a number after any names that are used more than once.
/proc/get_named_dna(list/datum/dna/samples)
	RETURN_TYPE(/list/datum/dna)

	. = list()
	for_no_type_check(var/datum/dna/dna, samples)
		var/name = "[dna.real_name]"
		var/count = 1
		while(isnotnull(.[name]))
			count++
			name = "[dna.real_name] ([count])"
		.[name] = dna

// Asks the provided user which of our DNA to use.
/datum/changeling/proc/choose_dna(mob/user)
	RETURN_TYPE(/datum/dna)

	var/list/datum/dna/names = get_named_dna(absorbed_dna)
	var/chosen_name = input(user, "Select the target DNA: ", "Target DNA", null) as null | anything in names
	if(!chosen_name)
		return null
	return names[chosen_name]