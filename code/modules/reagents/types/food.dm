/////////////////////////Food Reagents////////////////////////////
// Part of the food code. Nutriment is used instead of the old "heal_amt" code. Also is where all the food
// 	condiments, additives, and such go.
/datum/reagent/nutriment
	name = "Nutriment"
	id = "nutriment"
	description = "All the vitamins, minerals, and carbohydrates the body needs in pure form."

	reagent_state = REAGENT_SOLID
	nutriment_factor = 15 * REAGENTS_METABOLISM
	color = "#664330" // rgb: 102, 67, 48

/datum/reagent/nutriment/on_mob_life(mob/living/carbon/C)
	if(prob(50))
		C.heal_organ_damage(1, 0)
/*
				// If overeaten - vomit and fall down
				// Makes you feel bad but removes reagents and some effect
				// from your body
				if (M.nutrition > 650)
					M.nutrition = rand (250, 400)
					M.weakened += rand(2, 10)
					M.jitteriness += rand(0, 5)
					M.dizziness = max (0, (M.dizziness - rand(0, 15)))
					M.druggy = max (0, (M.druggy - rand(0, 15)))
					M.adjustToxLoss(rand(-15, -5)))
					M.updatehealth()
*/
	. = ..()

// Added stokaline, which is basically a vitamin supplement.
// Gives more nutriment factor than nutriment itself (25 vs 15), but has an overdose threshold.
// Also like, only take this if you're undernourished or you'll get bad effects.
// Not sure whether to put this here or in Chemistry-Reagents-Medicine. -Frenjo
/datum/reagent/stokaline
	name = "Stokaline"
	id = "stokaline"
	description = "A synthetic vitamin supplement for the health conscious spacer. Don't take too much at once."

	reagent_state = REAGENT_LIQUID
	// Okay so this code is untested but I hope it works like I think it does. -Frenjo
	nutriment_factor = 25 * REAGENTS_METABOLISM
	overdose = REAGENTS_OVERDOSE / 3 // 30 becomes 10. -Frenjo
	color = "#665145" // rgb: 102, 81, 69 - Sort of a more grey nutriment.

/datum/reagent/stokaline/on_mob_life(mob/living/carbon/C)
	//if(prob(50)) M.heal_organ_damage(1,0)

	// Basically a copy of the commented out nutriment code with added overdose condition.
	// I'll probably tweak this later to make it less severe after testing. -Frenjo
	/*if (M.nutrition > 650)
		M.nutrition = rand (250, 400)
		M.weakened += rand(2, 10)
		M.make_jittery(rand(0, 5))
		M.make_dizzy(max(0, (M.dizziness - rand(0, 15))))
		M.druggy = max(0, (M.druggy - rand(0, 15)))
		M.adjustToxLoss(rand(-15, -5))
		M.updatehealth()*/

	if(volume >= overdose)
		if(!C.stuttering)
			C.stuttering = 1
		C.make_jittery(10)
		C.make_dizzy(10)
		C.druggy = max(C.druggy, 15)
		C.adjustBrainLoss(1)
		C.updatehealth()
	. = ..()

/datum/reagent/lipozine
	name = "Lipozine" // The anti-nutriment.
	id = "lipozine"
	description = "A chemical compound that causes a powerful fat-burning reaction."

	reagent_state = REAGENT_LIQUID
	nutriment_factor = -(10 * REAGENTS_METABOLISM)
	overdose = REAGENTS_OVERDOSE
	color = "#BBEDA4" // rgb: 187, 237, 164

/datum/reagent/lipozine/on_mob_life(mob/living/carbon/C)
	. = ..()
	C.overeatduration = 0
	if(C.nutrition < 0)//Prevent from going into negatives.
		C.nutrition = 0

/datum/reagent/soysauce
	name = "Soysauce"
	id = "soysauce"
	description = "A salty sauce made from the soy plant."

	reagent_state = REAGENT_LIQUID
	nutriment_factor = 2 * REAGENTS_METABOLISM
	color = "#792300" // rgb: 121, 35, 0

	condiment_name = "Soy Sauce"
	condiment_desc = "A salty soy-based flavoring."
	condiment_icon_state = "soysauce"

/datum/reagent/ketchup
	name = "Ketchup"
	id = "ketchup"
	description = "Ketchup, catsup, whatever. It's tomato paste."

	reagent_state = REAGENT_LIQUID
	nutriment_factor = 5 * REAGENTS_METABOLISM
	color = "#731008" // rgb: 115, 16, 8

	condiment_name = "Ketchup"
	condiment_desc = "You feel more American already."
	condiment_icon_state = "ketchup"

/datum/reagent/capsaicin
	name = "Capsaicin Oil"
	id = "capsaicin"
	description = "This is what makes chilis hot."

	reagent_state = REAGENT_LIQUID
	custom_metabolism = FOOD_METABOLISM
	color = "#B31008" // rgb: 179, 16, 8

	condiment_name = "Hotsauce"
	condiment_desc = "You can almost TASTE the stomach ulcers now!"
	condiment_icon_state = "hotsauce"

/datum/reagent/capsaicin/on_mob_life(mob/living/carbon/C)
	if(!data["special"])
		data["special"] = 1
	switch(data["special"])
		if(1 to 15)
			C.bodytemperature += 5 * TEMPERATURE_DAMAGE_COEFFICIENT
			holder.remove_reagent(/datum/reagent/frostoil, 5)
			if(isslime(C))
				C.bodytemperature += rand(5, 20)
		if(15 to 25)
			C.bodytemperature += 10 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(isslime(C))
				C.bodytemperature += rand(10, 20)
		if(25 to INFINITY)
			C.bodytemperature += 15 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(isslime(C))
				C.bodytemperature += rand(15, 20)
	data["special"]++
	. = ..()

/datum/reagent/condensedcapsaicin
	name = "Condensed Capsaicin"
	id = "condensedcapsaicin"
	description = "A chemical agent used for self-defence and in police work."

	reagent_state = REAGENT_LIQUID
	color = "#B31008" // rgb: 179, 16, 8

/datum/reagent/condensedcapsaicin/reaction_mob(mob/living/M, method = TOUCH, volume)
	if(!isliving(M))
		return
	if(method == TOUCH)
		if(!ishuman(M))
			return
		var/mob/living/carbon/human/victim = M
		var/mouth_covered = 0
		var/eyes_covered = 0
		var/obj/item/safe_thing = null
		if(isnotnull(victim.wear_mask))
			if(HAS_ITEM_FLAGS(victim.wear_mask, ITEM_FLAG_COVERS_EYES))
				eyes_covered = TRUE
				safe_thing = victim.wear_mask
			if(HAS_ITEM_FLAGS(victim.wear_mask, ITEM_FLAG_COVERS_MOUTH))
				mouth_covered = TRUE
				safe_thing = victim.wear_mask
		if(isnotnull(victim.head))
			if(HAS_ITEM_FLAGS(victim.head, ITEM_FLAG_COVERS_EYES))
				eyes_covered = TRUE
				safe_thing = victim.head
			if(HAS_ITEM_FLAGS(victim.head, ITEM_FLAG_COVERS_MOUTH))
				mouth_covered = TRUE
				safe_thing = victim.head
		if(isnotnull(victim.glasses))
			eyes_covered = TRUE
			if(isnull(safe_thing))
				safe_thing = victim.glasses
		if(eyes_covered && mouth_covered)
			to_chat(victim, SPAN_WARNING("Your [safe_thing] protects you from the pepperspray!"))
			return
		else if(mouth_covered)	// Reduced effects if partially protected
			to_chat(victim, SPAN_WARNING("Your [safe_thing] protect you from most of the pepperspray!"))
			victim.eye_blurry = max(M.eye_blurry, 15)
			victim.eye_blind = max(M.eye_blind, 5)
			victim.Stun(5)
			victim.Weaken(5)
			//victim.Paralyse(10)
			//victim.drop_item()
			return
		else if(eyes_covered) // Eye cover is better than mouth cover
			to_chat(victim, SPAN_WARNING("Your [safe_thing] protects your eyes from the pepperspray!"))
			victim.emote("scream")
			victim.eye_blurry = max(M.eye_blurry, 5)
			return
		else // Oh dear :D
			to_chat(victim, SPAN_WARNING("You're sprayed directly in the eyes with pepperspray!"))
			victim.emote("scream")
			victim.eye_blurry = max(M.eye_blurry, 25)
			victim.eye_blind = max(M.eye_blind, 10)
			victim.Stun(5)
			victim.Weaken(5)
			//victim.Paralyse(10)
			//victim.drop_item()

/datum/reagent/condensedcapsaicin/on_mob_life(mob/living/carbon/C)
	if(prob(5))
		C.visible_message(SPAN_WARNING("[C] [pick("dry heaves!", "coughs!", "splutters!")]"))
	. = ..()

/datum/reagent/frostoil
	name = "Frost Oil"
	id = "frostoil"
	description = "A special oil that noticably chills the body. Extracted from Ice Peppers."

	reagent_state = REAGENT_LIQUID
	custom_metabolism = FOOD_METABOLISM
	color = "#B31008" // rgb: 139, 166, 233

	condiment_name = "Coldsauce"
	condiment_desc = "Leaves the tongue numb in its passage."
	condiment_icon_state = "coldsauce"

/datum/reagent/frostoil/on_mob_life(mob/living/carbon/C)
	if(!data["special"])
		data["special"] = 1
	switch(data["special"])
		if(1 to 15)
			C.bodytemperature -= 5 * TEMPERATURE_DAMAGE_COEFFICIENT
			holder.remove_reagent(/datum/reagent/capsaicin, 5)
			if(isslime(C))
				C.bodytemperature -= rand(5, 20)
		if(15 to 25)
			C.bodytemperature -= 10 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(isslime(C))
				C.bodytemperature -= rand(10, 20)
		if(25 to INFINITY)
			C.bodytemperature -= 15 * TEMPERATURE_DAMAGE_COEFFICIENT
			if(prob(1))
				C.emote("shiver")
			if(isslime(C))
				C.bodytemperature -= rand(15, 20)
	data["special"]++
	. = ..()

/datum/reagent/frostoil/reaction_turf(turf/open/T, volume)
	for(var/mob/living/simple/slime/M in T)
		M.adjustToxLoss(rand(15, 30))

/datum/reagent/sodiumchloride
	name = "Table Salt"
	id = "sodiumchloride"
	description = "A salt made of sodium chloride. Commonly used to season food."

	reagent_state = REAGENT_SOLID
	overdose = REAGENTS_OVERDOSE
	color = "#FFFFFF" // rgb: 255,255,255

	condiment_name = "Salt Shaker"
	condiment_desc = "Salt. From space oceans, presumably."
	condiment_icon_state = "saltshakersmall"

/datum/reagent/blackpepper
	name = "Black Pepper"
	id = "blackpepper"
	description = "A powder ground from peppercorns. *AAAACHOOO*"

	reagent_state = REAGENT_SOLID
	// no color (ie, black)

	condiment_name = "Pepper Mill"
	condiment_desc = "Often used to flavor food or make people sneeze."
	condiment_icon_state = "peppermillsmall"

/datum/reagent/coco
	name = "Coco Powder"
	id = "coco"
	description = "A fatty, bitter paste made from coco beans."

	reagent_state = REAGENT_SOLID
	nutriment_factor = 5 * REAGENTS_METABOLISM
	color = "#302000" // rgb: 48, 32, 0

	glass_name = "glass of cocoa powder"
	glass_desc = "Tasty"
	glass_icon_state = "chocolateglass"

/datum/reagent/psilocybin
	name = "Psilocybin"
	id = "psilocybin"
	description = "A strong psychotropic derived from certain species of mushroom."

	overdose = REAGENTS_OVERDOSE
	color = "#E700E7" // rgb: 231, 0, 231

/datum/reagent/psilocybin/on_mob_life(mob/living/carbon/C)
	C.druggy = max(C.druggy, 30)
	if(!data["special"])
		data["special"] = 1
	switch(data["special"])
		if(1 to 5)
			if(!C.stuttering)
				C.stuttering = 1
			C.make_dizzy(5)
			if(prob(10))
				C.emote(pick("twitch", "giggle"))
		if(5 to 10)
			if(!C.stuttering)
				C.stuttering = 1
			C.make_jittery(10)
			C.make_dizzy(10)
			C.druggy = max(C.druggy, 35)
			if(prob(20))
				C.emote(pick("twitch", "giggle"))
		if(10 to INFINITY)
			if(!C.stuttering)
				C.stuttering = 1
			C.make_jittery(20)
			C.make_dizzy(20)
			C.druggy = max(C.druggy, 40)
			if(prob(30))
				C.emote(pick("twitch", "giggle"))
	data["special"]++
	. = ..()

/datum/reagent/sprinkles
	name = "Sprinkles"
	id = "sprinkles"
	description = "Multi-colored little bits of sugar, commonly found on donuts. Loved by cops."

	nutriment_factor = 1 * REAGENTS_METABOLISM
	color = "#FF00FF" // rgb: 255, 0, 255

/datum/reagent/sprinkles/on_mob_life(mob/living/carbon/C)
	if(ishuman(C))
		var/mob/living/carbon/human/H = C
		if(H.job in list("Security Officer", "Head of Security", "Detective", "Warden"))
			H.heal_organ_damage(1, 1)
			H.nutrition += nutriment_factor
	. = ..()

/*	//removed because of meta bullshit. this is why we can't have nice things.
		syndicream
			name = "Cream filling"
			id = "syndicream"
			description = "Delicious cream filling of a mysterious origin. Tastes criminally good."
			nutriment_factor = 1 * REAGENTS_METABOLISM
			color = "#AB7878" // rgb: 171, 120, 120

			on_mob_life(var/mob/living/M)
				M.nutrition += nutriment_factor
				if(ishuman(M) && M.mind)
					if(M.mind.special_role)
						if(!M) M = holder.my_atom
						M.heal_organ_damage(1,1)
						M.nutrition += nutriment_factor
						..()
						return
				..()
*/

/datum/reagent/cornoil
	name = "Corn Oil"
	id = "cornoil"
	description = "An oil derived from various types of corn."

	reagent_state = REAGENT_LIQUID
	nutriment_factor = 20 * REAGENTS_METABOLISM
	color = "#302000" // rgb: 48, 32, 0

	condiment_name = "Corn Oil"
	condiment_desc = "A delicious oil used in cooking. Made from corn."
	condiment_icon_state = "oliveoil"

/datum/reagent/cornoil/reaction_turf(turf/open/T, volume)
	if(!istype(T))
		return
	qdel(src)
	if(volume >= 3)
		if(T.wet >= 1)
			return
		T.wet = 1
		if(isnotnull(T.wet_overlay))
			T.remove_overlay(T.wet_overlay)
			T.wet_overlay = null
		T.wet_overlay = image('icons/effects/water.dmi', T, "wet_floor")
		T.add_overlay(T.wet_overlay)

		spawn(800)
			if(!istype(T))
				return
			if(T.wet >= 2)
				return
			T.wet = 0
			if(isnotnull(T.wet_overlay))
				T.remove_overlay(T.wet_overlay)
				T.wet_overlay = null
	var/obj/effect/fire/hotspot = locate(/obj/effect/fire) in T
	if(isnotnull(hotspot))
		var/datum/gas_mixture/lowertemp = T.remove_air(T.air.total_moles)
		lowertemp.temperature = max(min(lowertemp.temperature - 2000, lowertemp.temperature / 2), 0)
		lowertemp.react()
		T.assume_air(lowertemp)
		qdel(hotspot)

/datum/reagent/enzyme
	name = "Universal Enzyme"
	id = "enzyme"
	description = "A universal enzyme used in the preperation of certain chemicals and foods."

	reagent_state = REAGENT_LIQUID
	overdose = REAGENTS_OVERDOSE
	color = "#365E30" // rgb: 54, 94, 48

	condiment_name = "Universal Enzyme"
	condiment_desc = "Used in cooking various dishes."
	condiment_icon_state = "enzyme"

/datum/reagent/dry_ramen
	name = "Dry Ramen"
	id = "dry_ramen"
	description = "Space age food, since August 25, 1958. Contains dried noodles, vegetables, and chemicals that boil in contact with water."

	reagent_state = REAGENT_SOLID
	nutriment_factor = 1 * REAGENTS_METABOLISM
	color = "#302000" // rgb: 48, 32, 0

/datum/reagent/hot_ramen
	name = "Hot Ramen"
	id = "hot_ramen"
	description = "The noodles are boiled, the flavors are artificial, just like being back in school."

	reagent_state = REAGENT_LIQUID
	nutriment_factor = 5 * REAGENTS_METABOLISM
	color = "#302000" // rgb: 48, 32, 0

/datum/reagent/hot_ramen/on_mob_life(mob/living/carbon/C)
	if(C.bodytemperature < 310)//310 is the normal bodytemp. 310.055
		C.bodytemperature = min(310, C.bodytemperature + (10 * TEMPERATURE_DAMAGE_COEFFICIENT))
	. = ..()

/datum/reagent/hell_ramen
	name = "Hell Ramen"
	id = "hell_ramen"
	description = "The noodles are boiled, the flavors are artificial, just like being back in school."

	reagent_state = REAGENT_LIQUID
	nutriment_factor = 5 * REAGENTS_METABOLISM
	color = "#302000" // rgb: 48, 32, 0

/datum/reagent/hell_ramen/on_mob_life(mob/living/carbon/C)
	C.bodytemperature += 10 * TEMPERATURE_DAMAGE_COEFFICIENT
	. = ..()

/* We're back to flour bags
		flour
			name = "flour"
			id = "flour"
			description = "This is what you rub all over yourself to pretend to be a ghost."
			reagent_state = SOLID
			nutriment_factor = 1 * REAGENTS_METABOLISM
			color = "#FFFFFF" // rgb: 0, 0, 0

			on_mob_life(var/mob/living/M)
				M.nutrition += nutriment_factor
				..()
				return

			reaction_turf(var/turf/T, var/volume)
				qdel(src)
				if(!isspace(T))
					new /obj/effect/decal/cleanable/flour(T)
*/

/datum/reagent/rice
	name = "Rice"
	id = "rice"
	description = "Enjoy the great taste of nothing."

	reagent_state = REAGENT_SOLID
	nutriment_factor = 1 * REAGENTS_METABOLISM
	color = "#FFFFFF" // rgb: 0, 0, 0

/datum/reagent/cherryjelly
	name = "Cherry Jelly"
	id = "cherryjelly"
	description = "Totally the best. Only to be spread on foods with excellent lateral symmetry."

	reagent_state = REAGENT_LIQUID
	nutriment_factor = 1 * REAGENTS_METABOLISM
	color = "#801E28" // rgb: 128, 30, 40