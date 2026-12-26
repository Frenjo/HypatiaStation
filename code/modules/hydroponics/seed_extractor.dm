/obj/machinery/seed_extractor
	name = "seed extractor"
	desc = "Extracts and bags seeds from produce."
	icon = 'icons/obj/flora/hydroponics.dmi'
	icon_state = "sextractor"
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/seed_extractor

/obj/machinery/seed_extractor/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/reagent_holder/food/snacks/grown) || istype(I, /obj/item/grown))
		var/obj/item/grown/F = I // Edible produce isn't a subtype of this, but it has all of the same vars.
		if(isnull(F.seed))
			to_chat(user, SPAN_WARNING("\The [F] doesn't have any seeds."))
			return TRUE
		user.drop_item()
		to_chat(user, SPAN_NOTICE("You extract some seeds from the [F.name]."))
		var/seed = F.seed
		for(var/i in 1 to rand(1, 4))
			var/obj/item/seeds/t_prod = new seed(loc)
			t_prod.species = F.species
			t_prod.lifespan = F.lifespan
			t_prod.endurance = F.endurance
			t_prod.maturation = F.maturation
			t_prod.production = F.production
			t_prod.yield = F.yield
			t_prod.potency = F.potency
		qdel(I)
		return TRUE

	if(istype(I, /obj/item/stack/tile/grass))
		var/obj/item/stack/tile/grass/S = I
		to_chat(user, SPAN_NOTICE("You extract some seeds from the [S.name]."))
		S.use(1)
		new /obj/item/seeds/grass(loc)
		return TRUE

	return ..()