GLOBAL_GLOBL_LIST_NEW(obj/effect/rune/rune_list)

// The parts which aren't specific to any one cult.
/obj/effect/rune
	desc = ""
	anchored = TRUE
	icon = 'icons/obj/rune.dmi'
	icon_state = "1"
	layer = TURF_LAYER

/obj/effect/rune/New()
	. = ..()
	GLOBL.rune_list.Add(src)

	// AIs can't see runes.
	var/image/blood = image(loc = src)
	blood.override = 1
	for(var/mob/living/silicon/ai/AI in GLOBL.player_list)
		AI.client.images += blood

/obj/effect/rune/Destroy()
	GLOBL.rune_list.Remove(src)
	return ..()

/*
 * Blood Runes
 *
 * What these do is decided by their /decl/blood_rune.
 */
/obj/effect/rune/blood
	var/word1
	var/word2
	var/word3

	var/decl/blood_rune/rune = null // What the words mean, or null if they don't mean anything.

/obj/effect/rune/blood/proc/set_words(new_word1, new_word2, new_word3)
	word1 = new_word1
	word2 = new_word2
	word3 = new_word3
	rune = get_blood_rune(word1, word2, word3)

/obj/effect/rune/blood/get_examine_text(mob/user)
	. = ..()
	if(!in_range(src, user))
		return

	if(!iscultist(user))
		. += "A strange collection of symbols drawn in blood."
		return

	if(!desc)
		. += SPAN_WARNING("A spell circle drawn in blood. It reads: <i>[word1] [word2] [word3]</i>.")
	else
		. += SPAN_WARNING("Explosive Runes inscription in blood. It reads: <i>[desc]</i>.")

/obj/effect/rune/blood/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/tome) && iscultist(user))
		to_chat(user, "You retrace your steps, carefully undoing the lines of the rune.")
		qdel(src)
		return TRUE

	if(istype(I, /obj/item/nullrod))
		to_chat(user, SPAN_INFO("You disrupt the vile magic with the deadening field of the null rod!"))
		qdel(src)
		return TRUE

	return ..()

/obj/effect/rune/blood/attack_hand(mob/living/user)
	if(!iscultist(user))
		to_chat(user, "You can't mouth the arcane scratchings without fumbling over them.")
		return
	if(istype(user.wear_mask, /obj/item/clothing/mask/muzzle))
		to_chat(user, "You are unable to speak the words of the rune.")
		return

	if(isnull(rune) || prob(user.getBrainLoss()))
		var/decl/blood_rune/base_rune = GET_DECL_INSTANCE(/decl/blood_rune)
		base_rune.fizzle(user, src)
		return
	rune.invoke(user, src)

/obj/effect/rune/blood/proc/check_icon()
	icon = get_uristrune_cult(word1, word2, word3)