/*
 * Slime Person Organs
 *
 * A slime person can't be cloned, but their core can grow them a new body if it's been taken out and is given enough plasma.
 */
/obj/item/organ/internal/brain/slime
	name = "slime core"
	desc = "A complex, organic knot of jelly and crystalline particles."
	icon = 'icons/obj/organs.dmi'
	icon_state = "slime_core"
	atom_flags = ATOM_FLAG_OPEN_CONTAINER

	// These are remembered from whoever we were last taken out of, as brain mobs don't keep them.
	var/list/decl/language/known_languages = null
	var/flavour_text = null

/obj/item/organ/internal/brain/slime/initialise()
	. = ..()
	create_reagents(50)

/obj/item/organ/internal/brain/slime/remove()
	if(isnotnull(owner))
		known_languages = owner.languages.Copy()
		flavour_text = owner.flavor_text
	. = ..()

// Returns the mob that our player is using, or null if they can't or don't want to come back.
/obj/item/organ/internal/brain/slime/proc/get_player_mob()
	RETURN_TYPE(/mob)

	if(isnull(brainmob?.mind))
		return null
	if(isnotnull(brainmob.key))
		return brainmob
	for(var/mob/dead/ghost/ghost in GLOBL.player_list)
		if(ghost.can_reenter_corpse && ghost.mind == brainmob.mind)
			return ghost
	return null

// Grows a new body for whoever we belong to, which uses us up. They come back hurt and hungry.
// Returns TRUE if it worked.
/obj/item/organ/internal/brain/slime/proc/regrow_body()
	var/mob/player = get_player_mob()
	if(isnull(player))
		return FALSE

	var/mob/living/carbon/human/body = new /mob/living/carbon/human(GET_TURF(src), /decl/species/slime)
	body.real_name = brainmob.real_name
	body.name = body.real_name
	body.dna = brainmob.dna.Clone()
	body.dna.species = body.species.type // We might have spent some time inside of somebody else.
	body.UpdateAppearance()
	body.languages |= known_languages
	body.flavor_text = flavour_text

	body.nutrition = 100
	body.take_overall_damage(25, 25) // Any more than this and the shock could kill them.
	body.Paralyse(4)

	brainmob.mind.transfer_to(body)
	if(isnull(body.key)) // This only happens by itself if they were still inside of us.
		body.key = player.key
	to_chat(body, SPAN_NOTICE("<b>Your core swells as a new body forms around it.</b>"))
	qdel(src)
	return TRUE
