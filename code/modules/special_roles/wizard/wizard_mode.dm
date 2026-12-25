/datum/game_mode/wizard
	name = "wizard"
	config_tag = "wizard"
	antagonist_roles = list(/decl/special_role/wizard)
	required_players = 2
	required_players_secret = 10
	recommended_enemies = 1

	uplink_welcome = "Wizardly Uplink Console:"
	uplink_uses = 10

/datum/game_mode/wizard/get_announce_content()
	. = list()
	. += "<B>The current game mode is - Wizard!</B>"
	. += "<B>There is a [SPAN_WARNING("SPACE WIZARD")] on the station. You can't let them achieve their objective!</B>"

/*/datum/game_mode/proc/learn_basic_spells(mob/living/carbon/human/wizard_mob)
	if (!istype(wizard_mob))
		return
	if(!CONFIG_GET(/decl/configuration_entry/feature_object_spell_system))
		wizard_mob.verbs += /client/proc/jaunt
		wizard_mob.mind.special_verbs += /client/proc/jaunt
	else
		wizard_mob.spell_list += new /obj/effect/proc_holder/spell/targeted/ethereal_jaunt(usr)
*/

//OTHER PROCS

//To batch-remove wizard spells. Linked to mind.dm.
/mob/living/proc/spellremove(mob/M)
	for(var/obj/effect/proc_holder/spell/spell_to_remove in src.spell_list)
		qdel(spell_to_remove)

/*Checks if the wizard can cast spells.
Made a proc so this is not repeated 14 (or more) times.*/
/mob/proc/casting()
//Removed the stat check because not all spells require clothing now.
	var/mob/living/carbon/human/caster = usr
	if(!istype(caster.wear_suit, /obj/item/clothing/suit/wizrobe))
		to_chat(usr, "I don't feel strong enough without my robe.")
		return FALSE
	if(!istype(caster.shoes, /obj/item/clothing/shoes/sandal))
		to_chat(usr, "I don't feel strong enough without my sandals.")
		return FALSE
	if(!istype(caster.head, /obj/item/clothing/head/wizard))
		to_chat(usr, "I don't feel strong enough without my hat.")
		return FALSE
	else
		return TRUE