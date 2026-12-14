///jar
/obj/item/reagent_holder/food/drinks/jar
	name = "empty jar"
	desc = "A jar. You're not sure what it's supposed to hold."
	icon_state = "jar"
	item_state = "beaker"

/obj/item/reagent_holder/food/drinks/jar/on_reagent_change()
	var/datum/reagent/master = reagents.get_master_reagent()
	if(isnull(master))
		name = "empty jar"
		desc = "A jar. You're not sure what it's supposed to hold."
		icon_state = "jar"
	else if(istype(master, /datum/reagent/toxin/slimejelly))
		name = "slime jam"
		desc = "A jar of slime jam. Delicious!"
		icon_state = "jar_metroid"
	else
		name = "jar of something"
		desc = "You can't really tell what this is."
		icon_state = "jar_what"