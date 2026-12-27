/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA MASK>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
*/

/obj/item/clothing/mask/gas/voice/ninja
	name = "ninja mask"
	desc = "A close-fitting mask that acts both as an air filter and a post-modern fashion statement."
	icon_state = "s-ninja"
	item_state = "s-ninja_mask"

	siemens_coefficient = 0.2
	vchange = TRUE

	/// The typepaths of the vision modes, in the order that they're switched through.
	var/static/list/vision_types = list(
		/decl/ninja_vision/scouter,
		/decl/ninja_vision/night,
		/decl/ninja_vision/thermal,
		/decl/ninja_vision/meson
	)
	/// The vision mode which is currently turned on.
	var/decl/ninja_vision/vision = null

	/// The actions that the wearer currently has, see ninja_actions.dm.
	var/list/datum/action/ninja/actions = null

/obj/item/clothing/mask/gas/voice/ninja/New()
	. = ..()
	vision = GET_DECL_INSTANCE(vision_types[1])

/obj/item/clothing/mask/gas/voice/ninja/Destroy()
	remove_actions()
	vision = null
	return ..()

/obj/item/clothing/mask/gas/voice/ninja/get_examine_text()
	. = ..()
	. += SPAN_INFO("<em>[vision.name]</em> is active.")
	. += SPAN_INFO("Voice mimicking algorithm is <em>[is_mimicking() ? "active" : "inactive"]</em>.")

//=======//ACTIONS//=======//

/obj/item/clothing/mask/gas/voice/ninja/grant_actions(mob/living/carbon/wearer)
	remove_actions(wearer)
	if(!istype(wearer) || wearer.wear_mask != src)
		return

	actions = list(new /datum/action/ninja/voice(src), new /datum/action/ninja/vision(src))
	for_no_type_check(var/datum/action/ninja/action, actions)
		action.grant(wearer, FALSE)
	wearer.update_action_buttons()

/obj/item/clothing/mask/gas/voice/ninja/remove_actions(mob/living/wearer)
	QDEL_LIST(actions)
	actions = null

/datum/action/ninja/voice
	name = "Toggle Voice"
	button_icon_state = "voice"

/datum/action/ninja/voice/is_active()
	var/obj/item/clothing/mask/gas/voice/ninja/mask = target
	return mask.is_mimicking()

/datum/action/ninja/voice/trigger()
	. = ..()
	if(!.)
		return
	var/obj/item/clothing/mask/gas/voice/ninja/mask = target
	mask.toggle_voice(owner)

/datum/action/ninja/vision
	name = "Switch Vision"
	button_icon_state = "vision"

/datum/action/ninja/vision/get_button_name()
	var/obj/item/clothing/mask/gas/voice/ninja/mask = target
	return "[name] ([mask.vision.name])"

/datum/action/ninja/vision/trigger()
	. = ..()
	if(!.)
		return
	var/obj/item/clothing/mask/gas/voice/ninja/mask = target
	mask.switch_vision(owner)

//=======//VOICE//=======//

// Returns TRUE if the mask is currently giving its wearer somebody else's voice.
/obj/item/clothing/mask/gas/voice/ninja/proc/is_mimicking()
	return voice != initial(voice)

// Asks the wearer if they'd like a new voice, or to turn it off.
/obj/item/clothing/mask/gas/voice/ninja/proc/toggle_voice(mob/living/user)
	set waitfor = FALSE

	var/choice = alert(user, "Would you like to synthesize a new name or turn off the voice synthesizer?", null, "New Name", "Turn Off")
	if(loc != user) // Can't toggle voice when you're not wearing the mask.
		return

	if(choice == "New Name")
		voice = get_random_voice(user)
		to_chat(user, "You are now mimicking <B>[voice]</B>.")
	else
		to_chat(user, "The voice synthesizer is [is_mimicking() ? "now" : "already"] deactivated.")
		voice = initial(voice)
	for_no_type_check(var/datum/action/ninja/action, actions)
		action.update_button()

// Returns a random name for the mask to mimic.
/obj/item/clothing/mask/gas/voice/ninja/proc/get_random_voice(mob/living/user)
	switch(rand(1, 100))
		if(1 to 50) // High chance of a regular name.
			return "[prob(50) ? pick(GLOBL.first_names_female) : pick(GLOBL.first_names_male)] [pick(GLOBL.last_names)]"
		if(51 to 80) // Smaller chance of a clown name.
			return pick(GLOBL.clown_names)
		if(81 to 90) // Small chance of a wizard name.
			return "[pick(GLOBL.wizard_first)] [pick(GLOBL.wizard_second)]"
		else // Small chance of an existing crew name.
			var/list/names = list()
			for(var/mob/living/carbon/human/person in GLOBL.player_list)
				if(person.is_lesser_form())
					continue
				if(person != user && isnotnull(person.client) && person.real_name)
					names.Add(person.real_name)
			return length(names) ? pick(names) : "Cuban Pete"

// Distorts some of the words in a message, this is what whispers sound like while the mask isn't mimicking anybody.
/obj/item/clothing/mask/gas/voice/ninja/proc/garble_message(message)
	if(copytext(message, 1, 2) == "*")
		return message

	var/list/words = splittext(message, " ")
	var/list/unpicked = list()
	for(var/i in 1 to length(words))
		unpicked.Add(i)
	for(var/i in 1 to length(words) / 3)
		var/index = pick(unpicked)
		if(findtext(words[index], "*") || findtext(words[index], ";") || findtext(words[index], ":"))
			continue
		words[index] = ninjaspeak(words[index])
		unpicked.Remove(index)

	. = jointext(words, " ")
	. = replacetext(., "o", "¤")
	. = replacetext(., "p", "þ")
	. = replacetext(., "l", "£")
	. = replacetext(., "s", "§")
	. = replacetext(., "u", "µ")
	. = replacetext(., "b", "ß")

//=======//VISION MODES//=======//

// Switches to the next vision mode.
/obj/item/clothing/mask/gas/voice/ninja/proc/switch_vision(mob/living/user)
	var/index = vision_types.Find(vision.type) % length(vision_types) + 1
	vision = GET_DECL_INSTANCE(vision_types[index])
	to_chat(user, "Switching mode to <B>[vision.name]</B>.")

/*
 * Each vision mode has a pair of glasses that the mask acts like, these are used by the wearer's Life().
 * They're shared between every mask as nothing on them changes.
 */
/decl/ninja_vision
	var/name
	/// The glasses that the mask acts like, the typepath is replaced by an instance when this is created.
	var/obj/item/clothing/glasses/glasses = null

/decl/ninja_vision/New()
	. = ..()
	if(ispath(glasses))
		glasses = new glasses()

/decl/ninja_vision/scouter
	name = "Scouter"
	glasses = /obj/item/clothing/glasses/hud/ninja

/decl/ninja_vision/night
	name = "Night Vision"
	glasses = /obj/item/clothing/glasses/night

/decl/ninja_vision/thermal
	name = "Thermal Scanner"
	glasses = /obj/item/clothing/glasses/thermal

/decl/ninja_vision/meson
	name = "Meson Scanner"
	glasses = /obj/item/clothing/glasses/meson