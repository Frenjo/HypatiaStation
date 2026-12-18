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

	vchange = 1
	siemens_coefficient = 0.2

	var/datum/ninja_vision/ninja_vision
	var/list/datum/ninja_vision/ninja_visions

	/// The actions that the wearer currently has, see ninja_actions.dm.
	var/list/datum/action/ninja/actions = null

/obj/item/clothing/mask/gas/voice/ninja/New()
	. = ..()
	ninja_visions = list(new /datum/ninja_vision/scouter(), new /datum/ninja_vision/nvg(), new /datum/ninja_vision/thermal(), new /datum/ninja_vision/meson())
	ninja_vision = ninja_visions[1]

/obj/item/clothing/mask/gas/voice/ninja/Destroy()
	remove_actions()
	return ..()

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
	return "[name] ([mask.ninja_vision.mode])"

/datum/action/ninja/vision/trigger()
	. = ..()
	if(!.)
		return
	var/obj/item/clothing/mask/gas/voice/ninja/mask = target
	mask.switch_vision(owner)

//=======//VOICE AND VISION//=======//

/obj/item/clothing/mask/gas/voice/ninja/proc/toggle_voice(mob/living/U)
	set waitfor = FALSE

	var/vchange = (alert("Would you like to synthesize a new name or turn off the voice synthesizer?",,"New Name","Turn Off"))
	if(loc != U) // Can't toggle voice when you're not wearing the mask.
		return
	if(vchange=="New Name")
		var/chance = rand(1,100)
		switch(chance)
			if(1 to 50)//High chance of a regular name.
				voice = "[rand(0, 1) == 1 ? pick(GLOBL.first_names_female) : pick(GLOBL.first_names_male)] [pick(GLOBL.last_names)]"
			if(51 to 80)//Smaller chance of a clown name.
				voice = "[pick(GLOBL.clown_names)]"
			if(81 to 90)//Small chance of a wizard name.
				voice = "[pick(GLOBL.wizard_first)] [pick(GLOBL.wizard_second)]"
			if(91 to 100)//Small chance of an existing crew name.
				var/list/names = list()
				for(var/mob/living/carbon/human/M in GLOBL.player_list)
					if(M==U||!M.client||!M.real_name)	continue
					names.Add(M.real_name)
				voice = !length(names) ? "Cuban Pete" : pick(names)
		to_chat(U, "You are now mimicking <B>[voice]</B>.")
	else
		to_chat(U, "The voice synthesizer is [voice != "Unknown" ? "now" : "already"] deactivated.")
		voice = "Unknown"

// Switches to the next vision mode.
/obj/item/clothing/mask/gas/voice/ninja/proc/switch_vision(mob/living/user)
	var/index = ninja_visions.Find(ninja_vision) + 1
	if(index > length(ninja_visions))
		index = 1
	ninja_vision = ninja_visions[index]
	to_chat(user, "Switching mode to <B>[ninja_vision.mode]</B>.")

/obj/item/clothing/mask/gas/voice/ninja/get_examine_text()
	. = ..()
	. += SPAN_INFO("<em>[ninja_vision.mode]</em> is active.")
	. += SPAN_INFO("Voice mimicking algorithm is <em>[!vchange ? "inactive" : "active"]</em>.")

//=======//VISION MODES//=======//

/datum/ninja_vision
	var/mode
	var/obj/item/clothing/glasses/glasses

/datum/ninja_vision/scouter
	mode = "Scouter"
	glasses = new /obj/item/clothing/glasses/hud/ninja()

/datum/ninja_vision/nvg
	mode = "Night Vision"
	glasses = new /obj/item/clothing/glasses/night()

/datum/ninja_vision/thermal
	mode = "Thermal Scanner"
	glasses = new /obj/item/clothing/glasses/thermal()

/datum/ninja_vision/meson
	mode = "Meson Scanner"
	glasses = new /obj/item/clothing/glasses/meson()