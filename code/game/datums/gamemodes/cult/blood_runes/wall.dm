/decl/blood_rune/wall
	name = "wall"
	words = list("destroy", "travel", "self")
	incantation = "Khari%d! Eske'te tannin!"

	tome_order = 15
	tome_name = "Create a wall"
	tome_description = "Invoking this rune solidifies the air above it, creating an an invisible wall. To remove the wall, simply invoke the rune again."

/decl/blood_rune/wall/invoke(mob/living/user, obj/effect/rune/blood/source)
	chant(user, source)
	source.density = !source.density
	user.take_organ_damage(2, 0)
	if(source.density)
		to_chat(user, SPAN_WARNING("Your blood flows into the rune, and you feel that the very space over the rune thickens."))
	else
		to_chat(user, SPAN_WARNING("Your blood flows into the rune, and you feel as the rune releases its grasp on space."))