/obj/item/paper/talisman
	icon_state = "paper_talisman"

	var/rune_type = null // The typepath of the /decl/blood_rune that this has been imbued with.
	var/destination = null // The last word of the rune, if it had one that linked it to others.

/obj/item/paper/talisman/New(loc, new_rune_type, new_destination)
	. = ..()
	if(isnotnull(new_rune_type))
		rune_type = new_rune_type
	if(isnotnull(new_destination))
		destination = new_destination
		info = new_destination

/obj/item/paper/talisman/attack_self(mob/living/user)
	if(!iscultist(user))
		to_chat(user, "You see strange symbols on the paper. Are they supposed to mean something?")
		return

	use_talisman(user)

/obj/item/paper/talisman/proc/use_talisman(mob/living/user)
	if(isnull(rune_type))
		return
	var/decl/blood_rune/rune = GET_DECL_INSTANCE(rune_type)
	if(rune.talisman_needs_target)
		to_chat(user, SPAN_WARNING("To use this talisman, attack your target directly."))
		return

	if(!rune.invoke_talisman(user, src))
		return
	user.take_organ_damage(5, 0)
	if(!GC_DESTROYED(src))
		qdel(src)

/obj/item/paper/talisman/attack(mob/living/carbon/T, mob/living/user)
	if(!iscultist(user) || isnull(rune_type))
		return ..()
	var/decl/blood_rune/rune = GET_DECL_INSTANCE(rune_type)
	if(!rune.talisman_needs_target)
		return ..() ///If its some other talisman, use the generic attack code, is this supposed to work this way?

	user.take_organ_damage(5, 0)
	if(rune.invoke_talisman(user, src, T))
		qdel(src)

/*
 * Supply Talismans
 *
 * Every cultist starts with one of these, which can be turned into other things.
 */
/obj/item/paper/talisman/supply
	var/uses = 5

/obj/item/paper/talisman/supply/use_talisman(mob/living/user)
	supply()
	user.take_organ_damage(5, 0)

/obj/item/paper/talisman/supply/proc/supply()
	if(!src.uses)
		qdel(src)
		return

	var/dat = "<B>There are [src.uses] bloody runes on the parchment.</B><BR>"
	dat += "Please choose the chant to be imbued into the fabric of reality.<BR>"
	dat += "<HR>"
	dat += "<A href='byond://?src=\ref[src];rune=newtome'>N'ath reth sh'yro eth d'raggathnor!</A> - Allows you to summon a new arcane tome.<BR>"
	dat += "<A href='byond://?src=\ref[src];rune=teleport'>Sas'so c'arta forbici!</A> - Allows you to move to a rune with the same last word.<BR>"
	dat += "<A href='byond://?src=\ref[src];rune=emp'>Ta'gh fara'qha fel d'amar det!</A> - Allows you to destroy technology in a short range.<BR>"
	dat += "<A href='byond://?src=\ref[src];rune=conceal'>Kla'atu barada nikt'o!</A> - Allows you to conceal the runes you placed on the floor.<BR>"
	dat += "<A href='byond://?src=\ref[src];rune=communicate'>O bidai nabora se'sma!</A> - Allows you to coordinate with others of your cult.<BR>"
	dat += "<A href='byond://?src=\ref[src];rune=runestun'>Fuu ma'jin</A> - Allows you to stun a person by attacking them with the talisman.<BR>"
	dat += "<A href='byond://?src=\ref[src];rune=armor'>Sa tatha najin</A> - Allows you to summon armoured robes and an unholy blade<BR>"
	dat += "<A href='byond://?src=\ref[src];rune=soulstone'>Kal om neth</A> - Summons a soul stone<BR>"
	dat += "<A href='byond://?src=\ref[src];rune=construct'>Da A'ig Osk</A> - Summons a construct shell for use with captured souls. It is too large to carry on your person.<BR>"
	SHOW_BROWSER(usr, dat, "window=id_com;size=350x200")
	return

/obj/item/paper/talisman/supply/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(user.stat || user.restrained() || !in_range(src, user))
		return FALSE

/obj/item/paper/talisman/supply/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("rune"))
		switch(topic.get_str("rune"))
			if("newtome")
				new /obj/item/paper/talisman(GET_TURF(user), /decl/blood_rune/summon_tome)
			if("teleport")
				if(!cultwords["travel"])
					runerandom()
				new /obj/item/paper/talisman(GET_TURF(user), /decl/blood_rune/teleport, cultwords[pick(engwords)])
			if("emp")
				new /obj/item/paper/talisman(GET_TURF(user), /decl/blood_rune/emp)
			if("conceal")
				new /obj/item/paper/talisman(GET_TURF(user), /decl/blood_rune/conceal)
			if("communicate")
				new /obj/item/paper/talisman(GET_TURF(user), /decl/blood_rune/communicate)
			if("runestun")
				new /obj/item/paper/talisman(GET_TURF(user), /decl/blood_rune/stun)
			if("armor")
				new /obj/item/paper/talisman(GET_TURF(user), /decl/blood_rune/summon_armour)
			if("soulstone")
				new /obj/item/soulstone(GET_TURF(user))
			if("construct")
				new /obj/structure/constructshell(GET_TURF(user))
		uses--
		supply()