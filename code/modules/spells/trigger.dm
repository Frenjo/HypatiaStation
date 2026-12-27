/datum/action/spell/targeted/trigger
	name = "Trigger"
	desc = "This spell triggers another spell or a few."

	var/list/starting_spells = list() // The typepaths of the spells which this casts.
	var/list/datum/action/spell/linked_spells = list()

/datum/action/spell/targeted/trigger/New()
	. = ..()
	for(var/spell_type in starting_spells)
		linked_spells.Add(new spell_type())

/datum/action/spell/targeted/trigger/Destroy()
	QDEL_LIST(linked_spells)
	return ..()

/datum/action/spell/targeted/trigger/cast(list/targets, mob/living/user)
	for(var/mob/living/victim in targets)
		for_no_type_check(var/datum/action/spell/spell, linked_spells)
			spell.perform(list(victim), user, FALSE)