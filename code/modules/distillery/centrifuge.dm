// V. The centrifuge spins inserted food items. It is intended to squeeze out the reagents that are common food catalysts (enzymes currently)
/obj/machinery/distillery/centrifuge
	name = "centrifuge"
	desc = "It is a machine that spins produce."

	max_progress = CENTRIFUGE_MAX_PROGRESS

	var/enzymes = 0
	var/water = 0

/obj/machinery/distillery/centrifuge/attack_hand(mob/user)
	. = ..()
	while(enzymes >= 50)
		enzymes -= 50
		new /obj/item/reagent_holder/food/condiment/enzyme(loc)

// The item comes out unchanged, other than having had its enzymes taken out.
/obj/machinery/distillery/centrifuge/finish_item()
	var/transfer_enzymes = current_item.reagents.get_reagent_amount(/datum/reagent/enzyme)
	if(transfer_enzymes)
		enzymes += transfer_enzymes
		current_item.reagents.remove_reagent(/datum/reagent/enzyme, transfer_enzymes)
	output += current_item