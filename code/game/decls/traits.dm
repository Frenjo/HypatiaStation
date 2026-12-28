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

// The mob has at least one alien embryo growing inside of it, each of which is a separate source.
/decl/trait/alien_host

// Permanent blindness, it doesn't wear off like being blinded does.
/decl/trait/blind

// The mob's fingers are too big to fire a gun.
/decl/trait/chunky_fingers

// Makes a mob hurt itself or drop things by accident, see fumbles().
/decl/trait/clumsy

// Permanent deafness, it doesn't wear off like being deafened does.
/decl/trait/deaf

// Lets a mob read and write, see can_read() and can_write().
/decl/trait/literate

// Stops a mob from speaking.
/decl/trait/mute

// Blurs the edges of a mob's vision, unless they're wearing prescription glasses.
/decl/trait/nearsighted

// Makes a mob look dead while they're still alive, they can't move or do anything.
/decl/trait/fake_death

/decl/trait/fake_death/on_gain(mob/target)
	target.update_canmove()

/decl/trait/fake_death/on_loss(mob/target)
	target.update_canmove()

// Stops a mob from being damaged.
/decl/trait/godmode

// Lets a human wear an ID, a belt and things in their pockets without a uniform.
/decl/trait/no_uniform_needed

/decl/trait/no_uniform_needed/on_loss(mob/target)
	if(!ishuman(target))
		return
	var/mob/living/carbon/human/human_target = target
	if(!human_target.has_uniform_slots())
		human_target.drop_uniform_slots()

// The mob is too small to open doors by walking into them, or to reach a door's wires.
/decl/trait/small

// Lets a mob crawl through vents by alt-clicking on one.
/decl/trait/ventcrawler

/decl/trait/ventcrawler/on_gain(mob/target)
	explain(target)

// This is also called whenever somebody logs into a mob with this trait.
/decl/trait/ventcrawler/proc/explain(mob/target)
	to_chat(target, SPAN_INFO("You can crawl through vents! Alt-click one next to you to travel through the pipes."))