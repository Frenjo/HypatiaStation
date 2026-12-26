#define HYDRO_SPEED_MULTIPLIER 0.25

/obj/machinery/hydroponics
	name = "hydroponics tray"
	icon = 'icons/obj/flora/hydroponics.dmi'
	icon_state = "hydrotray3"
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/hydroponics

	var/waterlevel = 100 // The amount of water in the tray (max 100)
	var/nutrilevel = 10 // The amount of nutrient in the tray (max 10)
	var/pestlevel = 0 // The amount of pests in the tray (max 10)
	var/weedlevel = 0 // The amount of weeds in the tray (max 10)
	var/yieldmod = 1 //Modifier to yield
	var/mutmod = 1 //Modifier to mutation chance
	var/toxic = 0 // Toxicity in the tray?
	var/age = 0 // Current age
	var/dead = 0 // Is it dead?
	var/health = 0 // Its health.
	var/lastproduce = 0 // Last time it was harvested
	var/lastcycle = 0 //Used for timing of cycles.
	var/cycledelay = 200 // About 10 seconds / cycle
	var/planted = 0 // Is it occupied?
	var/harvest = 0 //Ready to harvest?
	var/obj/item/seeds/myseed = null // The currently planted seed

// Newly built ones need to be filled up first.
/obj/machinery/hydroponics/take_frame_parts(atom/frame, keep_inside = TRUE)
	. = ..()
	waterlevel = 0
	nutrilevel = 0

/obj/machinery/hydroponics/can_dismantle(mob/user)
	if(planted)
		to_chat(user, SPAN_WARNING("\The [src] needs to be cleared first."))
		return FALSE
	return ..()

/obj/machinery/hydroponics/bullet_act(obj/projectile/Proj) //Works with the Somatoray to modify plant variables.
	if(istype(Proj, /obj/projectile/energy/floramut))
		if(planted)
			mutate()
	else if(istype(Proj, /obj/projectile/energy/florayield))
		if(planted && myseed.yield == 0)//Oh god don't divide by zero you'll doom us all.
			myseed.yield += 1
			//to_world("Yield increased by 1, from 0, to a total of [myseed.yield]")
		else if(planted && prob(1 / (myseed.yield * myseed.yield) * 100))//This formula gives you diminishing returns based on yield. 100% with 1 yield, decreasing to 25%, 11%, 6, 4, 2...
			myseed.yield += 1
			//to_world("Yield increased by 1, to a total of [myseed.yield]")
	else
		..()
		return

/obj/machinery/hydroponics/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group || height == 0)
		return TRUE

	if(istype(mover) && HAS_PASS_FLAGS(mover, PASS_FLAG_TABLE))
		return TRUE
	else
		return FALSE

/obj/machinery/hydroponics/process()
	if(myseed && myseed.loc != src)
		myseed.forceMove(src)

	if(world.time > (lastcycle + cycledelay))
		lastcycle = world.time
		if(planted && !dead)
			// Advance age
			age += 1 * HYDRO_SPEED_MULTIPLIER

//Nutrients//////////////////////////////////////////////////////////////
			// Nutrients deplete slowly
			if(nutrilevel > 0)
				if(prob(50))
					nutrilevel -= 1 * HYDRO_SPEED_MULTIPLIER

			// Lack of nutrients hurts non-weeds
			if(nutrilevel <= 0 && myseed.plant_type != 1)
				health -= rand(1, 3) * HYDRO_SPEED_MULTIPLIER

//Water//////////////////////////////////////////////////////////////////
			// Drink random amount of water
			waterlevel = max(waterlevel - rand(1,6) * HYDRO_SPEED_MULTIPLIER, 0)

			// If the plant is dry, it loses health pretty fast, unless mushroom
			if(waterlevel <= 10 && myseed.plant_type != 2)
				health -= rand(0, 1) * HYDRO_SPEED_MULTIPLIER
				if(waterlevel <= 0)
					health -= rand(0, 2) * HYDRO_SPEED_MULTIPLIER

			// Sufficient water level and nutrient level = plant healthy
			else if(waterlevel > 10 && nutrilevel > 0)
				health += rand(1, 2) * HYDRO_SPEED_MULTIPLIER
				if(prob(5))  //5 percent chance the weed population will increase
					weedlevel += 1 * HYDRO_SPEED_MULTIPLIER
//Toxins/////////////////////////////////////////////////////////////////

			// Too much toxins cause harm, but when the plant drinks the contaiminated water, the toxins disappear slowly
			if(toxic >= 40 && toxic < 80)
				health -= 1 * HYDRO_SPEED_MULTIPLIER
				toxic -= rand(1, 10) * HYDRO_SPEED_MULTIPLIER
			else if(toxic >= 80) // I don't think it ever gets here tbh unless above is commented out
				health -= 3 * HYDRO_SPEED_MULTIPLIER
				toxic -= rand(1, 10) * HYDRO_SPEED_MULTIPLIER
			else if(toxic < 0) // Make sure it won't go overoboard
				toxic = 0

//Pests & Weeds//////////////////////////////////////////////////////////

			// Too many pests cause the plant to be sick
			if(pestlevel > 10) // Make sure it won't go overoboard
				pestlevel = 10

			else if(pestlevel >= 5)
				health -= 1 * HYDRO_SPEED_MULTIPLIER

			// If it's a weed, it doesn't stunt the growth
			if(weedlevel >= 5 && myseed.plant_type != 1)
				health -= 1 * HYDRO_SPEED_MULTIPLIER


//Health & Age///////////////////////////////////////////////////////////
			// Don't go overboard with the health
			if(health > myseed.endurance)
				health = myseed.endurance

			// Plant dies if health <= 0
			else if(health <= 0)
				dead = 1
				harvest = 0
				weedlevel += 1 * HYDRO_SPEED_MULTIPLIER // Weeds flourish
				pestlevel = 0 // Pests die

			// If the plant is too old, lose health fast
			if(age > myseed.lifespan)
				health -= rand(1, 5) * HYDRO_SPEED_MULTIPLIER

			// Harvest code
			if(age > myseed.production && (age - lastproduce) > myseed.production && (!harvest && !dead))
				for(var/i = 0; i < mutmod; i++)
					if(prob(85))
						mutate()
					else if(prob(30))
						hardmutate()
					else if(prob(5))
						mutatespecie()

				if(yieldmod > 0 && myseed.yield != -1) // Unharvestable shouldn't be harvested
					harvest = 1
				else
					lastproduce = age
			if(prob(5))  // On each tick, there's a 5 percent chance the pest population will increase
				pestlevel += 1 * HYDRO_SPEED_MULTIPLIER
		else
			if(waterlevel > 10 && nutrilevel > 0 && prob(10))  // If there's no plant, the percentage chance is 10%
				weedlevel += 1 * HYDRO_SPEED_MULTIPLIER
				if(weedlevel > 10)
					weedlevel = 10

		// Weeeeeeeeeeeeeeedddssss

		if (weedlevel >= 10 && prob(50)) // At this point the plant is kind of fucked. Weeds can overtake the plant spot.
			if(planted)
				if(myseed.plant_type == 0) // If a normal plant
					weedinvasion()
			else
				weedinvasion() // Weed invasion into empty tray
		updateicon()
	return

/obj/machinery/hydroponics/proc/updateicon()
	//Refreshes the icon and sets the luminosity
	cut_overlays()
	if(planted)
		if(dead)
			add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "[myseed.species]-dead"))
		else if(harvest)
			if(myseed.plant_type == 2) // Shrooms don't have a -harvest graphic
				add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "[myseed.species]-grow[myseed.growthstages]"))
			else
				add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "[myseed.species]-harvest"))
		else if(age < myseed.maturation)
			var/t_growthstate = ((age / myseed.maturation) * myseed.growthstages) // Make sure it won't crap out due to HERPDERP 6 stages only
			add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "[myseed.species]-grow[round(t_growthstate)]"))
			lastproduce = age //Cheating by putting this here, it means that it isn't instantly ready to harvest
		else
			add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "[myseed.species]-grow[myseed.growthstages]")) // Same

		if(waterlevel <= 10)
			add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "over_lowwater3"))
		if(nutrilevel <= 2)
			add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "over_lownutri3"))
		if(health <= (myseed.endurance / 2))
			add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "over_lowhealth3"))
		if(weedlevel >= 5 || pestlevel >= 5 || toxic >= 40)
			add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "over_alert3"))
		if(harvest)
			add_overlay(mutable_appearance('icons/obj/flora/hydroponics.dmi', "over_harvest3"))

	update_glow()

// Lights this up if there are glowshrooms growing in it.
/obj/machinery/hydroponics/proc/update_glow()
	set_light(istype(myseed, /obj/item/seeds/glowshroom) ? round(myseed.potency / 10) : 0)

/obj/machinery/hydroponics/proc/weedinvasion() // If a weed growth is sufficient, this happens.
	dead = 0
	if(myseed) // In case there's nothing in the tray beforehand
		qdel(myseed)
	switch(rand(1,18))		// randomly pick predominative weed
		if(16 to 18)
			myseed = new /obj/item/seeds/reishi
		if(14 to 15)
			myseed = new /obj/item/seeds/nettle
		if(12 to 13)
			myseed = new /obj/item/seeds/harebell
		if(10 to 11)
			myseed = new /obj/item/seeds/amanita
		if(8 to 9)
			myseed = new /obj/item/seeds/chanterelle
		if(6 to 7) // implementation for tower caps still kinda missing ~ Not Anymore! -Cheridan
			myseed = new /obj/item/seeds/towercap
		if(4 to 5)
			myseed = new /obj/item/seeds/plumphelmet
		else
			myseed = new /obj/item/seeds/weeds
	planted = 1
	age = 0
	health = myseed.endurance
	lastcycle = world.time
	harvest = 0
	weedlevel = 0 // Reset
	pestlevel = 0 // Reset
	updateicon()
	visible_message(SPAN_INFO("[src] has been overtaken by [myseed.plantname]."))

	return

/obj/machinery/hydroponics/proc/mutate() // Mutates the current seed
	myseed.lifespan += rand(-2, 2)
	if(myseed.lifespan < 10)
		myseed.lifespan = 10
	else if(myseed.lifespan > 30)
		myseed.lifespan = 30

	myseed.endurance += rand(-5, 5)
	if(myseed.endurance < 10)
		myseed.endurance = 10
	else if(myseed.endurance > 100)
		myseed.endurance = 100

	myseed.production += rand(-1, 1)
	if(myseed.production < 2)
		myseed.production = 2
	else if(myseed.production > 10)
		myseed.production = 10

	if(myseed.yield != -1) // Unharvestable shouldn't suddenly turn harvestable
		myseed.yield += rand(-2, 2)
		if(myseed.yield < 0)
			myseed.yield = 0
		else if(myseed.yield > 10)
			myseed.yield = 10
		if(myseed.yield == 0 && myseed.plant_type == 2)
			myseed.yield = 1 // Mushrooms always have a minimum yield of 1.

	if(myseed.potency != -1) //Not all plants have a potency
		myseed.potency += rand(-25, 25)
		if(myseed.potency < 0)
			myseed.potency = 0
		else if(myseed.potency > 100)
			myseed.potency = 100
	return

/obj/machinery/hydroponics/proc/hardmutate() // Strongly mutates the current seed.
	myseed.lifespan += rand(-4, 4)
	if(myseed.lifespan < 10)
		myseed.lifespan = 10
	else if(myseed.lifespan > 30 && !istype(myseed,/obj/item/seeds/glowshroom)) //hack to prevent glowshrooms from always resetting to 30 sec delay
		myseed.lifespan = 30

	myseed.endurance += rand(-10, 10)
	if(myseed.endurance < 10)
		myseed.endurance = 10
	else if(myseed.endurance > 100)
		myseed.endurance = 100

	myseed.production += rand(-2, 2)
	if(myseed.production < 2)
		myseed.production = 2
	else if(myseed.production > 10)
		myseed.production = 10

	if(myseed.yield != -1) // Unharvestable shouldn't suddenly turn harvestable
		myseed.yield += rand(-4, 4)
		if(myseed.yield < 0)
			myseed.yield = 0
		else if(myseed.yield > 10)
			myseed.yield = 10
		if(myseed.yield == 0 && myseed.plant_type == 2)
			myseed.yield = 1 // Mushrooms always have a minimum yield of 1.

	if(myseed.potency != -1) //Not all plants have a potency
		myseed.potency += rand(-50, 50)
		if(myseed.potency < 0)
			myseed.potency = 0
		else if(myseed.potency > 100)
			myseed.potency = 100
	return

/obj/machinery/hydroponics/proc/mutatespecie() // Mutagent produced a new plant!
	if(istype(myseed, /obj/item/seeds/nettle))
		qdel(myseed)
		myseed = new /obj/item/seeds/deathnettleseed

	else if(istype(myseed, /obj/item/seeds/amanita))
		qdel(myseed)
		myseed = new /obj/item/seeds/angel

	else if(istype(myseed, /obj/item/seeds/lemon))
		qdel(myseed)
		myseed = new /obj/item/seeds/cash

	else if(istype(myseed, /obj/item/seeds/ambrosiavulgaris))
		qdel(myseed)
		myseed = new /obj/item/seeds/ambrosiadeus

	else if(istype(myseed, /obj/item/seeds/plumphelmet))
		qdel(myseed)
		myseed = new /obj/item/seeds/walkingmushroom

	else if(istype(myseed, /obj/item/seeds/chili))
		qdel(myseed)
		myseed = new /obj/item/seeds/icepepper

	else if(istype(myseed, /obj/item/seeds/apple))
		qdel(myseed)
		myseed = new /obj/item/seeds/apple/golden

	else if(istype(myseed, /obj/item/seeds/berry))
		qdel(myseed)
		switch(rand(1, 100))
			if(1 to 50)
				myseed = new /obj/item/seeds/berry/poison
			if(51 to 100)
				myseed = new /obj/item/seeds/berry/glow

	else if(istype(myseed, /obj/item/seeds/berry/poison))
		qdel(myseed)
		myseed = new /obj/item/seeds/berry/death

	else if(istype(myseed, /obj/item/seeds/tomato))
		qdel(myseed)
		switch(rand(1, 100))
			if(1 to 35)
				myseed = new /obj/item/seeds/tomato/blue
			if(36 to 70)
				myseed = new /obj/item/seeds/tomato/blood
			if(71 to 100)
				myseed = new /obj/item/seeds/tomato/killer

	else if(istype(myseed, /obj/item/seeds/tomato/blue))
		qdel(myseed)
		myseed = new /obj/item/seeds/tomato/bluespace

	else if(istype(myseed, /obj/item/seeds/grape))
		qdel(myseed)
		myseed = new /obj/item/seeds/grape/green
/*
	else if(istype(myseed, /obj/item/seeds/tomato))
		del(myseed)
		myseed = new /obj/item/seeds/tomato/gib
*/
	else if(istype(myseed, /obj/item/seeds/eggplant))
		qdel(myseed)
		myseed = new /obj/item/seeds/eggy

	else
		return

	dead = 0
	hardmutate()
	planted = 1
	age = 0
	health = myseed.endurance
	lastcycle = world.time
	harvest = 0
	weedlevel = 0 // Reset

	spawn(5) // Wait a while
	updateicon()
	visible_message("\red[src] has suddenly mutated into \blue [myseed.plantname]!")

	return

/obj/machinery/hydroponics/proc/mutateweed() // If the weeds gets the mutagent instead. Mind you, this pretty much destroys the old plant
	if(weedlevel > 5)
		qdel(myseed)
		var/newWeed = pick(/obj/item/seeds/libertycap, /obj/item/seeds/angel, /obj/item/seeds/deathnettleseed, /obj/item/seeds/kudzu)
		myseed = new newWeed
		dead = 0
		hardmutate()
		planted = 1
		age = 0
		health = myseed.endurance
		lastcycle = world.time
		harvest = 0
		weedlevel = 0 // Reset

		spawn(5) // Wait a while
		updateicon()
		visible_message("\red The mutated weeds in [src] spawned a \blue [myseed.plantname]!")
	else
		to_chat(usr, "The few weeds in \the [src] seem to react, but only for a moment...")
	return

/obj/machinery/hydroponics/proc/plantdies() // OH NOES!!!!! I put this all in one function to make things easier
	health = 0
	dead = 1
	harvest = 0
	updateicon()
	visible_message(SPAN_WARNING("[src] is looking very unhealthy!"))
	return

/obj/machinery/hydroponics/proc/mutatepest()  // Until someone makes a spaceworm, this is commented out
	if(pestlevel > 5)
 	visible_message("The pests seem to behave oddly...")
//		spawn(10)
//		new /obj/effect/alien/spaceworm(loc)
	else
		//Modified to give a better idea of what's happening when you inject mutagen. There's still nothing proper to spawn here though. -Cheridan
		to_chat(usr, "The pests seem to behave oddly, but quickly settle down...")
	return

/obj/machinery/hydroponics/attack_tool(obj/item/tool, mob/user)
	if(istype(tool, /obj/item/plant_analyser))
		var/list/output = list()
		if(planted && myseed)
			output += SPAN_INFO_B("*** [myseed.plantname] ***") //Carn: now reports the plants growing, not the seeds.
			output += SPAN_INFO("- Plant Age: [age]")
			output += SPAN_INFO("- Plant Endurance: [myseed.endurance]")
			output += SPAN_INFO("- Plant Lifespan: [myseed.lifespan]")
			if(myseed.yield != -1)
				output += SPAN_INFO("- Plant Yield: [myseed.yield]")
			output += SPAN_INFO("- Plant Production: [myseed.production]")
			if(myseed.potency != -1)
				output += SPAN_INFO("- Plant Potency: [myseed.potency]")
			output += SPAN_INFO("- Weed level: [weedlevel]/10")
			output += SPAN_INFO("- Pest level: [pestlevel]/10")
			output += SPAN_INFO("- Toxicity level: [toxic]/100")
			output += SPAN_INFO("- Water level: [waterlevel]/100")
			output += SPAN_INFO("- Nutrition level: [nutrilevel]/10")
		else
			output += SPAN_INFO_B("*** No plant found ***")
			output += SPAN_INFO("- Weed level: [weedlevel]/10")
			output += SPAN_INFO("- Pest level: [pestlevel]/10")
			output += SPAN_INFO("- Toxicity level: [toxic]/100")
			output += SPAN_INFO("- Water level: [waterlevel]/100")
			output += SPAN_INFO("- Nutrition level: [nutrilevel]/10")
		var/joined_output = jointext(output, "<br>")
		user.show_message("<div class='examine'>[joined_output]</div>", 1)
		return TRUE

	if(istype(tool, /obj/item/minihoe))
		if(weedlevel > 0)
			user.visible_message(
				SPAN_WARNING("[user] starts uprooting the weeds."),
				SPAN_WARNING("You remove the weeds from \the [src].")
			)
			weedlevel = 0
			updateicon()
		else
			to_chat(user, SPAN_WARNING("This plot is completely devoid of weeds. It doesn't need uprooting."))
		return TRUE

	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src, message = "You [anchored ? "unwrench" : "wrench"] \the [src]."))
			anchored = !anchored
		return TRUE

	return ..()

/obj/machinery/hydroponics/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/reagent_holder/glass))
		var/b_amount = I.reagents.get_reagent_amount(/datum/reagent/water)
		if(b_amount > 0 && waterlevel < 100)
			if(b_amount + waterlevel > 100)
				b_amount = 100 - waterlevel
			I.reagents.remove_reagent(/datum/reagent/water, b_amount)
			waterlevel += b_amount
			playsound(loc, 'sound/effects/slosh.ogg', 25, 1)
			to_chat(user, "You fill \the [src] with [b_amount] units of water.")

			// Toxicity dilutation code. The more water you put in, the lesser the toxin concentration.
			toxic -= round(b_amount / 4)
			if(toxic < 0) // Make sure it won't go overboard
				toxic = 0

		else if(waterlevel >= 100)
			to_chat(user, SPAN_WARNING("\The [src] is already full."))
		else
			to_chat(user, SPAN_WARNING("\The [I] is not filled with water."))
		updateicon()
		return TRUE

	if(istype(I, /obj/item/nutrient))
		var/obj/item/nutrient/myNut = I
		nutrilevel = 10
		yieldmod = myNut.yieldmod
		mutmod = myNut.mutmod
		to_chat(user, "You replace the nutrient solution in \the [src].")
		qdel(I)
		updateicon()
		return TRUE

	if(istype(I, /obj/item/reagent_holder/syringe))  // Syringe stuff
		var/obj/item/reagent_holder/syringe/S = I
		if(!planted)
			to_chat(user, "There's nothing to apply the solution into.")
		else if(S.mode == 1)
			inject_plant(S, user)
		else
			to_chat(user, "You can't get any extract out of this plant.")
		updateicon()
		return TRUE

	if(istype(I, /obj/item/seeds))
		if(planted)
			to_chat(user, SPAN_WARNING("\The [src] already has seeds in it!"))
			return TRUE
		user.drop_from_inventory(I, src)
		to_chat(user, SPAN_INFO("You plant \the [I]."))
		dead = 0
		myseed = I
		planted = 1
		age = 1
		health = myseed.endurance
		lastcycle = world.time
		updateicon()
		return TRUE

	if(istype(I, /obj/item/reagent_holder/spray/plantbgone))
		if(planted && isnotnull(myseed))
			health -= rand(5, 20)

			if(pestlevel > 0)
				pestlevel -= 2 // Kill kill kill
			else
				pestlevel = 0

			if(weedlevel > 0)
				weedlevel -= 3 // Kill kill kill
			else
				weedlevel = 0
			toxic += 4 // Oops
			visible_message(SPAN_DANGER("\The [src] has been sprayed with \the [I] by [user]."))
			playsound(loc, 'sound/effects/spray3.ogg', 50, 1, -6)
			updateicon()
		return TRUE

	if(istype(I, /obj/item/weedspray))
		var/obj/item/weedspray/myWKiller = I
		toxic += myWKiller.toxicity
		weedlevel -= myWKiller.strength
		if(weedlevel < 0) // Make sure it won't go overoboard
			weedlevel = 0
		if(toxic > 100) // Make sure it won't go overoboard
			toxic = 100
		to_chat(user, "You apply the weedkiller solution into \the [src].")
		playsound(loc, 'sound/effects/spray3.ogg', 50, 1, -6)
		qdel(I)
		updateicon()
		return TRUE

	if(istype(I, /obj/item/pestspray))
		var/obj/item/pestspray/myPKiller = I
		toxic += myPKiller.toxicity
		pestlevel -= myPKiller.strength
		if(pestlevel < 0) // Make sure it won't go overoboard
			pestlevel = 0
		if(toxic > 100) // Make sure it won't go overoboard
			toxic = 100
		to_chat(user, "You apply the pestkiller solution into \the [src].")
		playsound(loc, 'sound/effects/spray3.ogg', 50, 1, -6)
		qdel(I)
		updateicon()
		return TRUE

	if(istype(I, /obj/item/bag/plants))
		attack_hand(user)
		var/obj/item/bag/plants/S = I
		for(var/obj/item/reagent_holder/food/snacks/grown/G in locate(user.x, user.y, user.z))
			if(!S.storage.can_be_inserted(G))
				break
			S.storage.handle_item_insertion(G, 1)
		return TRUE

	if(istype(I, /obj/item/apiary))
		if(planted)
			to_chat(user, SPAN_WARNING("The hydroponics tray is already occupied!"))
			return TRUE
		user.drop_item()
		qdel(I)

		var/obj/machinery/apiary/A = new(loc)
		A.icon = icon
		A.icon_state = icon_state
		A.hydrotray_type = type
		qdel(src)
		return TRUE

	return ..()

// Injects the plant with everything in a syringe.
/obj/machinery/hydroponics/proc/inject_plant(obj/item/reagent_holder/syringe/S, mob/user)
	if(!S.reagents.total_volume)
		to_chat(user, SPAN_WARNING("\The [S] is empty."))
		return
	to_chat(user, SPAN_WARNING("You inject the [myseed.plantname] with a chemical solution."))

	// There needs to be a good amount of mutagen to actually work
	if(S.reagents.has_reagent(/datum/reagent/toxin/mutagen, 5))
		switch(rand(100))
			if(91 to 100)
				plantdies()
			if(81 to 90)
				mutatespecie()
			if(66 to 80)
				hardmutate()
			if(41 to 65)
				mutate()
			if(21 to 41)
				to_chat(user, "The plants don't seem to react...")
			if(11 to 20)
				mutateweed()
			if(1 to 10)
				mutatepest()
			else
				to_chat(user, "Nothing happens...")

	// Antitoxin binds shit pretty well. So the tox goes significantly down
	if(S.reagents.has_reagent(/datum/reagent/dylovene, 1))
		toxic -= round(S.reagents.get_reagent_amount(/datum/reagent/dylovene) * 2)

	// Toxins are, unsurprisingly, toxic.
	if(S.reagents.has_reagent(/datum/reagent/toxin, 1))
		toxic += round(S.reagents.get_reagent_amount(/datum/reagent/toxin) * 2)

	// Milk is good for humans, but bad for plants. The sugars canot be used by plants, and the milk fat fucks up growth. Not shrooms though. I can't deal with this now...
	if(S.reagents.has_reagent(/datum/reagent/drink/milk, 1))
		nutrilevel += round(S.reagents.get_reagent_amount(/datum/reagent/drink/milk) * 0.1)
		waterlevel += round(S.reagents.get_reagent_amount(/datum/reagent/drink/milk) * 0.9)

	// Beer is a chemical composition of alcohol and various other things. It's a shitty nutrient but hey, it's still one. Also alcohol is bad, mmmkay?
	if(S.reagents.has_reagent(/datum/reagent/ethanol/beer, 1))
		health -= round(S.reagents.get_reagent_amount(/datum/reagent/ethanol/beer) * 0.05)
		nutrilevel += round(S.reagents.get_reagent_amount(/datum/reagent/ethanol/beer) * 0.25)
		waterlevel += round(S.reagents.get_reagent_amount(/datum/reagent/ethanol/beer) * 0.7)

	// You're an idiot of thinking that one of the most corrosive and deadly gasses would be beneficial
	if(S.reagents.has_reagent(/datum/reagent/fluorine, 1))
		health -= round(S.reagents.get_reagent_amount(/datum/reagent/fluorine) * 2)
		toxic += round(S.reagents.get_reagent_amount(/datum/reagent/fluorine) * 2.5)
		waterlevel -= round(S.reagents.get_reagent_amount(/datum/reagent/fluorine) * 0.5)
		weedlevel -= rand(1, 4)

	// You're an idiot of thinking that one of the most corrosive and deadly gasses would be beneficial
	if(S.reagents.has_reagent(/datum/reagent/chlorine, 1))
		health -= round(S.reagents.get_reagent_amount(/datum/reagent/chlorine) * 1)
		toxic += round(S.reagents.get_reagent_amount(/datum/reagent/chlorine) * 1.5)
		waterlevel -= round(S.reagents.get_reagent_amount(/datum/reagent/chlorine) * 0.5)
		weedlevel -= rand(1, 3)

	// White Phosphorous + water -> phosphoric acid. That's not a good thing really. Phosphoric salts are beneficial though. And even if the plant suffers, in the long run the tray gets some nutrients. The benefit isn't worth that much.
	if(S.reagents.has_reagent(/datum/reagent/phosphorus, 1))
		health -= round(S.reagents.get_reagent_amount(/datum/reagent/phosphorus) * 0.75)
		nutrilevel += round(S.reagents.get_reagent_amount(/datum/reagent/phosphorus) * 0.1)
		waterlevel -= round(S.reagents.get_reagent_amount(/datum/reagent/phosphorus) * 0.5)
		weedlevel -= rand(1, 2)

	// Plants should not have sugar, they can't use it and it prevents them getting water/ nutients, it is good for mold though...
	if(S.reagents.has_reagent(/datum/reagent/sugar, 1))
		weedlevel += rand(1, 2)
		pestlevel += rand(1, 2)
		nutrilevel+= round(S.reagents.get_reagent_amount(/datum/reagent/sugar) * 0.1)

	// It is water!
	if(S.reagents.has_reagent(/datum/reagent/water, 1))
		waterlevel += round(S.reagents.get_reagent_amount(/datum/reagent/water) * 1)

	// Holy water. Mostly the same as water, it also heals the plant a little with the power of the spirits~
	if(S.reagents.has_reagent(/datum/reagent/water/holy, 1))
		waterlevel += round(S.reagents.get_reagent_amount(/datum/reagent/water/holy) * 1)
		health += round(S.reagents.get_reagent_amount(/datum/reagent/water/holy) * 0.1)

	// A variety of nutrients are dissolved in club soda, without sugar. These nutrients include carbon, oxygen, hydrogen, phosphorous, potassium, sulfur and sodium, all of which are needed for healthy plant growth.
	if(S.reagents.has_reagent(/datum/reagent/drink/cold/sodawater, 1))
		waterlevel += round(S.reagents.get_reagent_amount(/datum/reagent/drink/cold/sodawater) * 1)
		health += round(S.reagents.get_reagent_amount(/datum/reagent/drink/cold/sodawater) * 0.1)
		nutrilevel += round(S.reagents.get_reagent_amount(/datum/reagent/drink/cold/sodawater) * 0.1)

	// Acid isn't good for plants either.
	if(S.reagents.has_reagent(/datum/reagent/toxin/acid, 1))
		health -= round(S.reagents.get_reagent_amount(/datum/reagent/toxin/acid) * 1)
		toxic += round(S.reagents.get_reagent_amount(/datum/reagent/toxin/acid) * 1.5)
		weedlevel -= rand(1, 2)

	// SERIOUSLY
	if(S.reagents.has_reagent(/datum/reagent/toxin/acid/polyacid, 1))
		health -= round(S.reagents.get_reagent_amount(/datum/reagent/toxin/acid/polyacid) * 2)
		toxic += round(S.reagents.get_reagent_amount(/datum/reagent/toxin/acid/polyacid) * 3)
		weedlevel -= rand(1, 4)

	// Plant-B-Gone is just as bad
	if(S.reagents.has_reagent(/datum/reagent/toxin/plantbgone, 1))
		health -= round(S.reagents.get_reagent_amount(/datum/reagent/toxin/plantbgone)*2)
		toxic -= round(S.reagents.get_reagent_amount(/datum/reagent/toxin/plantbgone)*3)
		weedlevel -= rand(4, 8)

	// Healing
	if(S.reagents.has_reagent(/datum/reagent/cryoxadone, 1))
		health += round(S.reagents.get_reagent_amount(/datum/reagent/cryoxadone) * 3)
		toxic -= round(S.reagents.get_reagent_amount(/datum/reagent/cryoxadone) * 3)

	// FINALLY IMPLEMENTED, Ammonia is bad ass.
	if(S.reagents.has_reagent(/datum/reagent/ammonia, 1))
		health += round(S.reagents.get_reagent_amount(/datum/reagent/ammonia) * 0.5)
		nutrilevel += round(S.reagents.get_reagent_amount(/datum/reagent/ammonia) * 1)

	// FINALLY IMPLEMENTED, This is more bad ass, and pests get hurt by the corrosive nature of it, not the plant.
	if(S.reagents.has_reagent(/datum/reagent/diethylamine, 1))
		health += round(S.reagents.get_reagent_amount(/datum/reagent/diethylamine) * 1)
		nutrilevel += round(S.reagents.get_reagent_amount(/datum/reagent/diethylamine) * 2)
		pestlevel -= rand(1, 2)

	// Compost, effectively
	if(S.reagents.has_reagent(/datum/reagent/nutriment, 1))
		health += round(S.reagents.get_reagent_amount(/datum/reagent/nutriment) * 0.5)
		nutrilevel += round(S.reagents.get_reagent_amount(/datum/reagent/nutriment) * 1)

	// Poor man's mutagen.
	if(S.reagents.has_reagent(/datum/reagent/radium, 1))
		health -= round(S.reagents.get_reagent_amount(/datum/reagent/radium) * 1.5)
		toxic += round(S.reagents.get_reagent_amount(/datum/reagent/radium) * 2)
	if(S.reagents.has_reagent(/datum/reagent/radium, 10))
		switch(rand(100))
			if(91 to 100)
				plantdies()
			if(81 to 90)
				mutatespecie()
			if(66 to 80)
				hardmutate()
			if(41 to 65)
				mutate()
			if(21 to 41)
				to_chat(user, "The plants don't seem to react...")
			if(11 to 20)
				mutateweed()
			if(1 to 10)
				mutatepest()
			else
				to_chat(user, "Nothing happens...")

	// The best stuff there is. For testing/debugging.
	if(S.reagents.has_reagent(/datum/reagent/adminordrazine, 1))
		waterlevel += round(S.reagents.get_reagent_amount(/datum/reagent/adminordrazine) * 1)
		health += round(S.reagents.get_reagent_amount(/datum/reagent/adminordrazine) * 1)
		nutrilevel += round(S.reagents.get_reagent_amount(/datum/reagent/adminordrazine) * 1)
		pestlevel -= rand(1, 5)
		weedlevel -= rand(1, 5)
	if(S.reagents.has_reagent(/datum/reagent/adminordrazine, 5))
		switch(rand(100))
			if(66 to 100)
				mutatespecie()
			if(33 to 65)
				mutateweed()
			if(1 to 32)
				mutatepest()
			else
				to_chat(user, "Nothing happens...")

	S.reagents.clear_reagents()
	if(weedlevel < 0) // The following checks are to prevent the stats from going out of bounds.
		weedlevel = 0
	if(health < 0)
		health = 0
	if(waterlevel > 100)
		waterlevel = 100
	if(waterlevel < 0)
		waterlevel = 0
	if(toxic < 0)
		toxic = 0
	if(toxic > 100)
		toxic = 100
	if(pestlevel < 0)
		pestlevel = 0
	if(nutrilevel > 10)
		nutrilevel = 10

/obj/machinery/hydroponics/attack_tk(mob/user)
	if(harvest)
		myseed.harvest(src)
	else if(dead)
		planted = 0
		dead = 0
		to_chat(user, "You remove the dead plant from \the [src].")
		qdel(myseed)
		updateicon()

/obj/machinery/hydroponics/attack_hand(mob/user)
	if(issilicon(usr))		//How does AI know what plant is?
		return
	if(harvest)
		if(!(user in range(1,src)))
			return
		myseed.harvest()
	else if(dead)
		planted = 0
		dead = 0
		to_chat(user, "You remove the dead plant from \the [src].")
		qdel(myseed)
		updateicon()
	else
		if(planted && !dead)
			to_chat(user, "\The [src] has \blue [myseed.plantname] \black planted.")
			if(health <= (myseed.endurance / 2))
				to_chat(user, "The plant looks unhealthy.")
		else
			to_chat(user, "\The [src] is empty.")
		to_chat(user, "Water: [waterlevel]/100")
		to_chat(user, "Nutrient: [nutrilevel]/10")
		if(weedlevel >= 5) // Visual aid for those blind
			to_chat(user, "\The [src] is filled with weeds!")
		if(pestlevel >= 5) // Visual aid for those blind
			to_chat(user, "\The [src] is filled with tiny worms!")
		to_chat(user, "") // Empty line for readability.

/obj/item/seeds/proc/harvest(mob/user = usr)
	var/produce = productname
	var/obj/machinery/hydroponics/parent = loc //for ease of access
	var/t_amount = 0

	while(t_amount < (yield * parent.yieldmod))
		var/obj/item/reagent_holder/food/snacks/grown/t_prod = new produce(user.loc, potency) // User gets a consumable
		if(!t_prod)
			return
		t_prod.seed = type
		t_prod.species = species
		t_prod.lifespan = lifespan
		t_prod.endurance = endurance
		t_prod.maturation = maturation
		t_prod.production = production
		t_prod.yield = yield
		t_prod.potency = potency
		t_prod.plant_type = plant_type
		t_amount++

	parent.update_tray()

/obj/item/seeds/grass/harvest(mob/user = usr)
	var/obj/machinery/hydroponics/parent = loc //for ease of access
	var/t_yield = round(yield * parent.yieldmod)

	if(t_yield > 0)
		var/obj/item/stack/tile/grass/new_grass = new/obj/item/stack/tile/grass(user.loc)
		new_grass.amount = t_yield

	parent.update_tray()

/obj/item/seeds/gibtomato/harvest(mob/user = usr)
	var/produce = productname
	var/obj/machinery/hydroponics/parent = loc //for ease of access
	var/t_amount = 0

	while(t_amount < (yield * parent.yieldmod))
		var/obj/item/reagent_holder/food/snacks/grown/t_prod = new produce(user.loc, potency) // User gets a consumable
		t_prod.seed = type
		t_prod.species = species
		t_prod.lifespan = lifespan
		t_prod.endurance = endurance
		t_prod.maturation = maturation
		t_prod.production = production
		t_prod.yield = yield
		t_prod.potency = potency
		t_prod.plant_type = plant_type
		t_amount++

	parent.update_tray()

/obj/item/seeds/nettle/harvest(mob/user = usr)
	var/produce = productname
	var/obj/machinery/hydroponics/parent = loc //for ease of access
	var/t_amount = 0

	while(t_amount < (yield * parent.yieldmod))
		var/obj/item/grown/t_prod = new produce(user.loc, potency) // User gets a consumable -QualityVan
		t_prod.seed = type
		t_prod.species = species
		t_prod.lifespan = lifespan
		t_prod.endurance = endurance
		t_prod.maturation = maturation
		t_prod.production = production
		t_prod.yield = yield
		t_prod.changePotency(potency) // -QualityVan
		t_prod.plant_type = plant_type
		t_amount++

	parent.update_tray()

/obj/item/seeds/deathnettleseed/harvest(mob/user = usr) //isn't a nettle subclass yet, so
	var/produce = productname
	var/obj/machinery/hydroponics/parent = loc //for ease of access
	var/t_amount = 0

	while(t_amount < (yield * parent.yieldmod))
		var/obj/item/grown/t_prod = new produce(user.loc, potency) // User gets a consumable -QualityVan
		t_prod.seed = type
		t_prod.species = species
		t_prod.lifespan = lifespan
		t_prod.endurance = endurance
		t_prod.maturation = maturation
		t_prod.production = production
		t_prod.yield = yield
		t_prod.changePotency(potency) // -QualityVan
		t_prod.plant_type = plant_type
		t_amount++

	parent.update_tray()

/obj/item/seeds/eggy/harvest(mob/user = usr)
	var/produce = productname
	var/obj/machinery/hydroponics/parent = loc //for ease of access
	var/t_amount = 0

	while(t_amount < (yield * parent.yieldmod))
		new produce(user.loc)
		t_amount++

	parent.update_tray()

/obj/machinery/hydroponics/proc/update_tray(mob/user = usr)
	harvest = 0
	lastproduce = age
	if((yieldmod * myseed.yield) <= 0 || istype(myseed,/obj/item/seeds/replicapod))
		to_chat(user, SPAN_WARNING("You fail to harvest anything useful."))
	else
		to_chat(user, "You harvest from the [myseed.plantname].")
	if(myseed.oneharvest)
		qdel(myseed)
		planted = 0
		dead = 0
	updateicon()

///////////////////////////////////////////////////////////////////////////////
/obj/machinery/hydroponics/soil //Not actually hydroponics at all! Honk!
	name = "soil"
	icon = 'icons/obj/flora/hydroponics.dmi'
	icon_state = "soil"
	density = FALSE

	machinery_flags = null // This isn't a machine.
	board_path = null

	power_state = USE_POWER_OFF

/obj/machinery/hydroponics/soil/attack_tool(obj/item/tool, mob/user)
	if(istype(tool, /obj/item/shovel))
		to_chat(user, "You clear up \the [src]!")
		qdel(src)
		return TRUE

	return ..()

/obj/machinery/hydroponics/soil/updateicon() // Same as normal but with the overlays removed - Cheridan.
	cut_overlays()
	if(planted)
		if(dead)
			add_overlay(image('icons/obj/flora/hydroponics.dmi', icon_state = "[myseed.species]-dead"))
		else if(harvest)
			if(myseed.plant_type == 2) // Shrooms don't have a -harvest graphic
				add_overlay(image('icons/obj/flora/hydroponics.dmi', icon_state = "[myseed.species]-grow[myseed.growthstages]"))
			else
				add_overlay(image('icons/obj/flora/hydroponics.dmi', icon_state = "[myseed.species]-harvest"))
		else if(age < myseed.maturation)
			var/t_growthstate = ((age / myseed.maturation) * myseed.growthstages)
			add_overlay(image('icons/obj/flora/hydroponics.dmi', icon_state = "[myseed.species]-grow[round(t_growthstate)]"))
			lastproduce = age
		else
			add_overlay(image('icons/obj/flora/hydroponics.dmi', icon_state = "[myseed.species]-grow[myseed.growthstages]"))

	update_glow()

#undef HYDRO_SPEED_MULTIPLIER