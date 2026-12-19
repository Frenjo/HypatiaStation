/*
 * Mob Actions
 */
/decl/vv_action/give_spell
	name = "Give Spell"
	section = VV_SECTION_MOB
	href_key = "give_spell"
	required_rights = R_ADMIN | R_FUN
	refreshes = TRUE

/decl/vv_action/give_spell/execute(client/user, mob/target, list/href_list)
	user.give_spell(target)
	return TRUE

/decl/vv_action/give_disease
	name = "Give Disease"
	section = VV_SECTION_MOB
	href_key = "give_disease"
	required_rights = R_ADMIN | R_FUN
	refreshes = TRUE

/decl/vv_action/give_disease/execute(client/user, mob/target, list/href_list)
	user.give_disease(target)
	return TRUE

/decl/vv_action/toggle_godmode
	name = "Toggle Godmode"
	section = VV_SECTION_MOB
	href_key = "godmode"
	required_rights = R_REJUVENATE
	refreshes = TRUE

/decl/vv_action/toggle_godmode/execute(client/user, mob/target, list/href_list)
	user.cmd_admin_godmode(target)
	return TRUE

/decl/vv_action/toggle_build_mode
	name = "Toggle Build Mode"
	section = VV_SECTION_MOB
	href_key = "build_mode"
	required_rights = R_BUILDMODE
	refreshes = TRUE

/decl/vv_action/toggle_build_mode/execute(client/user, mob/target, list/href_list)
	togglebuildmode(target)
	return TRUE

/decl/vv_action/make_ninja
	name = "Make Space Ninja"
	section = VV_SECTION_MOB
	href_key = "ninja"
	required_rights = R_SPAWN
	refreshes = TRUE

/decl/vv_action/make_ninja/execute(client/user, mob/target, list/href_list)
	user.cmd_admin_ninjafy(target)
	return TRUE

/decl/vv_action/make_skeleton
	name = "Make 2spooky"
	section = VV_SECTION_MOB
	listed_type = /mob
	href_key = "make_skeleton"
	required_rights = R_FUN
	target_types = list(/mob/living/carbon/human)
	refreshes = TRUE

/decl/vv_action/make_skeleton/execute(client/user, mob/living/carbon/human/target, list/href_list)
	target.makeSkeleton()
	return TRUE

/decl/vv_action/direct_control
	name = "Assume Direct Control"
	section = VV_SECTION_MOB
	href_key = "direct_control"

/decl/vv_action/direct_control/execute(client/user, mob/target, list/href_list)
	user.cmd_assume_direct_control(target)
	return TRUE

/decl/vv_action/drop_everything
	name = "Drop Everything"
	section = VV_SECTION_MOB
	href_key = "drop_everything"
	required_rights = R_DEBUG | R_ADMIN

/decl/vv_action/drop_everything/execute(client/user, mob/target, list/href_list)
	user.cmd_admin_drop_everything(target)
	return TRUE

/decl/vv_action/regenerate_icons
	name = "Regenerate Icons"
	section = VV_SECTION_MOB
	href_key = "regenerateicons"

/decl/vv_action/regenerate_icons/execute(client/user, mob/target, list/href_list)
	target.regenerate_icons()
	return TRUE

/decl/vv_action/add_language
	name = "Add Language"
	section = VV_SECTION_MOB
	href_key = "addlanguage"
	required_rights = R_SPAWN

/decl/vv_action/add_language/execute(client/user, mob/target, list/href_list)
	var/new_language = input(user, "Please choose a language to add.", "Language", null) as null | anything in GLOBL.all_languages
	if(!new_language)
		return FALSE
	if(GC_DESTROYED(target))
		to_chat(user, "Mob doesn't exist anymore.")
		return FALSE

	if(target.add_language(GLOBL.all_languages[new_language]))
		to_chat(user, "Added [new_language] to [target].")
	else
		to_chat(user, "Mob already knows that language.")
	return TRUE

/decl/vv_action/remove_language
	name = "Remove Language"
	section = VV_SECTION_MOB
	href_key = "remlanguage"
	required_rights = R_SPAWN

/decl/vv_action/remove_language/execute(client/user, mob/target, list/href_list)
	if(!length(target.languages))
		to_chat(user, "This mob knows no languages.")
		return FALSE

	var/decl/language/language = input(user, "Please choose a language to remove.", "Language", null) as null | anything in target.languages
	if(!language)
		return FALSE
	if(GC_DESTROYED(target))
		to_chat(user, "Mob doesn't exist anymore.")
		return FALSE

	if(target.remove_language(language.type))
		to_chat(user, "Removed [language] from [target].")
	else
		to_chat(user, "Mob doesn't know that language.")
	return TRUE

/decl/vv_action/fix_nano
	name = "Fix NanoUI"
	section = VV_SECTION_MOB
	href_key = "fix_nano"
	required_rights = R_DEBUG

/decl/vv_action/fix_nano/execute(client/user, mob/target, list/href_list)
	if(isnull(target.client))
		to_chat(user, "This can only be done on mobs with clients.")
		return FALSE

	global.PCnanoui.send_resources(target.client)
	to_chat(user, "Resource files sent.")
	to_chat(target, "Your NanoUI Resource files have been refreshed.")
	log_admin("[key_name(user)] resent the NanoUI resource files to [key_name(target)] ")
	return TRUE

/decl/vv_action/add_verb
	name = "Add Verb"
	section = VV_SECTION_MOB
	listed_type = /mob
	href_key = "addverb"
	required_rights = R_DEBUG
	target_types = list(/mob/living)

/decl/vv_action/add_verb/execute(client/user, mob/living/target, list/href_list)
	var/list/possible_verbs = list()
	possible_verbs.Add("Cancel") // One for the top...
	possible_verbs.Add(typesof(/mob/proc, /mob/verb, /mob/living/proc, /mob/living/verb))
	switch(target.type)
		if(/mob/living/carbon/human)
			possible_verbs.Add(typesof(/mob/living/carbon/proc, /mob/living/carbon/verb, /mob/living/carbon/human/verb, /mob/living/carbon/human/proc))
		if(/mob/living/silicon/robot)
			possible_verbs.Add(typesof(/mob/living/silicon/proc, /mob/living/silicon/robot/proc, /mob/living/silicon/robot/verb))
		if(/mob/living/silicon/ai)
			possible_verbs.Add(typesof(/mob/living/silicon/proc, /mob/living/silicon/ai/proc, /mob/living/silicon/ai/verb))
	possible_verbs.Remove(target.verbs)
	possible_verbs.Add("Cancel") // ...And one for the bottom

	var/new_verb = input(user, "Select a verb!", "Verbs", null) as anything in possible_verbs
	if(GC_DESTROYED(target))
		to_chat(user, "Mob doesn't exist anymore.")
		return FALSE
	if(isnull(new_verb) || new_verb == "Cancel")
		return FALSE

	target.verbs.Add(new_verb)
	return TRUE

/decl/vv_action/remove_verb
	name = "Remove Verb"
	section = VV_SECTION_MOB
	href_key = "remverb"
	required_rights = R_DEBUG

/decl/vv_action/remove_verb/execute(client/user, mob/target, list/href_list)
	var/old_verb = input(user, "Please choose a verb to remove.", "Verbs", null) as null | anything in target.verbs
	if(GC_DESTROYED(target))
		to_chat(user, "Mob doesn't exist anymore.")
		return FALSE
	if(isnull(old_verb))
		return FALSE

	target.verbs.Remove(old_verb)
	return TRUE