/decl/blood_rune/emp
	name = "emp"
	words = list("destroy", "see", "technology")
	incantation = "Ta'gh fara%qha fel d'amar det!"
	can_imbue = TRUE

	tome_order = 6
	tome_name = "Disable technology"
	tome_heading = "Disable Technology"
	tome_description = "Invoking this rune creates a strong electromagnetic pulse in a small radius, making it basically analogic to an EMP grenade. You can imbue this rune into a talisman, making it a decent defensive item."

/decl/blood_rune/emp/invoke(mob/living/user, obj/effect/rune/blood/source)
	disable_technology(user, source, source.loc)

// The talisman is in somebody's hand, so the pulse comes from them instead.
/decl/blood_rune/emp/invoke_talisman(mob/living/user, obj/item/paper/talisman/source)
	disable_technology(user, source, user.loc)
	return TRUE

/decl/blood_rune/emp/proc/disable_technology(mob/living/user, atom/source, atom/epicentre)
	chant(user, source)
	playsound(epicentre, 'sound/items/Welder2.ogg', 25, 1)
	var/turf/T = GET_TURF(epicentre)
	T?.hotspot_expose(700, 125)
	empulse(epicentre, 1, 3)
	qdel(source)