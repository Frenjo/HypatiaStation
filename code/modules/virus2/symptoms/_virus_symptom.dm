/*
 * Virus Symptoms
 *
 * Each subtype is something that a virus can do to whoever has it.
 * These are shared between every virus, so anything specific to one virus is kept in its /datum/disease2/effectholder instead.
 */
/decl/virus_symptom
	var/name = "Blanking effect"
	// The stage that a virus has to reach before this can happen.
	var/stage = 4
	// How harmful this is. Anything above 1 only appears in greater viruses, or from major mutations.
	var/badness = 1

	// The highest percentage chance that this can have of happening each tick.
	var/max_chance = 50
	// The highest multiplier that this can have.
	var/max_multiplier = 1

// Called whenever this symptom happens to somebody.
/decl/virus_symptom/proc/activate(mob/living/carbon/mob, multiplier)
	return

// Called when somebody is cured of a virus with this symptom.
/decl/virus_symptom/proc/deactivate(mob/living/carbon/mob, multiplier)
	return