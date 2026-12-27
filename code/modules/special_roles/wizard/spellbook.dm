/obj/item/spellbook
	name = "spell book"
	desc = "The legendary book of spells of the wizard."
	icon = 'icons/obj/library.dmi'
	icon_state ="book"
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_TINY
	var/uses = 5
	var/temp = null
	var/max_uses = 5
	var/op = 1

	// Which spell each of the choices gives, the artefacts aren't in here.
	var/static/list/spell_types = list(
		"magicmissile" = /datum/action/spell/targeted/projectile/magic_missile,
		"fireball" = /datum/action/spell/targeted/projectile/dumbfire/fireball,
		"disintegrate" = /datum/action/spell/targeted/inflict_handler/disintegrate,
		"disabletech" = /datum/action/spell/targeted/emplosion/disable_tech,
		"smoke" = /datum/action/spell/targeted/smoke,
		"blind" = /datum/action/spell/targeted/trigger/blind,
		"mindswap" = /datum/action/spell/targeted/mind_transfer,
		"forcewall" = /datum/action/spell/aoe_turf/conjure/forcewall,
		"blink" = /datum/action/spell/targeted/turf_teleport/blink,
		"teleport" = /datum/action/spell/targeted/area_teleport/teleport,
		"mutate" = /datum/action/spell/targeted/genetic/mutate,
		"etherealjaunt" = /datum/action/spell/targeted/ethereal_jaunt,
		"knock" = /datum/action/spell/aoe_turf/knock,
		"horseman" = /datum/action/spell/targeted/horsemask
	)

// Returns the link for memorising one of the spells, with how many seconds it takes to recharge.
/obj/item/spellbook/proc/get_spell_link(choice, label)
	var/datum/action/spell/spell_type = spell_types[choice]
	return "<A href='byond://?src=\ref[src];spell_choice=[choice]'>[label]</A> ([initial(spell_type.cooldown_time) / (1 SECOND)])<BR>"

/obj/item/spellbook/attack_self(mob/user)
	user.set_machine(src)
	var/dat
	if(temp)
		dat = "[temp]<BR><BR><A href='byond://?src=\ref[src];temp=1'>Clear</A>"
	else
		dat = "<B>The Book of Spells:</B><BR>"
		dat += "Spells left to memorize: [uses]<BR>"
		dat += "<HR>"
		dat += "<B>Memorize which spell:</B><BR>"
		dat += "<I>The number after the spell name is the cooldown time.</I><BR>"
		dat += get_spell_link("magicmissile", "Magic Missile")
		dat += get_spell_link("fireball", "Fireball")
		//dat += get_spell_link("disintegrate", "Disintegrate")
		dat += get_spell_link("disabletech", "Disable Technology")
		dat += get_spell_link("smoke", "Smoke")
		dat += get_spell_link("blind", "Blind")
		dat += get_spell_link("mindswap", "Mind Transfer")
		dat += get_spell_link("forcewall", "Forcewall")
		dat += get_spell_link("blink", "Blink")
		dat += get_spell_link("teleport", "Teleport")
		dat += get_spell_link("mutate", "Mutate")
		dat += get_spell_link("etherealjaunt", "Ethereal Jaunt")
		dat += get_spell_link("knock", "Knock")
		dat += get_spell_link("horseman", "Curse of the Horseman")
//		if(op)
//			dat += "<A href='byond://?src=\ref[src];spell_choice=summonguns'>Summon Guns</A> (One time use, global spell)<BR>"
		dat += "<HR>"
		dat += "<B>Artefacts:</B><BR>"
		dat += "Powerful items imbued with eldritch magics. Summoning one will count towards your maximum number of spells.<BR>"
		dat += "It is recommended that only experienced wizards attempt to wield such artefacts.<BR>"
		dat += "<HR>"
		dat += "<A href='byond://?src=\ref[src];spell_choice=staffchange'>Staff of Change</A><BR>"
		dat += "<HR>"
		dat += "<A href='byond://?src=\ref[src];spell_choice=mentalfocus'>Mental Focus</A><BR>"
		dat += "<HR>"
		dat += "<A href='byond://?src=\ref[src];spell_choice=soulstone'>Six Soul Stone Shards and the spell Artificer</A><BR>"
		dat += "<HR>"
		dat += "<A href='byond://?src=\ref[src];spell_choice=armor'>Mastercrafted Armor Set</A><BR>"
		dat += "<HR>"
		dat += "<A href='byond://?src=\ref[src];spell_choice=staffanimation'>Staff of Animation</A><BR>"
		dat += "<HR>"
		if(op)
			dat += "<A href='byond://?src=\ref[src];spell_choice=rememorize'>Re-memorize Spells</A><BR>"
	SHOW_BROWSER(user, dat, "window=radio")
	onclose(user, "radio")
	return

/obj/item/spellbook/Topic(href, href_list)
	..()
	var/mob/living/carbon/human/H = usr

	if(H.stat || H.restrained())
		return
	if(!H.is_person())
		return TRUE

	if(loc == H || (in_range(src, H) && isturf(loc)))
		H.set_machine(src)
		if(href_list["spell_choice"])
			if(href_list["spell_choice"] == "rememorize")
				var/area/enemy/wizard_station/A = locate()
				if(usr in A.contents)
					uses = max_uses
					H.remove_spells()
					temp = "All spells have been removed. You may now memorize a new set of spells."
					feedback_add_details("wizard_spell_learned","UM") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
				else
					temp = "You may only re-memorize spells whilst located inside the wizard sanctuary."
			else if(uses >= 1 && max_uses >=1)
				var/spell_type = spell_types[href_list["spell_choice"]]
				if(isnotnull(spell_type) && (locate(spell_type) in H.actions))
					temp = "You already know that spell."
				else
					uses--
					if(isnotnull(spell_type))
						H.add_spell(spell_type)
					switch(href_list["spell_choice"])
						if("magicmissile")
							feedback_add_details("wizard_spell_learned", "MM") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell fires several, slow moving, magic projectiles at nearby targets. If they hit a target, it is paralyzed and takes minor damage."
						if("fireball")
							feedback_add_details("wizard_spell_learned", "FB") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell fires a fireball in the direction you're facing and does not require wizard garb. Be careful not to fire it at people that are standing next to you."
						if("disintegrate")
							feedback_add_details("wizard_spell_learned", "DG") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell instantly kills somebody adjacent to you with the vilest of magick. It has a long cooldown."
						if("disabletech")
							feedback_add_details("wizard_spell_learned", "DT") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell disables all weapons, cameras and most other technology in range."
						if("smoke")
							feedback_add_details("wizard_spell_learned", "SM") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell spawns a cloud of choking smoke at your location and does not require wizard garb."
						if("blind")
							feedback_add_details("wizard_spell_learned", "BD") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell temporarly blinds a single person and does not require wizard garb."
						if("mindswap")
							feedback_add_details("wizard_spell_learned", "MT") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell allows the user to switch bodies with a target. Careful to not lose your memory in the process."
						if("forcewall")
							feedback_add_details("wizard_spell_learned", "FW") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell creates an unbreakable wall that lasts for 30 seconds and does not need wizard garb."
						if("blink")
							feedback_add_details("wizard_spell_learned", "BL") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell randomly teleports you a short distance. Useful for evasion or getting into areas if you have patience."
						if("teleport")
							feedback_add_details("wizard_spell_learned", "TP") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell teleports you to a type of area of your selection. Very useful if you are in danger, but has a decent cooldown, and is unpredictable."
						if("mutate")
							feedback_add_details("wizard_spell_learned", "MU") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell causes you to turn into a hulk and gain telekinesis for a short while."
						if("etherealjaunt")
							feedback_add_details("wizard_spell_learned", "EJ") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell creates your ethereal form, temporarily making you invisible and able to pass through walls."
						if("knock")
							feedback_add_details("wizard_spell_learned", "KN") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell opens nearby doors and does not require wizard garb."
						if("horseman")
							feedback_add_details("wizard_spell_learned", "HH") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							temp = "This spell will curse a person to wear an unremovable horse mask (it has glue on the inside) and speak like a horse. It does not require a wizard garb. Do note the curse will disintegrate the target's current mask if they are wearing one."
						if("summonguns")
							feedback_add_details("wizard_spell_learned", "SG") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							H.rightandwrong()
							max_uses--
							temp = "Nothing could possibly go wrong with arming a crew of lunatics just itching for an excuse to kill eachother. Just be careful not to get hit in the crossfire!"
						if("staffchange")
							feedback_add_details("wizard_spell_learned", "ST") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							new /obj/item/gun/energy/staff(GET_TURF(H))
							temp = "An artefact that spits bolts of coruscating energy which cause the target's very form to reshape itself"
							max_uses--
						if("mentalfocus")
							feedback_add_details("wizard_spell_learned", "MF") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							new /obj/item/gun/energy/staff/focus(GET_TURF(H))
							temp = "An artefact that channels the will of the user into destructive bolts of force."
							max_uses--
						if("soulstone")
							feedback_add_details("wizard_spell_learned", "SS") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							new /obj/item/belt/soulstone/full(GET_TURF(H))
							H.add_spell(/datum/action/spell/aoe_turf/conjure/construct)
							temp = "Soul Stone Shards are ancient tools capable of capturing and harnessing the spirits of the dead and dying. The spell Artificer allows you to create arcane machines for the captured souls to pilot."
							max_uses--
						if("armor")
							feedback_add_details("wizard_spell_learned", "HS") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							new /obj/item/clothing/shoes/sandal(GET_TURF(H)) //In case they've lost them.
							new /obj/item/clothing/gloves/purple(GET_TURF(H))//To complete the outfit
							new /obj/item/clothing/suit/space/rig/wizard(GET_TURF(H))
							new /obj/item/clothing/head/helmet/space/rig/wizard(GET_TURF(H))
							temp = "An artefact suit of armor that allows you to cast spells while providing more protection against attacks and the void of space."
							max_uses--
						if("staffanimation")
							feedback_add_details("wizard_spell_learned", "SA") //please do not change the abbreviation to keep data processing consistent. Add a unique id to any new spells
							new /obj/item/gun/energy/staff/animate(GET_TURF(H))
							temp = "An artefact that spits bolts of life-force which causes objects which are hit by it to animate and come to life! This magic doesn't affect machines."
							max_uses--
		else
			if(href_list["temp"])
				temp = null
		attack_self(H)

	return