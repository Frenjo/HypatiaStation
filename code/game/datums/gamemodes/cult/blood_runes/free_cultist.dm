/decl/blood_rune/free_cultist
	name = "freedom"
	words = list("travel", "technology", "other")
	incantation = "Khari%d! Gual'te nikka!"
	required_chanters = 3

	tome_order = 17
	tome_name = "Free a cultist"
	tome_description = "This rune unhandcuffs and unbuckles any cultist of your choice, no matter where he is. You need to have 3 people invoking the rune for it to work. Invoking it takes heavy strain on the bodies of all chanting cultists."

/decl/blood_rune/free_cultist/invoke(mob/living/user, obj/effect/rune/blood/source)
	var/list/mob/living/carbon/chanters = get_chanters(source)
	if(length(chanters) < required_chanters)
		fizzle(user, source)
		return

	var/list/mob/living/carbon/choices = list()
	for_no_type_check(var/datum/mind/cultist_mind, get_antagonists(/decl/special_role/cultist))
		if(iscarbon(cultist_mind.current) && !(cultist_mind.current in chanters))
			choices += cultist_mind.current
	var/mob/living/carbon/cultist = input(user, "Choose the one who you want to free", "Followers of Geometer") as null|anything in choices
	if(isnull(cultist))
		fizzle(user, source)
		return
	if(cultist == user) //just to be sure.
		return
	if(!is_restrained(cultist))
		to_chat(user, SPAN_WARNING("The [cultist] is already free."))
		return

	release(cultist)
	for_no_type_check(var/mob/living/carbon/C, chanters)
		C.take_overall_damage(15, 0)
		chant(C, source)
	qdel(source)

/decl/blood_rune/free_cultist/proc/is_restrained(mob/living/carbon/cultist)
	if(isnotnull(cultist.buckled) || isnotnull(cultist.handcuffed) || istype(cultist.wear_mask, /obj/item/clothing/mask/muzzle))
		return TRUE
	if(istype(cultist.loc, /obj/structure/closet))
		var/obj/structure/closet/closet = cultist.loc
		if(closet.welded)
			return TRUE
	if(istype(cultist.loc, /obj/structure/closet/secure))
		var/obj/structure/closet/secure/secure_closet = cultist.loc
		return secure_closet.locked
	if(istype(cultist.loc, /obj/machinery/dna_scannernew))
		var/obj/machinery/dna_scannernew/scanner = cultist.loc
		return scanner.locked
	return FALSE

/decl/blood_rune/free_cultist/proc/release(mob/living/carbon/cultist)
	cultist.buckled?.unbuckle()
	if(isnotnull(cultist.handcuffed))
		cultist.drop_from_inventory(cultist.handcuffed)
	if(isnotnull(cultist.legcuffed))
		cultist.drop_from_inventory(cultist.legcuffed)
	if(istype(cultist.wear_mask, /obj/item/clothing/mask/muzzle))
		cultist.drop_from_inventory(cultist.wear_mask)
	if(istype(cultist.loc, /obj/structure/closet))
		var/obj/structure/closet/closet = cultist.loc
		closet.welded = FALSE
	if(istype(cultist.loc, /obj/structure/closet/secure))
		var/obj/structure/closet/secure/secure_closet = cultist.loc
		secure_closet.locked = FALSE
	if(istype(cultist.loc, /obj/machinery/dna_scannernew))
		var/obj/machinery/dna_scannernew/scanner = cultist.loc
		scanner.locked = FALSE