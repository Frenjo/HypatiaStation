/////////////////////////////////////////////////////////////////////////////////////////////////////////
/////////////////////// DRINKS BELOW, Beer is up there though, along with cola. Cap'n Pete's Cuban Spiced Rum////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////////////////////
/datum/reagent/drink
	name = "Drink"
	id = "drink"
	description = "Uh, some kind of drink."

	reagent_state = REAGENT_LIQUID
	custom_metabolism = FOOD_METABOLISM * 2 // Drinks should be used up faster than other reagents.
	nutriment_factor = 1 * REAGENTS_METABOLISM
	color = "#E78108" // rgb: 231, 129, 8

	var/adj_dizzy = 0
	var/adj_drowsy = 0
	var/adj_sleepy = 0
	var/adj_temp = 0

/datum/reagent/drink/on_mob_life(mob/living/carbon/C)
	if(adj_dizzy)
		C.dizziness = max(0, C.dizziness + adj_dizzy)
	if(adj_drowsy)
		C.drowsyness = max(0, C.drowsyness + adj_drowsy)
	if(adj_sleepy)
		C.sleeping = max(0, C.sleeping + adj_sleepy)
	if(adj_temp)
		if(C.bodytemperature < 310)//310 is the normal bodytemp. 310.055
			C.bodytemperature = min(310, C.bodytemperature + (25 * TEMPERATURE_DAMAGE_COEFFICIENT))
	. = ..()

/datum/reagent/drink/orangejuice
	name = "Orange juice"
	id = "orangejuice"
	description = "Both delicious AND rich in Vitamin C, what more do you need?"

	color = "#E78108" // rgb: 231, 129, 8

	glass_name = "glass of orange juice"
	glass_desc = "Vitamins! Yay!"
	glass_icon_state = "glass_orange"

/datum/reagent/drink/orangejuice/on_mob_life(mob/living/carbon/C)
	. = ..()
	if(C.getOxyLoss() && prob(30))
		C.adjustOxyLoss(-1)

/datum/reagent/drink/tomatojuice
	name = "Tomato Juice"
	id = "tomatojuice"
	description = "Tomatoes made into juice. What a waste of big, juicy tomatoes, huh?"

	color = "#731008" // rgb: 115, 16, 8

	glass_name = "glass of tomato juice"
	glass_desc = "Are you sure this is tomato juice?"
	glass_icon_state = "glass_red"

/datum/reagent/drink/tomatojuice/on_mob_life(mob/living/carbon/C)
	. = ..()
	if(C.getFireLoss() && prob(20))
		C.heal_organ_damage(0, 1)

/datum/reagent/drink/limejuice
	name = "Lime Juice"
	id = "limejuice"
	description = "The sweet-sour juice of limes."

	color = "#365E30" // rgb: 54, 94, 48

	glass_name = "glass of lime juice"
	glass_desc = "A glass of sweet-sour lime juice."
	glass_icon_state = "glass_green"

/datum/reagent/drink/limejuice/on_mob_life(mob/living/carbon/C)
	. = ..()
	if(C.getToxLoss() && prob(20))
		C.adjustToxLoss(-1 * REM)

/datum/reagent/drink/carrotjuice
	name = "Carrot juice"
	id = "carrotjuice"
	description = "It is just like a carrot but without crunching."

	color = "#973800" // rgb: 151, 56, 0

	glass_name = "glass of carrot juice"
	glass_desc = "It is just like a carrot but without crunching."
	glass_icon_state = "carrotjuice"

/datum/reagent/drink/carrotjuice/on_mob_life(mob/living/carbon/C)
	. = ..()
	C.eye_blurry = max(C.eye_blurry - 1, 0)
	C.eye_blind = max(C.eye_blind - 1, 0)
	if(!data["special"])
		data["special"] = 1
	switch(data["special"])
		if(1 to 20)
			//nothing
		if(21 to INFINITY)
			if(prob(data["special"] - 10))
				C.disabilities &= ~NEARSIGHTED
	data["special"]++

/datum/reagent/drink/berryjuice
	name = "Berry Juice"
	id = "berryjuice"
	description = "A delicious blend of several different kinds of berries."

	color = "#990066" // rgb: 153, 0, 102

	glass_name = "glass of berry juice"
	glass_desc = "Berry juice. Or maybe its jam. Who cares?"
	glass_icon_state = "berryjuice"

/datum/reagent/drink/grapejuice
	name = "Grape Juice"
	id = "grapejuice"
	description = "It's grrrrrape!"

	color = "#863333" // rgb: 134, 51, 51

	glass_name = "glass of grape juice"
	glass_desc = "It's grrrrrape!"
	glass_icon_state = "grapejuice"

/datum/reagent/drink/grapesoda
	name = "Grape Soda"
	id = "grapesoda"
	description = "Grapes made into a fine drank."

	color = "#421C52" // rgb: 98, 57, 53

	adj_drowsy = -3

	glass_name = "can of grape soda"
	glass_desc = "Looks like a delicious drank!"
	glass_icon_state = "grapesoda"

/datum/reagent/drink/poisonberryjuice
	name = "Poison Berry Juice"
	id = "poisonberryjuice"
	description = "A tasty juice blended from various kinds of very deadly and toxic berries."

	color = "#863353" // rgb: 134, 51, 83

	glass_name = "glass of poison berry juice"
	glass_desc = "A glass of deadly juice."
	glass_icon_state = "poisonberryjuice"

/datum/reagent/drink/poisonberryjuice/on_mob_life(mob/living/carbon/C)
	. = ..()
	C.adjustToxLoss(1)

/datum/reagent/drink/watermelonjuice
	name = "Watermelon Juice"
	id = "watermelonjuice"
	description = "Delicious juice made from watermelon."

	color = "#863333" // rgb: 134, 51, 51

/datum/reagent/drink/lemonjuice
	name = "Lemon Juice"
	id = "lemonjuice"
	description = "This juice is VERY sour."

	color = "#863333" // rgb: 175, 175, 0

	glass_name = "glass of lemonjuice"
	glass_desc = "Sour..."
	glass_icon_state = "lemonglass"

/datum/reagent/drink/banana
	name = "Banana Juice"
	id = "banana"
	description = "The raw essence of a banana."

	color = "#863333" // rgb: 175, 175, 0

	glass_name = "glass of banana juice"
	glass_desc = "The raw essence of a banana. HONK"
	glass_icon_state = "banana"

/datum/reagent/drink/nothing
	name = "Nothing"
	id = "nothing"
	description = "Absolutely nothing."

	glass_name = "nothing"
	glass_desc = "Absolutely nothing."
	glass_icon_state = "nothing"

/datum/reagent/drink/potato_juice
	name = "Potato Juice"
	id = "potato"
	description = "Juice of the potato. Bleh."

	nutriment_factor = 2 * FOOD_METABOLISM
	color = "#302000" // rgb: 48, 32, 0

/datum/reagent/drink/milk
	name = "Milk"
	id = "milk"
	description = "An opaque white liquid produced by the mammary glands of mammals."

	color = "#DFDFDF" // rgb: 223, 223, 223

	glass_name = "glass of milk"
	glass_desc = "White and nutritious goodness!"
	glass_icon_state = "glass_white"

/datum/reagent/drink/milk/on_mob_life(mob/living/carbon/C)
	if(C.getBruteLoss() && prob(20))
		C.heal_organ_damage(1, 0)
	holder.remove_reagent(/datum/reagent/capsaicin, 10 * REAGENTS_METABOLISM)
	. = ..()

/datum/reagent/drink/milk/soymilk
	name = "Soy Milk"
	id = "soymilk"
	description = "An opaque white liquid made from soybeans."

	color = "#DFDFC7" // rgb: 223, 223, 199

	glass_name = "glass of soy milk"
	glass_desc = "White and nutritious soy goodness!"
	glass_icon_state = "glass_white"

/datum/reagent/drink/milk/cream
	name = "Cream"
	id = "cream"
	description = "The fatty, still liquid part of milk. Why don't you mix this with sum scotch, eh?"

	color = "#DFD7AF" // rgb: 223, 215, 175

	glass_name = "glass of cream"
	glass_desc = "Ewwww..."
	glass_icon_state = "glass_white"

/datum/reagent/drink/grenadine
	name = "Grenadine Syrup"
	id = "grenadine"
	description = "Made in the modern day with proper pomegranate substitute. Who uses real fruit, anyways?"

	color = "#FF004F" // rgb: 255, 0, 79

	glass_name = "glass of grenadine syrup"
	glass_desc = "Sweet and tangy, a bar syrup used to add colour or flavor to drinks."
	glass_icon_state = "grenadineglass"

/datum/reagent/drink/hot_coco
	name = "Hot Chocolate"
	id = "hot_coco"
	description = "Made with love! And cocoa beans."

	nutriment_factor = 2 * FOOD_METABOLISM // Old/duplicate /datum/reagent/hot_coco had this set to 2 * REAGENTS_METABOLISM, not sure why this one is different. -Frenjo
	color = "#403010" // rgb: 64, 48, 16

	adj_temp = 5

	glass_name = "glass of chocolate"
	glass_desc = "Tasty"
	glass_icon_state = "chocolateglass"

/datum/reagent/drink/coffee
	name = "Coffee"
	id = "coffee"
	description = "Coffee is a brewed drink prepared from roasted seeds, commonly called coffee beans, of the coffee plant."

	custom_metabolism = 0.1
	color = "#482000" // rgb: 72, 32, 0

	adj_dizzy = -5
	adj_drowsy = -3
	adj_sleepy = -2
	adj_temp = 25

	glass_name = "glass of coffee"
	glass_desc = "Don't drop it, or you'll send scalding liquid and glass shards everywhere."
	glass_icon_state = "glass_brown"

/datum/reagent/drink/coffee/on_mob_life(mob/living/carbon/C)
	. = ..()
	C.make_jittery(5)
	if(adj_temp > 0)
		holder.remove_reagent(/datum/reagent/frostoil, 10 * REAGENTS_METABOLISM)

/datum/reagent/drink/coffee/icecoffee
	name = "Iced Coffee"
	id = "icecoffee"
	description = "Coffee and ice, refreshing and cool."

	color = "#102838" // rgb: 16, 40, 56

	adj_temp = -5

	glass_name = "iced coffee"
	glass_desc = "A drink to perk you up and refresh you!"
	glass_icon_state = "icedcoffeeglass"

/datum/reagent/drink/coffee/soy_latte
	name = "Soy Latte"
	id = "soy_latte"
	description = "A nice and tasty beverage while you are reading your hippie books."

	color = "#664300" // rgb: 102, 67, 0

	adj_sleepy = 0
	adj_temp = 5

	glass_name = "soy latte"
	glass_desc = "A nice and refrshing beverage while you are reading."
	glass_icon_state = "soy_latte"

/datum/reagent/drink/coffee/soy_latte/on_mob_life(mob/living/carbon/C)
	. = ..()
	C.sleeping = 0
	if(C.getBruteLoss() && prob(20))
		C.heal_organ_damage(1, 0)

/datum/reagent/drink/coffee/cafe_latte
	name = "Cafe Latte"
	id = "cafe_latte"
	description = "A nice, strong and tasty beverage while you are reading."

	color = "#664300" // rgb: 102, 67, 0

	adj_sleepy = 0
	adj_temp = 5

	glass_name = "cafe latte"
	glass_desc = "A nice, strong and refreshing beverage while you are reading."
	glass_icon_state = "cafe_latte"

/datum/reagent/drink/coffee/cafe_latte/on_mob_life(mob/living/carbon/C)
	. = ..()
	C.sleeping = 0
	if(C.getBruteLoss() && prob(20))
		C.heal_organ_damage(1, 0)

/datum/reagent/drink/tea
	name = "Tea"
	id = "tea"
	description = "Tasty black tea, it has antioxidants, it's good for you!"

	color = "#101000" // rgb: 16, 16, 0

	adj_dizzy = -2
	adj_drowsy = -1
	adj_sleepy = -3
	adj_temp = 20

/datum/reagent/drink/tea/on_mob_life(mob/living/carbon/C)
	. = ..()
	if(C.getToxLoss() && prob(20))
		C.adjustToxLoss(-1)

/datum/reagent/drink/tea/icetea
	name = "Iced Tea"
	id = "icetea"
	description = "No relation to a certain rap artist/ actor."

	color = "#104038" // rgb: 16, 64, 56

	adj_temp = -5

	glass_name = "iced tea"
	glass_desc = "No relation to a certain rap artist/ actor."
	glass_icon_state = "icedteaglass"

/datum/reagent/drink/cold
	name = "Cold drink"

	adj_temp = -5

/datum/reagent/drink/cold/tonic
	name = "Tonic Water"
	id = "tonic"
	description = "It tastes strange but at least the quinine keeps the Space Malaria at bay."

	color = "#664300" // rgb: 102, 67, 0

	adj_dizzy = -5
	adj_drowsy = -3
	adj_sleepy = -2

	glass_name = "glass of tonic water"
	glass_desc = "Quinine tastes funny, but at least it'll keep that Space Malaria away."
	glass_icon_state = "glass_clear"

/datum/reagent/drink/cold/sodawater
	name = "Soda Water"
	id = "sodawater"
	description = "A can of club soda. Why not make a scotch and soda?"

	color = "#619494" // rgb: 97, 148, 148

	adj_dizzy = -5
	adj_drowsy = -3

	glass_name = "glass of soda water"
	glass_desc = "Soda water. Why not make a scotch and soda?"
	glass_icon_state = "glass_clear"

/datum/reagent/drink/cold/ice
	name = "Ice"
	id = "ice"
	description = "Frozen water, your dentist wouldn't like you chewing this."

	reagent_state = REAGENT_SOLID
	color = "#619494" // rgb: 97, 148, 148

	glass_name = "glass of ice"
	glass_desc = "Generally, you're supposed to put something else in there too..."
	glass_icon_state = "iceglass"

/datum/reagent/drink/cold/space_cola
	name = "Space Cola"
	id = "cola"
	description = "A refreshing beverage."

	reagent_state = REAGENT_LIQUID
	color = "#100800" // rgb: 16, 8, 0

	adj_drowsy = -3

	glass_name = "glass of space cola"
	glass_desc = "A glass of refreshing Space Cola"
	glass_icon_state = "glass_brown"

/datum/reagent/drink/cold/nuka_cola
	name = "Nuka Cola"
	id = "nuka_cola"
	description = "Cola, cola never changes."

	color = "#100800" // rgb: 16, 8, 0

	adj_sleepy = -2

	glass_name = "nuka cola"
	glass_desc = "Don't cry, Don't raise your eye, It's only nuclear wasteland"
	glass_icon_state = "nuka_colaglass"

/datum/reagent/drink/coffee/nuka_cola/on_mob_life(mob/living/carbon/C)
	C.make_jittery(20)
	C.druggy = max(C.druggy, 30)
	C.dizziness += 5
	C.drowsyness = 0
	. = ..()

/datum/reagent/drink/cold/spacemountainwind
	name = "Mountain Wind"
	id = "spacemountainwind"
	description = "Blows right through you like a space wind."

	color = "#102000" // rgb: 16, 32, 0

	adj_drowsy = -7
	adj_sleepy = -1

	glass_name = "glass of space mountain wind"
	glass_desc = "Space Mountain Wind. As you know, there are no mountains in space, only wind."
	glass_icon_state = "Space_mountain_wind_glass"

/datum/reagent/drink/cold/dr_gibb
	name = "Dr. Gibb"
	id = "dr_gibb"
	description = "A delicious blend of 42 different flavours"

	color = "#102000" // rgb: 16, 32, 0

	adj_drowsy = -6

	glass_name = "glass of dr. gibb"
	glass_desc = "Dr. Gibb. Not as dangerous as the name might imply."
	glass_icon_state = "dr_gibb_glass"

/datum/reagent/drink/cold/space_up
	name = "Space-Up"
	id = "space_up"
	description = "Tastes like a hull breach in your mouth."

	color = "#202800" // rgb: 32, 40, 0

	adj_temp = -8

	glass_name = "glass of space-up"
	glass_desc = "Space-up. It helps keep your cool."
	glass_icon_state = "space-up_glass"

/datum/reagent/drink/cold/lemon_lime
	name = "Lemon Lime"
	description = "A tangy substance made of 0.5% natural citrus!"
	id = "lemon_lime"

	color = "#878F00" // rgb: 135, 40, 0

	adj_temp = -8

/datum/reagent/drink/cold/lemonade
	name = "Lemonade"
	description = "Oh the nostalgia..."
	id = "lemonade"

	color = "#FFFF00" // rgb: 255, 255, 0

	glass_name = "lemonade"
	glass_desc = "Oh the nostalgia..."
	glass_icon_state = "lemonadeglass"

/datum/reagent/drink/cold/kiraspecial
	name = "Kira Special"
	description = "Long live the guy who everyone had mistaken for a girl. Baka!"
	id = "kiraspecial"

	color = "#CCCC99" // rgb: 204, 204, 153

	glass_name = "kira special"
	glass_desc = "Long live the guy who everyone had mistaken for a girl. Baka!"
	glass_icon_state = "kiraspecial"

/datum/reagent/drink/cold/brownstar
	name = "Brown Star"
	description = "It's not what it sounds like..."
	id = "brownstar"

	color = "#9F3400" // rgb: 159, 052, 000

	adj_temp = - 2

	glass_name = "brown star"
	glass_desc = "It's not what it sounds like..."
	glass_icon_state = "brownstar"

/datum/reagent/drink/cold/milkshake
	name = "Milkshake"
	description = "Glorious brainfreezing mixture."
	id = "milkshake"

	custom_metabolism = FOOD_METABOLISM
	color = "#AEE5E4" // rgb" 174, 229, 228
	adj_temp = -9

	glass_name = "milkshake"
	glass_desc = "Glorious brainfreezing mixture."
	glass_icon_state = "milkshake"

/datum/reagent/drink/cold/milkshake/on_mob_life(mob/living/carbon/C)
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

/datum/reagent/drink/cold/rewriter
	name = "Rewriter"
	description = "The secret of the sanctuary of the Libarian..."
	id = "rewriter"

	color = "#485000" // rgb:72, 080, 0

	glass_name = "rewriter"
	glass_desc = "The secret of the sanctuary of the Libarian..."
	glass_icon_state = "rewriter"

/datum/reagent/drink/cold/rewriter/on_mob_life(mob/living/carbon/C)
	. = ..()
	C.make_jittery(5)

/datum/reagent/doctor_delight
	name = "The Doctor's Delight"
	id = "doctorsdelight"
	description = "A gulp a day keeps the MediBot away. That's probably for the best."

	reagent_state = REAGENT_LIQUID
	custom_metabolism = FOOD_METABOLISM
	nutriment_factor = FOOD_METABOLISM
	color = "#FF8CFF" // rgb: 255, 140, 255

	glass_name = "doctor's delight"
	glass_desc = "A healthy mixture of juices, guaranteed to keep you healthy until the next toolboxing takes place."
	glass_icon_state = "doctorsdelightglass"

/datum/reagent/doctor_delight/on_mob_life(mob/living/carbon/C)
	if(C.getOxyLoss() && prob(50))
		C.adjustOxyLoss(-2)
	if(C.getBruteLoss() && prob(60))
		C.heal_organ_damage(2, 0)
	if(C.getFireLoss() && prob(50))
		C.heal_organ_damage(0, 2)
	if(C.getToxLoss() && prob(50))
		C.adjustToxLoss(-2)
	if(C.dizziness != 0)
		C.dizziness = max(0, C.dizziness - 15)
	if(C.confused != 0)
		C.confused = max(0, C.confused - 5)
	. = ..()