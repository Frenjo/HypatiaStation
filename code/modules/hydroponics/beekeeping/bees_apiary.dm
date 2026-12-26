//http://www.youtube.com/watch?v=-1GadTfGFvU
//i could have done these as just an ordinary plant, but fuck it - there would have been too much snowflake code

/obj/machinery/apiary
	name = "apiary tray"
	icon = 'icons/obj/flora/hydroponics.dmi'
	icon_state = "hydrotray3"
	density = TRUE
	anchored = TRUE
	var/nutrilevel = 0
	var/yieldmod = 1
	var/mut = 1
	var/toxic = 0
	var/dead = 0
	var/health = -1
	var/maxhealth = 100
	var/lastcycle = 0
	var/cycledelay = 100
	var/harvestable_honey = 0
	var/beezeez = 0
	var/swarming = 0

	var/bees_in_hive = 0
	var/list/owned_bee_swarms = list()
	var/hydrotray_type = /obj/machinery/hydroponics

//overwrite this after it's created if the apiary needs a custom machinery sprite
/obj/machinery/apiary/New()
	..()
	add_overlay(image('icons/obj/apiary_bees_etc.dmi', icon_state = "apiary"))

/obj/machinery/apiary/bullet_act(var/obj/projectile/Proj) //Works with the Somatoray to modify plant variables.
	if(istype(Proj ,/obj/projectile/energy/floramut))
		mut++
	else if(istype(Proj ,/obj/projectile/energy/florayield))
		if(!yieldmod)
			yieldmod += 1
			//to_world("Yield increased by 1, from 0, to a total of [myseed.yield]")
		else if (prob(1/(yieldmod * yieldmod) *100))//This formula gives you diminishing returns based on yield. 100% with 1 yield, decreasing to 25%, 11%, 6, 4, 2...
			yieldmod += 1
			//to_world("Yield increased by 1, to a total of [myseed.yield]")
	else
		..()
		return

/obj/machinery/apiary/attack_tool(obj/item/tool, mob/user)
	if(istype(tool, /obj/item/minihoe))
		if(health > 0)
			to_chat(user, SPAN_DANGER("You begin to dislodge the apiary from the tray, the bees don't like that."))
			angry_swarm(user)
		else
			to_chat(user, SPAN_INFO("You begin to dislodge the dead apiary from the tray."))
		if(do_after(user, 5 SECONDS) && !GC_DESTROYED(src))
			new hydrotray_type(loc)
			new /obj/item/apiary(loc)
			to_chat(user, SPAN_WARNING("You dislodge the apiary from the tray."))
			qdel(src)
		return TRUE

	return ..()

/obj/machinery/apiary/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/queen_bee))
		if(health > 0)
			to_chat(user, SPAN_WARNING("There is already a queen in \the [src]."))
			return TRUE
		health = 10
		nutrilevel += 10
		user.drop_item()
		qdel(I)
		to_chat(user, SPAN_INFO("You carefully insert the queen into \the [src], she gets busy making a hive."))
		bees_in_hive = 0
		return TRUE

	if(istype(I, /obj/item/beezeez))
		beezeez += 100
		nutrilevel += 10
		user.drop_item()
		if(health > 0)
			to_chat(user, SPAN_INFO("You insert \the [I] into \the [src]. A relaxed humming appears to pick up."))
		else
			to_chat(user, SPAN_INFO("You insert \the [I] into \the [src]. Now it just needs some bees."))
		qdel(I)
		return TRUE

	if(istype(I, /obj/item/bee_net))
		var/obj/item/bee_net/N = I
		if(N.caught_bees > 0)
			to_chat(user, SPAN_INFO("You empty the bees into the apiary."))
			bees_in_hive += N.caught_bees
			N.caught_bees = 0
		else
			to_chat(user, SPAN_WARNING("There are no more bees in the net."))
		return TRUE

	if(istype(I, /obj/item/reagent_holder/glass))
		if(harvestable_honey <= 0)
			to_chat(user, SPAN_WARNING("There is no honey left to harvest."))
			return TRUE
		if(health > 0)
			to_chat(user, SPAN_WARNING("You begin to harvest the honey. The bees don't seem to like it."))
			angry_swarm(user)
		else
			to_chat(user, SPAN_INFO("You begin to harvest the honey."))
		if(do_after(user, 5 SECONDS))
			I.reagents.add_reagent(/datum/reagent/honey, harvestable_honey)
			harvestable_honey = 0
			to_chat(user, SPAN_INFO("You successfully harvest the honey."))
		return TRUE

	angry_swarm(user)
	return ..()

/obj/machinery/apiary/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group || height == 0)
		return TRUE

	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_TABLE))
		return TRUE
	else
		return FALSE

/obj/machinery/apiary/process()

	if(swarming > 0)
		swarming -= 1
		if(swarming <= 0)
			for(var/mob/living/simple/bee/B in src.loc)
				bees_in_hive += B.strength
				qdel(B)
	else if(bees_in_hive < 10)
		for(var/mob/living/simple/bee/B in src.loc)
			bees_in_hive += B.strength
			qdel(B)

	if(world.time > (lastcycle + cycledelay))
		lastcycle = world.time
		if(health < 0)
			return

		//magical bee formula
		if(beezeez > 0)
			beezeez -= 1

			nutrilevel += 2
			health += 1
			toxic = max(0, toxic - 1)

		//handle nutrients
		nutrilevel -= bees_in_hive / 10 + length(owned_bee_swarms) / 5
		if(nutrilevel > 0)
			bees_in_hive += 1 * yieldmod
			if(health < maxhealth)
				health++
		else
			//nutrilevel is less than 1, so we're effectively subtracting here
			health += max(nutrilevel - 1, round(-health / 2))
			bees_in_hive += max(nutrilevel - 1, round(-bees_in_hive / 2))
			if(length(owned_bee_swarms))
				var/mob/living/simple/bee/B = pick(owned_bee_swarms)
				B.target_turf = GET_TURF(src)

		//clear out some toxins
		if(toxic > 0)
			toxic -= 1
			health -= 1

		if(health <= 0)
			return

		//make a bit of honey
		if(harvestable_honey < 50)
			harvestable_honey += 0.5

		//make some new bees
		if(bees_in_hive >= 10 && prob(bees_in_hive * 10))
			var/mob/living/simple/bee/B = new /mob/living/simple/bee(GET_TURF(src), src)
			owned_bee_swarms.Add(B)
			B.mut = mut
			B.toxic = toxic
			bees_in_hive -= 1

		//find some plants, harvest
		for(var/obj/machinery/hydroponics/H in view(7, src))
			if(H.planted && !H.dead && H.myseed && prob(length(owned_bee_swarms) * 10))
				src.nutrilevel++
				H.nutrilevel++
				if(mut < H.mutmod - 1)
					mut = H.mutmod - 1
				else if(mut > H.mutmod - 1)
					H.mutmod = mut

				//flowers give us pollen (nutrients)
/* - All plants should be giving nutrients to the hive.
				if(H.myseed.type == /obj/item/seeds/harebell || H.myseed.type == /obj/item/seeds/sunflower)
					src.nutrilevel++
					H.nutrilevel++
*/
				//have a few beneficial effects on nearby plants
				if(prob(10))
					H.lastcycle -= 5
				if(prob(10))
					H.myseed.lifespan = max(initial(H.myseed.lifespan) * 1.5, H.myseed.lifespan + 1)
				if(prob(10))
					H.myseed.endurance = max(initial(H.myseed.endurance) * 1.5, H.myseed.endurance + 1)
				if(H.toxic && prob(10))
					H.toxic = min(0, H.toxic - 1)
					toxic++

/obj/machinery/apiary/proc/die()
	if(length(owned_bee_swarms))
		var/mob/living/simple/bee/B = pick(owned_bee_swarms)
		B.target_turf = GET_TURF(src)
		B.strength -= 1
		if(B.strength <= 0)
			qdel(B)
		else if(B.strength <= 5)
			B.icon_state = "bees[B.strength]"
	bees_in_hive = 0
	health = 0

/obj/machinery/apiary/proc/angry_swarm(var/mob/M)
	for(var/mob/living/simple/bee/B in owned_bee_swarms)
		B.feral = 25
		B.target_mob = M

	swarming = 25

	while(bees_in_hive > 0)
		var/spawn_strength = bees_in_hive
		if(bees_in_hive >= 5)
			spawn_strength = 6

		var/mob/living/simple/bee/B = new /mob/living/simple/bee(GET_TURF(src), src)
		B.target_mob = M
		B.strength = spawn_strength
		B.feral = 25
		B.mut = mut
		B.toxic = toxic
		bees_in_hive -= spawn_strength

/obj/machinery/apiary/verb/harvest_honeycomb()
	set category = null
	set name = "Harvest Honeycomb"
	set src in oview(1)

	while(health > 15)
		health -= 15
		var/obj/item/reagent_holder/food/snacks/honeycomb/H = new(src.loc)
		if(toxic > 0)
			H.reagents.add_reagent(/datum/reagent/toxin, toxic)

	to_chat(usr, SPAN_WARNING("You harvest the honeycomb from the hive. There is a wild buzzing!"))
	angry_swarm(usr)