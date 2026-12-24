/*
 * Hallucinations
 *
 * Each subtype is one thing that a hallucinating mob can experience.
 * These are picked by /mob/living/carbon/proc/handle_hallucinations().
 */
/decl/hallucination
	// The percentage chance of this being picked each time a mob hallucinates.
	// These shouldn't add up to more than 100, whatever is left over is the chance of nothing happening.
	var/chance = 0

	// How long this lasts, picked at random between the two.
	var/min_duration = 0
	var/max_duration = 0

	// Whether a mob can experience this again while it's already happening.
	var/can_overlap = FALSE

// Makes the victim experience this hallucination, then ends it after its duration.
/decl/hallucination/proc/affect(mob/living/carbon/victim)
	if(!can_overlap && (src in victim.active_hallucinations))
		return

	var/effect = start(victim)
	if(isnull(effect))
		return

	LAZYADD(victim.active_hallucinations, src)
	spawn(rand(min_duration, max_duration))
		if(isnotnull(victim))
			LAZYREMOVE(victim.active_hallucinations, src)
			end(victim, effect)

// Starts the hallucination. Returns whatever end() needs to clean it up, or null if there's nothing to end.
/decl/hallucination/proc/start(mob/living/carbon/victim)
	return null

// Ends the hallucination. The effect is whatever start() returned.
/decl/hallucination/proc/end(mob/living/carbon/victim, effect)
	return

/*
 * Screwy HUD
 *
 * The health, oxygen or toxin indicators show the wrong thing.
 */
/decl/hallucination/screwy_hud
	chance = 15
	min_duration = 10 SECONDS
	max_duration = 25 SECONDS
	can_overlap = TRUE

/decl/hallucination/screwy_hud/start(mob/living/carbon/victim)
	victim.hal_screwyhud = pick(1, 2, 3, 3, 4, 4)
	return TRUE

/decl/hallucination/screwy_hud/end(mob/living/carbon/victim, effect)
	victim.hal_screwyhud = 0

/*
 * Strange Item
 *
 * A dangerous item appears in an empty hand, belt or pocket slot.
 */
/decl/hallucination/strange_item
	chance = 10
	min_duration = 10 SECONDS
	max_duration = 25 SECONDS

/decl/hallucination/strange_item/start(mob/living/carbon/victim)
	var/list/free_slots = list()
	if(isnull(victim.l_hand))
		free_slots.Add(UI_LHAND)
	if(isnull(victim.r_hand))
		free_slots.Add(UI_RHAND)
	if(ishuman(victim))
		var/mob/living/carbon/human/human_victim = victim
		if(isnull(human_victim.belt))
			free_slots.Add(UI_BELT)
		if(isnull(human_victim.l_pocket))
			free_slots.Add(UI_STORAGE1)
		if(isnull(human_victim.r_pocket))
			free_slots.Add(UI_STORAGE2)
	if(!length(free_slots))
		return null

	var/obj/item = new /obj()
	item.screen_loc = pick(free_slots)
	item.layer = 50
	switch(rand(1, 6))
		if(1)
			item.icon = 'icons/obj/weapons/gun.dmi'
			item.icon_state = "revolver"
			item.name = "Revolver"
		if(2)
			item.icon = 'icons/obj/items/assemblies/assemblies.dmi'
			item.icon_state = prob(25) ? "c4small_1" : "plastic-explosive0"
			item.name = "Mysterious Package"
		if(3)
			item.icon = 'icons/obj/weapons/weapons.dmi'
			item.icon_state = "sword1"
			item.name = "Sword"
		if(4)
			item.icon = 'icons/obj/weapons/weapons.dmi'
			item.icon_state = "stunbaton"
			item.name = "Stun Baton"
		if(5)
			item.icon = 'icons/obj/items/card.dmi'
			item.icon_state = "emag"
			item.name = "Cryptographic Sequencer"
		if(6)
			item.icon = 'icons/obj/weapons/grenade.dmi'
			item.icon_state = "flashbang1"
			item.name = "Flashbang"

	victim.client?.screen.Add(item)
	return item

/decl/hallucination/strange_item/end(mob/living/carbon/victim, effect)
	victim.client?.screen.Remove(effect)
	qdel(effect)

/*
 * Visions
 *
 * Something briefly appears on a random floor that the victim can see.
 */
/decl/hallucination/vision/start(mob/living/carbon/victim)
	var/list/turf/possible_turfs = list()
	for(var/turf/open/floor/F in view(victim, world.view))
		possible_turfs.Add(F)
	if(!length(possible_turfs))
		return null

	var/image/vision = get_image(pick(possible_turfs))
	victim.client?.images.Add(vision)
	return vision

/decl/hallucination/vision/end(mob/living/carbon/victim, effect)
	victim.client?.images.Remove(effect)

// Returns the image that the victim will see on the target turf.
/decl/hallucination/vision/proc/get_image(turf/target)
	RETURN_TYPE(/image)

	return null

// Space, fire or C4.
/decl/hallucination/vision/danger
	chance = 15
	min_duration = 1 SECOND
	max_duration = 5 SECONDS

/decl/hallucination/vision/danger/get_image(turf/target)
	switch(rand(1, 3))
		if(1)
			return image('icons/turf/space.dmi', target, "[rand(1, 25)]", TURF_LAYER)
		if(2)
			return image('icons/effects/fire.dmi', target, "1", TURF_LAYER)
		if(3)
			return image('icons/obj/items/assemblies/assemblies.dmi', target, "plastic-explosive2", OBJ_LAYER + 0.01)

// A husked body or a xenomorph.
/decl/hallucination/vision/body
	chance = 5
	min_duration = 5 SECONDS
	max_duration = 8 SECONDS

/decl/hallucination/vision/body/get_image(turf/target)
	switch(rand(1, 4))
		if(1)
			return image('icons/mob/human.dmi', target, "husk_l", TURF_LAYER)
		if(2, 3)
			return image('icons/mob/human.dmi', target, "husk_s", TURF_LAYER)
		if(4)
			return image('icons/mob/simple/alien.dmi', target, "alienother", TURF_LAYER)
//		if(5)
//			return image('xcomalien.dmi', target, "chryssalid", TURF_LAYER)

/*
 * Strange Noise
 *
 * A sound that only the victim can hear.
 */
/decl/hallucination/noise
	chance = 25

	// The sounds which can be played, each with an equal chance.
	// If an entry is a list, then one sound is picked from it.
	var/list/noises = list(
		'sound/machines/airlock.ogg',
		list('sound/effects/explosion/explosion1.ogg', 'sound/effects/explosion/explosion2.ogg'),
		'sound/effects/explosion/explosionfar.ogg',
		'sound/effects/glass/glass_break1.ogg',
		'sound/effects/glass/glass_break2.ogg',
		'sound/effects/glass/glass_break3.ogg',
		'sound/machines/twobeep.ogg',
		'sound/machines/windowdoor.ogg',
		'sound/weapons/gun/gunshot.ogg',
		'sound/weapons/melee/smash.ogg',
		'sound/weapons/gun/taser.ogg',
		// These sounds are (mostly) taken from Hidden: Source.
		list(
			'sound/effects/ghost.ogg', 'sound/effects/ghost2.ogg', 'sound/effects/Heart Beat.ogg', 'sound/effects/screech.ogg',
			'sound/hallucinations/behind_you1.ogg', 'sound/hallucinations/behind_you2.ogg', 'sound/hallucinations/far_noise.ogg',
			'sound/hallucinations/growl1.ogg', 'sound/hallucinations/growl2.ogg', 'sound/hallucinations/growl3.ogg',
			'sound/hallucinations/im_here1.ogg', 'sound/hallucinations/im_here2.ogg', 'sound/hallucinations/i_see_you1.ogg',
			'sound/hallucinations/i_see_you2.ogg', 'sound/hallucinations/look_up1.ogg', 'sound/hallucinations/look_up2.ogg',
			'sound/hallucinations/over_here1.ogg', 'sound/hallucinations/over_here2.ogg', 'sound/hallucinations/over_here3.ogg',
			'sound/hallucinations/turn_around1.ogg', 'sound/hallucinations/turn_around2.ogg', 'sound/hallucinations/veryfar_noise.ogg',
			'sound/hallucinations/wail.ogg'
		)
	)

	// Sounds which are played twice. To make it more realistic, there are two gunshots (enough to kill).
	var/list/repeated_noises = list('sound/weapons/gun/gunshot.ogg', 'sound/weapons/gun/taser.ogg')

/decl/hallucination/noise/start(mob/living/carbon/victim)
	var/noise = pick(noises)
	if(islist(noise))
		noise = pick(noise)

	SOUND_TO(victim, noise)
	if(noise in repeated_noises)
		spawn(rand(1 SECOND, 3 SECONDS))
			SOUND_TO(victim, noise)
	return null

/*
 * Fake Death
 *
 * The victim collapses as if they were dying.
 */
/decl/hallucination/fake_death
	chance = 2
	min_duration = 5 SECONDS
	max_duration = 10 SECONDS
	can_overlap = TRUE

/decl/hallucination/fake_death/start(mob/living/carbon/victim)
//	victim.sleeping_willingly = 1
	victim.SetSleeping(20)
	victim.hal_crit = TRUE
	victim.hal_screwyhud = 1
	return TRUE

/decl/hallucination/fake_death/end(mob/living/carbon/victim, effect)
//	victim.sleeping_willingly = 0
	victim.SetSleeping(0)
	victim.hal_crit = FALSE
	victim.hal_screwyhud = 0