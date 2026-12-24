#define MALFUNCTION_TEMPORARY 1
#define MALFUNCTION_PERMANENT 2

/obj/item/implant
	name = "implant"
	icon = 'icons/obj/items/devices/device.dmi'
	icon_state = "implant"

	item_color = "b"

	var/implanted = null
	var/mob/imp_in = null
	var/obj/item/organ/external/part = null

	var/allow_reagents = 0
	var/malfunction = 0

	var/is_legal = TRUE

/obj/item/implant/proc/trigger(emote, mob/source)
	return

/obj/item/implant/proc/activate()
	return

// What does the implant do upon injection?
// return FALSE if the implant fails (ex. Revhead and loyalty implant.)
// return TRUE if the implant succeeds (ex. Nonrevhead and loyalty implant.)
/obj/item/implant/proc/implanted(mob/source)
	return TRUE

/obj/item/implant/proc/get_data()
	return "No information available"

/obj/item/implant/proc/hear(message, mob/source)
	return

/obj/item/implant/proc/meltdown()	//breaks it down, making implant unrecongizible
	to_chat(imp_in, SPAN_WARNING("You feel something melting inside [part ? "your [part.display_name]" : "you"]!"))
	if(part)
		part.take_damage(burn = 15, used_weapon = "Electronics meltdown")
	else
		var/mob/living/M = imp_in
		M.apply_damage(15, BURN)
	name = "melted implant"
	desc = "Charred circuit in melted plastic case. Wonder what that used to be..."
	icon_state = "implant_melted"
	malfunction = MALFUNCTION_PERMANENT

// Moves us along with somebody who's getting a new body, such as when they turn into a monkey.
/obj/item/implant/proc/move_to_body(mob/living/carbon/new_body)
	part?.implants.Remove(src)
	part = null
	imp_in = new_body
	implanted = new_body
	forceMove(new_body)

	if(ishuman(new_body)) // Surgery can only find us if we're inside of a limb.
		var/mob/living/carbon/human/human_body = new_body
		part = human_body.get_organ("chest")
		part.implants.Add(src)

/obj/item/implant/New()
	. = ..()
	GLOBL.implants_list.Add(src)

/obj/item/implant/Destroy()
	GLOBL.implants_list.Remove(src)
	part?.implants.Remove(src)
	return ..()