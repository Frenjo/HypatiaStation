
// see code/datums/recipe.dm


/* No telebacon. just no...
/datum/recipe/telebacon
	items = list(
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/assembly/signaler
	)
	result = /obj/item/reagent_holder/food/snacks/telebacon


I said no!
/datum/recipe/syntitelebacon
	items = list(
		/obj/item/syntiflesh,
		/obj/item/assembly/signaler
	)
	result = /obj/item/reagent_holder/food/snacks/telebacon
*/


/datum/recipe/friedegg
	reagents = list(/datum/reagent/blackpepper = 1, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_holder/food/snacks/egg
	)
	result = /obj/item/reagent_holder/food/snacks/friedegg


/datum/recipe/boiledegg
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/egg
	)
	result = /obj/item/reagent_holder/food/snacks/boiledegg


/datum/recipe/dionaroast
	reagents = list(/datum/reagent/toxin/acid/polyacid = 5) //It dissolves the carapace. Still poisonous, though.
	items = list(
		/obj/item/holder/diona,
		/obj/item/reagent_holder/food/snacks/grown/apple
	)
	result = /obj/item/reagent_holder/food/snacks/dionaroast


/*
/datum/recipe/bananaphone
	reagents = list("psilocybin" = 5) //Trippin' balls, man.
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/banana,
		/obj/item/radio
	)
	result = /obj/item/reagent_holder/food/snacks/bananaphone
*/


/datum/recipe/jellydonut
	reagents = list(/datum/reagent/drink/berryjuice = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough
	)
	result = /obj/item/reagent_holder/food/snacks/donut/jelly


/datum/recipe/jellydonut/slime
	reagents = list(/datum/reagent/sugar = 5, /datum/reagent/toxin/slimejelly = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough
	)
	result = /obj/item/reagent_holder/food/snacks/donut/slimejelly


/datum/recipe/jellydonut/cherry
	reagents = list(/datum/reagent/cherryjelly = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough
	)
	result = /obj/item/reagent_holder/food/snacks/donut/cherryjelly


/datum/recipe/donut
	reagents = list(/datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough
	)
	result = /obj/item/reagent_holder/food/snacks/donut/normal


/* what is this
/datum/recipe/human
	//invalid recipe
	make_food(var/obj/container)
		var/human_name
		var/human_job
		for (var/obj/item/reagent_holder/food/snacks/meat/slab/human/HM in container)
			if (!HM.subjectname)
				continue
			human_name = HM.subjectname
			human_job = HM.subjectjob
			break
		var/lastname_index = findtext(human_name, " ")
		if (lastname_index)
			human_name = copytext(human_name,lastname_index+1)

		var/obj/item/reagent_holder/food/snacks/human/HB = ..(container)
		HB.name = human_name+HB.name
		HB.job = human_job
		return HB
*/


/datum/recipe/human/burger
	items = list(
		/obj/item/reagent_holder/food/snacks/meat/slab/human,
		/obj/item/reagent_holder/food/snacks/bun
	)
	result = /obj/item/reagent_holder/food/snacks/human/burger


/* Duplicated by plainburger
/datum/recipe/monkeyburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/reagent_holder/food/snacks/meat/slab/monkey
	)
	result = /obj/item/reagent_holder/food/snacks/monkeyburger
*/


/datum/recipe/plainburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/reagent_holder/food/snacks/meat/slab //do not place this recipe before /datum/recipe/humanburger
	)
	result = /obj/item/reagent_holder/food/snacks/monkeyburger


/datum/recipe/syntiburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/syntiflesh
	)
	result = /obj/item/reagent_holder/food/snacks/monkeyburger


/datum/recipe/brainburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/organ/internal/brain
	)
	result = /obj/item/reagent_holder/food/snacks/brainburger


/datum/recipe/roburger
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/robot_part/head
	)
	result = /obj/item/reagent_holder/food/snacks/roburger


/datum/recipe/xenoburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/reagent_holder/food/snacks/xenomeat
	)
	result = /obj/item/reagent_holder/food/snacks/xenoburger


/datum/recipe/fishburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/reagent_holder/food/snacks/carpmeat
	)
	result = /obj/item/reagent_holder/food/snacks/fishburger


/datum/recipe/tofuburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/reagent_holder/food/snacks/tofu
	)
	result = /obj/item/reagent_holder/food/snacks/tofuburger


/datum/recipe/ghostburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/ectoplasm //where do you even find this stuff
	)
	result = /obj/item/reagent_holder/food/snacks/ghostburger


/datum/recipe/clownburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/clothing/mask/gas/clown_hat,
		/* /obj/item/reagent_holder/food/snacks/grown/banana, */
	)
	result = /obj/item/reagent_holder/food/snacks/clownburger


/datum/recipe/mimeburger
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/clothing/head/beret
	)
	result = /obj/item/reagent_holder/food/snacks/mimeburger


/datum/recipe/hotdog
	items = list(
		/obj/item/reagent_holder/food/snacks/bun,
		/obj/item/reagent_holder/food/snacks/sausage
	)
	result = /obj/item/reagent_holder/food/snacks/hotdog


/datum/recipe/waffles
	reagents = list(/datum/reagent/sugar = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough
	)
	result = /obj/item/reagent_holder/food/snacks/waffles


/datum/recipe/donkpocket
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/meatball
	)
	result = /obj/item/reagent_holder/food/snacks/donkpocket //SPECIAL

/datum/recipe/donkpocket/proc/warm_up(obj/item/reagent_holder/food/snacks/donkpocket/being_cooked)
	being_cooked.warm = 1
	being_cooked.reagents.add_reagent(/datum/reagent/tricordrazine, 5)
	being_cooked.bitesize = 6
	being_cooked.name = "Warm " + being_cooked.name
	being_cooked.cooltime()

/datum/recipe/donkpocket/make_food(obj/container)
	var/obj/item/reagent_holder/food/snacks/donkpocket/being_cooked = ..(container)
	warm_up(being_cooked)
	return being_cooked


/datum/recipe/donkpocket/warm
	reagents = list() //This is necessary since this is a child object of the above recipe and we don't want donk pockets to need flour
	items = list(
		/obj/item/reagent_holder/food/snacks/donkpocket
	)
	result = /obj/item/reagent_holder/food/snacks/donkpocket //SPECIAL

/datum/recipe/donkpocket/warm/make_food(obj/container)
	var/obj/item/reagent_holder/food/snacks/donkpocket/being_cooked = locate() in container
	if(being_cooked && !being_cooked.warm)
		warm_up(being_cooked)
	return being_cooked


/datum/recipe/meatbread
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/meatbread


/datum/recipe/syntibread
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/syntiflesh,
		/obj/item/syntiflesh,
		/obj/item/syntiflesh,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/meatbread


/datum/recipe/xenomeatbread
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/xenomeat,
		/obj/item/reagent_holder/food/snacks/xenomeat,
		/obj/item/reagent_holder/food/snacks/xenomeat,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/xenomeatbread


/datum/recipe/bananabread
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 15)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/grown/banana,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/bananabread


/datum/recipe/omelette
	items = list(
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/omelette


/datum/recipe/muffin
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
	)
	result = /obj/item/reagent_holder/food/snacks/muffin


/datum/recipe/eggplantparm
	items = list(
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/grown/eggplant
	)
	result = /obj/item/reagent_holder/food/snacks/eggplantparm


/datum/recipe/soylenviridians
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/grown/soybeans
	)
	result = /obj/item/reagent_holder/food/snacks/soylenviridians


/datum/recipe/soylentgreen
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/meat/slab/human,
		/obj/item/reagent_holder/food/snacks/meat/slab/human,
	)
	result = /obj/item/reagent_holder/food/snacks/soylentgreen


/datum/recipe/carrotcake
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 15)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/carrotcake


/datum/recipe/cheesecake
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 15)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/cheesecake


/datum/recipe/plaincake
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 15)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/plaincake


/datum/recipe/meatpie
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/meat/slab,
	)
	result = /obj/item/reagent_holder/food/snacks/meatpie


/datum/recipe/tofupie
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/tofu,
	)
	result = /obj/item/reagent_holder/food/snacks/tofupie


/datum/recipe/xemeatpie
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/xenomeat,
	)
	result = /obj/item/reagent_holder/food/snacks/xemeatpie


/datum/recipe/pie
	reagents = list(/datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/grown/banana,
	)
	result = /obj/item/reagent_holder/food/snacks/pie


/datum/recipe/cherrypie
	reagents = list(/datum/reagent/sugar = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/grown/cherries,
	)
	result = /obj/item/reagent_holder/food/snacks/cherrypie


/datum/recipe/berryclafoutis
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/grown/berries,
	)
	result = /obj/item/reagent_holder/food/snacks/berryclafoutis


/datum/recipe/wingfangchu
	reagents = list(/datum/reagent/soysauce = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/xenomeat,
	)
	result = /obj/item/reagent_holder/food/snacks/wingfangchu


/datum/recipe/chaosdonut
	reagents = list(/datum/reagent/capsaicin = 5, /datum/reagent/frostoil = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough
	)
	result = /obj/item/reagent_holder/food/snacks/donut/chaos


/datum/recipe/human/kabob
	items = list(
		/obj/item/stack/rods,
		/obj/item/reagent_holder/food/snacks/meat/slab/human,
		/obj/item/reagent_holder/food/snacks/meat/slab/human,
	)
	result = /obj/item/reagent_holder/food/snacks/human/kabob


/datum/recipe/monkeykabob
	items = list(
		/obj/item/stack/rods,
		/obj/item/reagent_holder/food/snacks/meat/slab/monkey,
		/obj/item/reagent_holder/food/snacks/meat/slab/monkey,
	)
	result = /obj/item/reagent_holder/food/snacks/monkeykabob


/datum/recipe/syntikabob
	items = list(
		/obj/item/stack/rods,
		/obj/item/syntiflesh,
		/obj/item/syntiflesh,
	)
	result = /obj/item/reagent_holder/food/snacks/monkeykabob


/datum/recipe/tofukabob
	items = list(
		/obj/item/stack/rods,
		/obj/item/reagent_holder/food/snacks/tofu,
		/obj/item/reagent_holder/food/snacks/tofu,
	)
	result = /obj/item/reagent_holder/food/snacks/tofukabob


/datum/recipe/tofubread
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/tofu,
		/obj/item/reagent_holder/food/snacks/tofu,
		/obj/item/reagent_holder/food/snacks/tofu,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/tofubread


/datum/recipe/loadedbakedpotato
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/potato,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/loadedbakedpotato


/datum/recipe/cheesyfries
	items = list(
		/obj/item/reagent_holder/food/snacks/fries,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/cheesyfries


/datum/recipe/cubancarp
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/grown/chili,
		/obj/item/reagent_holder/food/snacks/carpmeat,
	)
	result = /obj/item/reagent_holder/food/snacks/cubancarp


/datum/recipe/popcorn
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/corn
	)
	result = /obj/item/reagent_holder/food/snacks/popcorn


/datum/recipe/cookie
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/chocolatebar,
	)
	result = /obj/item/reagent_holder/food/snacks/cookie


/datum/recipe/fortunecookie
	reagents = list(/datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/doughslice,
		/obj/item/paper,
	)
	result = /obj/item/reagent_holder/food/snacks/fortunecookie

/datum/recipe/fortunecookie/make_food(obj/container)
	var/obj/item/paper/paper = locate() in container
	paper.forceMove(null) //prevent deletion
	var/obj/item/reagent_holder/food/snacks/fortunecookie/being_cooked = ..(container)
	paper.forceMove(being_cooked)
	being_cooked.trash = paper //so the paper is left behind as trash without special-snowflake(TM Nodrak) code ~carn
	return being_cooked

/datum/recipe/fortunecookie/check_items(obj/container)
	. = ..()
	if(.)
		var/obj/item/paper/paper = locate() in container
		if(!paper.info)
			return 0


/datum/recipe/meatsteak
	reagents = list(/datum/reagent/blackpepper = 1, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_holder/food/snacks/meat/slab
	)
	result = /obj/item/reagent_holder/food/snacks/meat/steak


/datum/recipe/syntisteak
	reagents = list(/datum/reagent/blackpepper = 1, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/syntiflesh
	)
	result = /obj/item/reagent_holder/food/snacks/meat/steak


/datum/recipe/pizzamargherita
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/pizza/margherita


/datum/recipe/meatpizza
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/pizza/meatpizza


/datum/recipe/syntipizza
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/syntiflesh,
		/obj/item/syntiflesh,
		/obj/item/syntiflesh,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/pizza/meatpizza


/datum/recipe/mushroompizza
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/grown/mushroom,
		/obj/item/reagent_holder/food/snacks/grown/mushroom,
		/obj/item/reagent_holder/food/snacks/grown/mushroom,
		/obj/item/reagent_holder/food/snacks/grown/mushroom,
		/obj/item/reagent_holder/food/snacks/grown/mushroom,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/pizza/mushroompizza


/datum/recipe/vegetablepizza
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/grown/eggplant,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/corn,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/pizza/vegetablepizza


/datum/recipe/spacylibertyduff
	reagents = list(/datum/reagent/ethanol/vodka = 5, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/mushroom/libertycap,
		/obj/item/reagent_holder/food/snacks/grown/mushroom/libertycap,
		/obj/item/reagent_holder/food/snacks/grown/mushroom/libertycap,
	)
	result = /obj/item/reagent_holder/food/snacks/spacylibertyduff


/datum/recipe/amanitajelly
	reagents = list(/datum/reagent/ethanol/vodka = 5, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/mushroom/amanita,
		/obj/item/reagent_holder/food/snacks/grown/mushroom/amanita,
		/obj/item/reagent_holder/food/snacks/grown/mushroom/amanita,
	)
	result = /obj/item/reagent_holder/food/snacks/amanitajelly

/datum/recipe/amanitajelly/make_food(obj/container)
	var/obj/item/reagent_holder/food/snacks/amanitajelly/being_cooked = ..(container)
	being_cooked.reagents.del_reagent(/datum/reagent/toxin/amatoxin)
	return being_cooked


/datum/recipe/meatballsoup
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/meatball ,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/potato,
	)
	result = /obj/item/reagent_holder/food/snacks/meatballsoup


/datum/recipe/vegetablesoup
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/corn,
		/obj/item/reagent_holder/food/snacks/grown/eggplant,
		/obj/item/reagent_holder/food/snacks/grown/potato,
	)
	result = /obj/item/reagent_holder/food/snacks/vegetablesoup


/datum/recipe/nettlesoup
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/grown/nettle,
		/obj/item/reagent_holder/food/snacks/grown/potato,
		/obj/item/reagent_holder/food/snacks/egg,
	)
	result = /obj/item/reagent_holder/food/snacks/nettlesoup


/datum/recipe/wishsoup
	reagents = list(/datum/reagent/water = 20)
	result = /obj/item/reagent_holder/food/snacks/wishsoup


/datum/recipe/hotchili
	items = list(
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/grown/chili,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
	)
	result = /obj/item/reagent_holder/food/snacks/hotchili


/datum/recipe/coldchili
	items = list(
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/grown/icepepper,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
	)
	result = /obj/item/reagent_holder/food/snacks/coldchili


/datum/recipe/amanita_pie
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/grown/mushroom/amanita,
	)
	result = /obj/item/reagent_holder/food/snacks/amanita_pie


/datum/recipe/plump_pie
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/grown/mushroom/plumphelmet,
	)
	result = /obj/item/reagent_holder/food/snacks/plump_pie


/datum/recipe/spellburger
	items = list(
		/obj/item/reagent_holder/food/snacks/monkeyburger,
		/obj/item/clothing/head/wizard/fake,
	)
	result = /obj/item/reagent_holder/food/snacks/spellburger


/datum/recipe/spellburger
	items = list(
		/obj/item/reagent_holder/food/snacks/monkeyburger,
		/obj/item/clothing/head/wizard,
	)
	result = /obj/item/reagent_holder/food/snacks/spellburger


/datum/recipe/bigbiteburger
	items = list(
		/obj/item/reagent_holder/food/snacks/monkeyburger,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/egg,
	)
	result = /obj/item/reagent_holder/food/snacks/bigbiteburger


/datum/recipe/enchiladas
	items = list(
		/obj/item/reagent_holder/food/snacks/meat/cutlet,
		/obj/item/reagent_holder/food/snacks/grown/chili,
		/obj/item/reagent_holder/food/snacks/grown/chili,
		/obj/item/reagent_holder/food/snacks/grown/corn,
	)
	result = /obj/item/reagent_holder/food/snacks/enchiladas


/datum/recipe/creamcheesebread
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/creamcheesebread


/datum/recipe/monkeysdelight
	reagents = list(/datum/reagent/blackpepper = 1, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/monkeycube,
		/obj/item/reagent_holder/food/snacks/grown/banana,
	)
	result = /obj/item/reagent_holder/food/snacks/monkeysdelight


/datum/recipe/baguette
	reagents = list(/datum/reagent/blackpepper = 1, /datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
	)
	result = /obj/item/reagent_holder/food/snacks/baguette


/datum/recipe/fishandchips
	items = list(
		/obj/item/reagent_holder/food/snacks/fries,
		/obj/item/reagent_holder/food/snacks/carpmeat,
	)
	result = /obj/item/reagent_holder/food/snacks/fishandchips


/datum/recipe/birthdaycake
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/clothing/head/cakehat
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/birthdaycake


/datum/recipe/bread
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/egg
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/bread


/datum/recipe/sandwich
	items = list(
		/obj/item/reagent_holder/food/snacks/meat/steak,
		/obj/item/reagent_holder/food/snacks/breadslice,
		/obj/item/reagent_holder/food/snacks/breadslice,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/sandwich


/datum/recipe/toastedsandwich
	items = list(
		/obj/item/reagent_holder/food/snacks/sandwich
	)
	result = /obj/item/reagent_holder/food/snacks/toastedsandwich


/datum/recipe/grilledcheese
	items = list(
		/obj/item/reagent_holder/food/snacks/breadslice,
		/obj/item/reagent_holder/food/snacks/breadslice,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/grilledcheese


/datum/recipe/tomatosoup
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/tomato,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
	)
	result = /obj/item/reagent_holder/food/snacks/tomatosoup


/datum/recipe/rofflewaffles
	reagents = list(/datum/reagent/psilocybin = 5, /datum/reagent/sugar = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
	)
	result = /obj/item/reagent_holder/food/snacks/rofflewaffles


/datum/recipe/stew
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/tomato,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/grown/potato,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/eggplant,
		/obj/item/reagent_holder/food/snacks/grown/mushroom,
	)
	result = /obj/item/reagent_holder/food/snacks/stew


/datum/recipe/slimetoast
	reagents = list(/datum/reagent/toxin/slimejelly = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/breadslice,
	)
	result = /obj/item/reagent_holder/food/snacks/jelliedtoast/slime


/datum/recipe/jelliedtoast
	reagents = list(/datum/reagent/cherryjelly = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/breadslice,
	)
	result = /obj/item/reagent_holder/food/snacks/jelliedtoast/cherry


/datum/recipe/milosoup
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/soydope,
		/obj/item/reagent_holder/food/snacks/soydope,
		/obj/item/reagent_holder/food/snacks/tofu,
		/obj/item/reagent_holder/food/snacks/tofu,
	)
	result = /obj/item/reagent_holder/food/snacks/milosoup


/datum/recipe/stewedsoymeat
	items = list(
		/obj/item/reagent_holder/food/snacks/soydope,
		/obj/item/reagent_holder/food/snacks/soydope,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
	)
	result = /obj/item/reagent_holder/food/snacks/stewedsoymeat


/*/datum/recipe/spagetti We have the processor now
	items = list(
		/obj/item/reagent_holder/food/snacks/doughslice
	)
	result= /obj/item/reagent_holder/food/snacks/spagetti*/


/datum/recipe/boiledspagetti
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/spagetti,
	)
	result = /obj/item/reagent_holder/food/snacks/boiledspagetti


/datum/recipe/boiledrice
	reagents = list(/datum/reagent/rice = 10, /datum/reagent/water = 5)
	result = /obj/item/reagent_holder/food/snacks/boiledrice


/datum/recipe/ricepudding
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/rice = 10)
	result = /obj/item/reagent_holder/food/snacks/ricepudding


/datum/recipe/pastatomato
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/spagetti,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
	)
	result = /obj/item/reagent_holder/food/snacks/pastatomato


/datum/recipe/poppypretzel
	items = list(
		/obj/item/seeds/poppy,
		/obj/item/reagent_holder/food/snacks/dough,
	)
	result = /obj/item/reagent_holder/food/snacks/poppypretzel


/datum/recipe/meatballspagetti
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/spagetti,
		/obj/item/reagent_holder/food/snacks/meatball,
		/obj/item/reagent_holder/food/snacks/meatball,
	)
	result = /obj/item/reagent_holder/food/snacks/meatballspagetti


/datum/recipe/spesslaw
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/spagetti,
		/obj/item/reagent_holder/food/snacks/meatball,
		/obj/item/reagent_holder/food/snacks/meatball,
		/obj/item/reagent_holder/food/snacks/meatball,
		/obj/item/reagent_holder/food/snacks/meatball,
	)
	result = /obj/item/reagent_holder/food/snacks/spesslaw


/datum/recipe/superbiteburger
	reagents = list(/datum/reagent/blackpepper = 5, /datum/reagent/sodiumchloride = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/bigbiteburger,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/meat/slab,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
		/obj/item/reagent_holder/food/snacks/boiledegg,
	)
	result = /obj/item/reagent_holder/food/snacks/superbiteburger


/datum/recipe/candiedapple
	reagents = list(/datum/reagent/sugar = 5, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/apple
	)
	result = /obj/item/reagent_holder/food/snacks/candiedapple


/datum/recipe/applepie
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough,
		/obj/item/reagent_holder/food/snacks/grown/apple,
	)
	result = /obj/item/reagent_holder/food/snacks/applepie


/datum/recipe/applecake
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/dough,
		/obj/item/reagent_holder/food/snacks/grown/apple,
		/obj/item/reagent_holder/food/snacks/grown/apple,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/applecake


/datum/recipe/slimeburger
	reagents = list(/datum/reagent/toxin/slimejelly = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/bun
	)
	result = /obj/item/reagent_holder/food/snacks/jellyburger/slime


/datum/recipe/jellyburger
	reagents = list(/datum/reagent/cherryjelly = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/bun
	)
	result = /obj/item/reagent_holder/food/snacks/jellyburger/cherry


/datum/recipe/twobread
	reagents = list(/datum/reagent/ethanol/wine = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/breadslice,
		/obj/item/reagent_holder/food/snacks/breadslice,
	)
	result = /obj/item/reagent_holder/food/snacks/twobread


/datum/recipe/slimesandwich
	reagents = list(/datum/reagent/toxin/slimejelly = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/breadslice,
		/obj/item/reagent_holder/food/snacks/breadslice,
	)
	result = /obj/item/reagent_holder/food/snacks/jellysandwich/slime


/datum/recipe/cherrysandwich
	reagents = list(/datum/reagent/cherryjelly = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/breadslice,
		/obj/item/reagent_holder/food/snacks/breadslice,
	)
	result = /obj/item/reagent_holder/food/snacks/jellysandwich/cherry


/datum/recipe/orangecake
	reagents = list(/datum/reagent/drink/milk = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/grown/orange,
		/obj/item/reagent_holder/food/snacks/grown/orange,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/orangecake


/datum/recipe/limecake
	reagents = list(/datum/reagent/drink/milk = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/grown/lime,
		/obj/item/reagent_holder/food/snacks/grown/lime,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/limecake


/datum/recipe/lemoncake
	reagents = list(/datum/reagent/drink/milk = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/grown/lemon,
		/obj/item/reagent_holder/food/snacks/grown/lemon,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/lemoncake


/datum/recipe/chocolatecake
	reagents = list(/datum/reagent/drink/milk = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/chocolatebar,
		/obj/item/reagent_holder/food/snacks/chocolatebar,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/chocolatecake


/datum/recipe/bloodsoup
	reagents = list(/datum/reagent/blood = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/bloodtomato,
		/obj/item/reagent_holder/food/snacks/grown/bloodtomato,
	)
	result = /obj/item/reagent_holder/food/snacks/bloodsoup


/datum/recipe/slimesoup
	reagents = list(/datum/reagent/toxin/slimejelly = 5, /datum/reagent/water = 10)
	items = list()
	result = /obj/item/reagent_holder/food/snacks/slimesoup


/datum/recipe/clownstears
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/banana,
		/obj/item/ore/bananium,
	)
	result = /obj/item/reagent_holder/food/snacks/clownstears


/datum/recipe/boiledslimeextract
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/slime_extract,
	)
	result = /obj/item/reagent_holder/food/snacks/boiledslimecore


/datum/recipe/braincake
	reagents = list(/datum/reagent/drink/milk = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/organ/internal/brain
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/braincake


/datum/recipe/chocolateegg
	items = list(
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/chocolatebar,
	)
	result = /obj/item/reagent_holder/food/snacks/chocolateegg


/datum/recipe/sausage
	items = list(
		/obj/item/reagent_holder/food/snacks/meatball,
		/obj/item/reagent_holder/food/snacks/meat/cutlet,
	)
	result = /obj/item/reagent_holder/food/snacks/sausage


/datum/recipe/fishfingers
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/carpmeat,
	)
	result = /obj/item/reagent_holder/food/snacks/fishfingers


/datum/recipe/mysterysoup
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/badrecipe,
		/obj/item/reagent_holder/food/snacks/tofu,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/cheesewedge,
	)
	result = /obj/item/reagent_holder/food/snacks/mysterysoup


/datum/recipe/pumpkinpie
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/grown/pumpkin,
		/obj/item/reagent_holder/food/snacks/egg,
	)
	result = /obj/item/reagent_holder/food/snacks/sliceable/pumpkinpie


/datum/recipe/plumphelmetbiscuit
	reagents = list(/datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/grown/mushroom/plumphelmet,
	)
	result = /obj/item/reagent_holder/food/snacks/plumphelmetbiscuit


/datum/recipe/mushroomsoup
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/mushroom/chanterelle,
	)
	result = /obj/item/reagent_holder/food/snacks/mushroomsoup


/datum/recipe/chawanmushi
	reagents = list(/datum/reagent/soysauce = 5, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/grown/mushroom/chanterelle,
	)
	result = /obj/item/reagent_holder/food/snacks/chawanmushi


/datum/recipe/beetsoup
	reagents = list(/datum/reagent/water = 10)
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/whitebeet,
		/obj/item/reagent_holder/food/snacks/grown/cabbage,
	)
	result = /obj/item/reagent_holder/food/snacks/beetsoup


/datum/recipe/appletart
	reagents = list(/datum/reagent/drink/milk = 5, /datum/reagent/sugar = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/flour,
		/obj/item/reagent_holder/food/snacks/egg,
		/obj/item/reagent_holder/food/snacks/grown/goldapple,
	)
	result = /obj/item/reagent_holder/food/snacks/appletart


/datum/recipe/tossedsalad
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/cabbage,
		/obj/item/reagent_holder/food/snacks/grown/cabbage,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/apple,
	)
	result = /obj/item/reagent_holder/food/snacks/tossedsalad


/datum/recipe/aesirsalad
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/ambrosiadeus,
		/obj/item/reagent_holder/food/snacks/grown/ambrosiadeus,
		/obj/item/reagent_holder/food/snacks/grown/ambrosiadeus,
		/obj/item/reagent_holder/food/snacks/grown/goldapple,
	)
	result = /obj/item/reagent_holder/food/snacks/aesirsalad


/datum/recipe/validsalad
	items = list(
		/obj/item/reagent_holder/food/snacks/grown/ambrosiavulgaris,
		/obj/item/reagent_holder/food/snacks/grown/ambrosiavulgaris,
		/obj/item/reagent_holder/food/snacks/grown/ambrosiavulgaris,
		/obj/item/reagent_holder/food/snacks/grown/potato,
		/obj/item/reagent_holder/food/snacks/meatball,
	)
	result = /obj/item/reagent_holder/food/snacks/validsalad

/datum/recipe/validsalad/make_food(obj/container)
	var/obj/item/reagent_holder/food/snacks/validsalad/being_cooked = ..(container)
	being_cooked.reagents.del_reagent(/datum/reagent/toxin)
	return being_cooked


/datum/recipe/cracker
	reagents = list(/datum/reagent/sodiumchloride = 1)
	items = list(
		/obj/item/reagent_holder/food/snacks/doughslice
	)
	result = /obj/item/reagent_holder/food/snacks/cracker


/datum/recipe/stuffing
	reagents = list(/datum/reagent/blackpepper = 1, /datum/reagent/sodiumchloride = 1, /datum/reagent/water = 5)
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/bread,
	)
	result = /obj/item/reagent_holder/food/snacks/stuffing


/datum/recipe/tofurkey
	items = list(
		/obj/item/reagent_holder/food/snacks/tofu,
		/obj/item/reagent_holder/food/snacks/tofu,
		/obj/item/reagent_holder/food/snacks/stuffing,
	)
	result = /obj/item/reagent_holder/food/snacks/tofurkey


//////////////////////////////////////////
// bs12 food port stuff
//////////////////////////////////////////

/datum/recipe/taco
	items = list(
		/obj/item/reagent_holder/food/snacks/doughslice,
		/obj/item/reagent_holder/food/snacks/meat/cutlet,
		/obj/item/reagent_holder/food/snacks/cheesewedge
	)
	result = /obj/item/reagent_holder/food/snacks/taco


/datum/recipe/bun
	items = list(
		/obj/item/reagent_holder/food/snacks/dough
	)
	result = /obj/item/reagent_holder/food/snacks/bun


/datum/recipe/flatbread
	items = list(
		/obj/item/reagent_holder/food/snacks/sliceable/flatdough
	)
	result = /obj/item/reagent_holder/food/snacks/flatbread


/datum/recipe/meatball
	items = list(
		/obj/item/reagent_holder/food/snacks/rawmeatball
	)
	result = /obj/item/reagent_holder/food/snacks/meatball


/datum/recipe/cutlet
	items = list(
		/obj/item/reagent_holder/food/snacks/meat/rawcutlet
	)
	result = /obj/item/reagent_holder/food/snacks/meat/cutlet


/datum/recipe/fries
	items = list(
		/obj/item/reagent_holder/food/snacks/rawsticks
	)
	result = /obj/item/reagent_holder/food/snacks/fries


/datum/recipe/mint
	reagents = list(/datum/reagent/frostoil = 5, /datum/reagent/sugar = 5)
	result = /obj/item/reagent_holder/food/snacks/mint