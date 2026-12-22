/*
 * Human Actions
 */
/decl/vv_action/set_species
	name = "Set Species"
	section = VV_SECTION_HUMAN
	href_key = "setspecies"
	required_rights = R_SPAWN
	target_types = list(/mob/living/carbon/human)

/decl/vv_action/set_species/execute(client/user, mob/living/carbon/human/target, list/href_list)
	var/new_species = input(user, "Please choose a new species.", "Species", null) as null | anything in GLOBL.all_species
	if(isnull(new_species))
		return FALSE
	if(GC_DESTROYED(target))
		to_chat(user, "Mob doesn't exist anymore.")
		return FALSE

	if(!target.change_species(GLOBL.all_species[new_species]))
		to_chat(user, "Failed! Something went wrong.")
		return FALSE

	to_chat(user, "Set species of [target] to [target.species].")
	return TRUE

/*
 * Transformations
 *
 * These ask for confirmation, then use the admin topic which does the same thing.
 */
/decl/vv_action/transform
	required_rights = R_SPAWN
	target_types = list(/mob/living/carbon/human)

	// The href key of the admin topic to use.
	var/admin_topic_key = null

/decl/vv_action/transform/execute(client/user, mob/living/carbon/human/target, list/href_list)
	if(alert(user, "Confirm mob type change?", null, "Transform", "Cancel") != "Transform")
		return FALSE
	if(GC_DESTROYED(target))
		to_chat(user, "Mob doesn't exist anymore.")
		return FALSE

	var/list/topic_href_list = list()
	topic_href_list[admin_topic_key] = "\ref[target]"
	user.holder.Topic("", topic_href_list)
	return TRUE

/decl/vv_action/transform/ai
	name = "Make AI"
	section = VV_SECTION_HUMAN
	href_key = "makeai"
	admin_topic_key = "makeai"

/decl/vv_action/transform/robot
	name = "Make cyborg"
	section = VV_SECTION_HUMAN
	href_key = "makerobot"
	admin_topic_key = "makerobot"

/decl/vv_action/transform/monkey
	name = "Make monkey"
	section = VV_SECTION_HUMAN
	href_key = "makemonkey"
	admin_topic_key = "monkeyone"

/decl/vv_action/transform/alien
	name = "Make alien"
	section = VV_SECTION_HUMAN
	href_key = "makealien"
	admin_topic_key = "makealien"

/decl/vv_action/transform/slime
	name = "Make slime"
	section = VV_SECTION_HUMAN
	href_key = "makeslime"
	admin_topic_key = "makeslime"