//gets assignment from ID or ID inside PDA or PDA itself
//Useful when player do something with computers
/mob/living/carbon/human/proc/get_assignment(if_no_id = "No id", if_no_job = "No job")
	var/obj/item/pda/pda = id_store
	var/obj/item/card/id/id = id_store
	if(istype(pda))
		if(pda.id && istype(pda.id, /obj/item/card/id))
			. = pda.id.assignment
		else
			. = pda.ownjob
	else if(istype(id))
		. = id.assignment
	else
		return if_no_id
	if(!.)
		. = if_no_job
	return

//gets name from ID or ID inside PDA or PDA itself
//Useful when player do something with computers
/mob/living/carbon/human/proc/get_authentification_name(if_no_id = "Unknown")
	var/obj/item/pda/pda = id_store
	var/obj/item/card/id/id = id_store
	if(istype(pda))
		if(pda.id)
			. = pda.id.registered_name
		else
			. = pda.owner
	else if(istype(id))
		. = id.registered_name
	else
		return if_no_id
	return

//repurposed proc. Now it combines get_id_name() and get_face_name() to determine a mob's name variable. Made into a seperate proc as it'll be useful elsewhere
/mob/living/carbon/human/proc/get_visible_name()
	if(is_lesser_form()) // Hiding their faces doesn't make them any harder to recognise.
		return real_name
	if(wear_mask && HAS_INV_FLAGS(wear_mask, INV_FLAG_HIDE_FACE))	//Wearing a mask which hides our face, use id-name if possible
		return get_id_name("Unknown")
	if(head && HAS_INV_FLAGS(head, INV_FLAG_HIDE_FACE))
		return get_id_name("Unknown")		//Likewise for hats
	var/face_name = get_face_name()
	var/id_name = get_id_name("")
	if(id_name && (id_name != face_name))
		return "[face_name] (as [id_name])"
	return face_name

//Returns "Unknown" if facially disfigured and real_name if not. Useful for setting name when polyacided or when updating a human's name variable
/mob/living/carbon/human/proc/get_face_name()
	var/obj/item/organ/external/head/head = get_organ("head")
	if(!head || head.disfigured || (head.status & ORGAN_DESTROYED) || !real_name || (MUTATION_HUSK in mutations) || (MUTATION_SKELETON in mutations))	//disfigured. use id-name if possible
		return "Unknown"
	return real_name

//gets name from ID or PDA itself, ID inside PDA doesn't matter
//Useful when player is being seen by other mobs
/mob/living/carbon/human/proc/get_id_name(if_no_id = "Unknown")
	. = if_no_id
	if(istype(id_store, /obj/item/pda))
		var/obj/item/pda/P = id_store
		return P.owner
	if(isnotnull(id_store))
		var/obj/item/card/id/I = id_store.get_id()
		if(isnotnull(I))
			return I.registered_name

// Returns the name which security and medical HUDs look up this human's records under.
/mob/living/carbon/human/proc/get_record_name()
	if(isnull(id_store))
		return name
	if(istype(id_store, /obj/item/card/id))
		var/obj/item/card/id/card = id_store
		return card.registered_name
	if(istype(id_store, /obj/item/pda))
		var/obj/item/pda/pda = id_store
		return pda.owner
	return "wot"

//gets ID card object from special clothes slot or null.
/mob/living/carbon/human/proc/get_idcard()
	if(isnotnull(id_store))
		return id_store.get_id()

/mob/living/carbon/human/proc/get_visible_gender()
	if(wear_suit && HAS_INV_FLAGS(wear_suit, INV_FLAG_HIDE_JUMPSUIT) && ((head && HAS_INV_FLAGS(head, INV_FLAG_HIDE_MASK)) || wear_mask))
		return NEUTER
	return gender

// Whatever we wrote about ourselves describes the person that we used to be.
/mob/living/carbon/human/print_flavor_text()
	return isnull(original_name) ? ..() : null