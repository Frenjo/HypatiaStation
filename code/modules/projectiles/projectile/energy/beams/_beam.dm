/*
 * Lasers, disablers and anything else which fires light.
 *
 * These are pulses by default, which travel like any other projectile.
 * Calling become_beam() before launch() turns one into a beam, which hits instantly.
 */
/obj/projectile/energy/beam
	name = "energy pulse"

	pass_flags = parent_type::pass_flags | PASS_FLAG_GLASS | PASS_FLAG_GRILLE

	damage = 20
	flag = "laser"
	eyeblur = 4

	has_beam_mode = TRUE

	// What this looks like as a beam, as pulses use their icon.
	var/beam_name = "energy beam"
	var/beam_muzzle_type = null
	var/beam_tracer_type = null
	var/beam_impact_type = null

	var/frequency = 1

/obj/projectile/energy/beam/become_beam()
	if(!has_beam_mode)
		return

	hitscan = TRUE
	invisibility = INVISIBILITY_MAXIMUM
	name = beam_name
	muzzle_type = beam_muzzle_type
	tracer_type = beam_tracer_type
	impact_type = beam_impact_type