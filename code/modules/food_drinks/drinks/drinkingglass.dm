/obj/item/reagent_holder/food/drinks/drinkingglass
	name = "glass"
	desc = "Your standard drinking glass."
	icon_state = "glass_empty"
	amount_per_transfer_from_this = 10
	volume = 50

/obj/item/reagent_holder/food/drinks/drinkingglass/on_reagent_change()
	var/datum/reagent/master = reagents.get_master_reagent()
	if(isnull(master))
		icon_state = "glass_empty"
		name = "drinking glass"
		desc = "Your standard drinking glass."
	else if(master.glass_icon_state)
		name = master.glass_name
		desc = master.glass_desc
		icon_state = master.glass_icon_state
	else
		name = "glass of ..what?"
		desc = "You can't really tell what this is."
		icon_state = "glass_brown"

// for /obj/machinery/vending/sovietsoda
/obj/item/reagent_holder/food/drinks/drinkingglass/soda
	starting_reagents = alist(/datum/reagent/drink/cold/sodawater = 50)

/obj/item/reagent_holder/food/drinks/drinkingglass/soda/initialise()
	. = ..()
	on_reagent_change()

/obj/item/reagent_holder/food/drinks/drinkingglass/cola
	starting_reagents = alist(/datum/reagent/drink/cold/space_cola = 50)

/obj/item/reagent_holder/food/drinks/drinkingglass/cola/initialise()
	. = ..()
	on_reagent_change()