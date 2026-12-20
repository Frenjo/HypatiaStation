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

// Makes a mob look dead while they're still alive, they can't move or do anything.
/decl/trait/fake_death

/decl/trait/fake_death/on_gain(mob/target)
	target.update_canmove()

/decl/trait/fake_death/on_loss(mob/target)
	target.update_canmove()

// Stops a mob from being damaged.
/decl/trait/godmode

// The mob is too small to open doors by walking into them, or to reach a door's wires.
/decl/trait/small