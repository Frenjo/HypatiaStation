/*
 * Space Wizard
 */
/decl/hierarchy/outfit/wizard
	name = "Space Wizard"

	uniform = /obj/item/clothing/under/lightpurple
	suit = /obj/item/clothing/suit/wizrobe
	back = /obj/item/backpack

	head = /obj/item/clothing/head/wizard
	shoes = /obj/item/clothing/shoes/sandal

	l_ear = /obj/item/radio/headset

	r_pocket = /obj/item/teleportation_scroll

	r_hand = /obj/item/spellbook
	l_hand = /obj/item/staff

	backpack_contents = list(
		/obj/item/box = 1
	)

/decl/hierarchy/outfit/wizard/pre_equip(mob/living/carbon/human/user)
	. = ..()
	switch(user.backbag)
		if(2)
			back = /obj/item/backpack
		if(3)
			back = /obj/item/satchel/norm
		if(4)
			back = /obj/item/satchel

/*
 * Blue
 */
/decl/hierarchy/outfit/wizard/blue
	name = "Blue Wizard"

	suit = /obj/item/clothing/suit/wizrobe

	head = /obj/item/clothing/head/wizard

/*
 * Red
 */
/decl/hierarchy/outfit/wizard/red
	name = "Red Wizard"

	suit = /obj/item/clothing/suit/wizrobe/red

	head = /obj/item/clothing/head/wizard/red

/*
 * Marisa
 */
/decl/hierarchy/outfit/wizard/marisa
	name = "Marisa Wizard"

	suit = /obj/item/clothing/suit/wizrobe/marisa

	head = /obj/item/clothing/head/wizard/marisa
	shoes = /obj/item/clothing/shoes/sandal/marisa