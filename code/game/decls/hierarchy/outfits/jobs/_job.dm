/*
 * Base Job Outfit
 */
/decl/hierarchy/outfit/job
	name = "Default Job Gear"

	uniform = /obj/item/clothing/under/color/grey

	shoes = /obj/item/clothing/shoes/black

	l_ear = /obj/item/radio/headset

	id_slot = SLOT_ID_ID_STORE
	id_type = /obj/item/card/id
	pda_slot = SLOT_ID_BELT
	pda_type = /obj/item/pda

	var/backpack = /obj/item/backpack
	var/satchel_one = /obj/item/satchel/norm
	var/satchel_two = /obj/item/satchel

/decl/hierarchy/outfit/job/pre_equip(mob/living/carbon/human/user)
	. = ..()
	if(isnull(back))
		switch(user.backbag)
			if(2)
				back = backpack
			if(3)
				back = satchel_one
			if(4)
				back = satchel_two