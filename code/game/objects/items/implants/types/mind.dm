// Mindshield
/obj/item/implant/mindshield
	name = "mindshield implant"
	desc = "Protects you from brainwashing."
	matter_amounts = /datum/design/implant/mindshield::materials
	origin_tech = /datum/design/implant/mindshield::req_tech

/obj/item/implant/mindshield/get_data()
	. = {"
<b>Implant Specifications:</b><BR>
<b>Name:</b> NanoTrasen Employee Management Implant<BR>
<b>Life:</b> Ten years.<BR>
<b>Important Notes:</b> Personnel injected with this device are protected from brainwashing.<BR>
<HR>
<b>Implant Details:</b><BR>
<b>Function:</b> Contains a small pod of nanobots that manipulate the host's mental functions.<BR>
<b>Special Features:</b> Will prevent most forms of brainwashing.<BR>
<b>Integrity:</b> Implant will last so long as the nanobots are inside the bloodstream."}

/obj/item/implant/mindshield/implanted(mob/M)
	if(!M.is_person())
		return FALSE
	var/mob/living/carbon/human/H = M
	if(H.mind.has_special_role(/decl/special_role/revolutionary/head))
		H.visible_message("[H] seems to resist the implant!", "You feel the corporate tendrils of NanoTrasen try to invade your mind!")
		return FALSE
	return TRUE

// Case
/obj/item/implantcase/mindshield
	name = "glass case - 'mindshield'"
	desc = "A case containing a mindshield implant."
	icon = 'icons/obj/items.dmi'
	icon_state = "implantcase-r"

	imp_type = /obj/item/implant/mindshield

// Implanter
/obj/item/implanter/mindshield
	name = "implanter (mindshield)"

	imp_type = /obj/item/implant/mindshield

// Loyalty
/obj/item/implant/loyalty
	name = "loyalty implant"
	desc = "Makes you loyal or such."
	matter_amounts = /datum/design/implant/loyal::materials
	origin_tech = /datum/design/implant/loyal::req_tech

/obj/item/implant/loyalty/get_data()
	. = {"
<b>Implant Specifications:</b><BR>
<b>Name:</b> NanoTrasen Employee Management Implant<BR>
<b>Life:</b> Ten years.<BR>
<b>Important Notes:</b> Personnel injected with this device tend to be much more loyal to the company.<BR>
<HR>
<b>Implant Details:</b><BR>
<b>Function:</b> Contains a small pod of nanobots that manipulate the host's mental functions.<BR>
<b>Special Features:</b> Will prevent and cure most forms of brainwashing.<BR>
<b>Integrity:</b> Implant will last so long as the nanobots are inside the bloodstream."}

/obj/item/implant/loyalty/implanted(mob/M)
	if(!M.is_person())
		return FALSE
	var/mob/living/carbon/human/H = M
	if(H.mind.has_special_role(/decl/special_role/revolutionary/head))
		H.visible_message("[H] seems to resist the implant!", "You feel the corporate tendrils of NanoTrasen try to invade your mind!")
		return FALSE
	else if(H.mind.has_special_role(/decl/special_role/revolutionary))
		var/decl/special_role/revolutionary/rev_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		rev_role.deconvert(H.mind)
	to_chat(H, SPAN_INFO("You feel a surge of loyalty towards NanoTrasen."))
	return TRUE

// Case
/obj/item/implantcase/loyalty
	name = "glass case - 'loyalty'"
	desc = "A case containing a loyalty implant."
	icon = 'icons/obj/items.dmi'
	icon_state = "implantcase-r"

	imp_type = /obj/item/implant/loyalty

// Implanter
/obj/item/implanter/loyalty
	name = "implanter (loyalty)"

	imp_type = /obj/item/implant/loyalty