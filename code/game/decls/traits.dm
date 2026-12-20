/*
 * Traits
 *
 * Simple yes or no abilities which any mob can have, see mob_traits.dm for the procs that use them.
 * Mobs can be born with them, and other things can give them to a mob or block them.
 */
/decl/trait

// Called when the provided mob gains this trait, unless it was created with it.
/decl/trait/proc/on_gain(mob/target)
	return

// Called when the provided mob loses this trait.
/decl/trait/proc/on_loss(mob/target)
	return

// Allows a mob to use things that need some dexterity, such as machinery, guns and scanners.
/decl/trait/advanced_tool_user