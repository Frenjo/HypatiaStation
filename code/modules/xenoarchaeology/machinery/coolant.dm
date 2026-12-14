/datum/reagent/coolant
	name = "Coolant"
	id = "coolant"
	description = "Industrial cooling substance."
	reagent_state = REAGENT_LIQUID
	color = "#C8A5DC" // rgb: 200, 165, 220

/datum/chemical_reaction/coolant
	name = "Coolant"
	result = /datum/reagent/coolant
	required_reagents = alist(/datum/reagent/oxygen = 1, /datum/reagent/tungsten = 1, /datum/reagent/water = 1)
	result_amount = 3


/obj/structure/reagent_dispenser/coolanttank
	name = "coolant tank"
	desc = "A tank of industrial coolant"
	icon = 'icons/obj/objects.dmi'
	icon_state = "coolanttank"
	amount_per_transfer_from_this = 10

/obj/structure/reagent_dispenser/coolanttank/initialise()
	. = ..()
	reagents.add_reagent(/datum/reagent/coolant, 1000)

/obj/structure/reagent_dispenser/coolanttank/bullet_act(obj/projectile/Proj)
	if(istype(Proj, /obj/projectile/energy) || istype(Proj, /obj/projectile/bullet))
		if(!istype(Proj, /obj/projectile/energy/beam/laser/tag) && !istype(Proj, /obj/projectile/energy/beam/laser/practice))
			explode()

/obj/structure/reagent_dispenser/coolanttank/blob_act()
	explode()

/obj/structure/reagent_dispenser/coolanttank/ex_act()
	explode()

/obj/structure/reagent_dispenser/coolanttank/proc/explode()
	make_smoke(5, FALSE, loc)
	playsound(src, 'sound/effects/smoke.ogg', 50, 1, -3)

	var/datum/gas_mixture/env = src.loc.return_air()
	if(env)
		if(reagents.total_volume > 750)
			env.temperature = 0
		else if(reagents.total_volume > 500)
			env.temperature -= 100
		else
			env.temperature -= 50

	QDEL_IN(src, 1 SECOND)