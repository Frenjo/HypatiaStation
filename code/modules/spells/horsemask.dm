/datum/action/spell/targeted/horsemask
	name = "Curse of the Horseman"
	button_icon_state = "horsemask"
	aim_cursor_state = "horsemask"
	desc = "This spell triggers a curse on a target, causing them to wield an unremovable horse head mask. They will speak like a horse! Any masks they are wearing will be disintegrated. This spell does not require robes."
	school = "transmutation"
	cooldown_time = 15 SECONDS
	clothes_req = FALSE
	invocation = "KN'A FTAGHU, PUCK 'BTHNK!"
	invocation_type = "shout"
	selection_type = "range"

	var/list/compatible_mobs = list(/mob/living/carbon/human, /mob/living/carbon/human/monkey)

/datum/action/spell/targeted/horsemask/cast(list/targets, mob/living/user)
	var/mob/living/carbon/victim = targets[1]

	if(!(victim.type in compatible_mobs))
		to_chat(user, SPAN_NOTICE("It'd be stupid to curse [victim] with a horse's head!"))
		return

	if(!(victim in oview(range, user)))// If they are not in view after selection.
		to_chat(user, SPAN_NOTICE("They are too far away!"))
		return

	var/obj/item/clothing/mask/horsehead/magic/magichead = new /obj/item/clothing/mask/horsehead/magic
	victim.visible_message(
		SPAN_DANGER("[victim]'s face  lights up in fire, and after the event a horse's head takes its place!"),
		SPAN_DANGER("Your face burns up, and shortly after the fire you realise you have the face of a horse!")
	)
	victim.equip_to_slot(magichead, SLOT_ID_WEAR_MASK)

	victim.flash_screen("e_flash")

//item used by the horsehead spell
/obj/item/clothing/mask/horsehead/magic
	//flags_inv = null	//so you can still see their face... no. How can you recognize someone when their face is completely different?
	voicechange = 1		//NEEEEIIGHH

/obj/item/clothing/mask/horsehead/magic/dropped(mob/user)
	can_remove = TRUE
	..()

/obj/item/clothing/mask/horsehead/magic/equipped(mob/user, slot)
	if(slot == SLOT_ID_WEAR_MASK)
		can_remove = FALSE //curses!
	..()