/* First aid storage
 * Contains:
 *		First Aid Kits
 * 		Pill Bottles
 *		Dice Pack (in a pill bottle)
 */

/*
 * First Aid Kits
 *
 * The contents of these should have a vaguely standardised ordering (where applicable).
 *	Health Analysers -> Autoinjectors -> Syringes -> Anything Else.
 */
/obj/item/firstaid
	name = "first aid kit"
	desc = "It's an emergency medical kit for those serious boo-boos."
	icon = 'icons/obj/storage/firstaid.dmi'
	icon_state = "regular"
	throw_speed = 2
	throw_range = 8

	storage_type = /datum/storage

	var/list/possible_icon_states = null
	var/empty = FALSE

/obj/item/firstaid/New()
	if(possible_icon_states)
		icon_state = pick(possible_icon_states)
	if(empty)
		starts_with = null
	. = ..()

/obj/item/firstaid/regular
	starts_with = list(
		/obj/item/health_analyser,
		/obj/item/reagent_holder/hypospray/autoinjector,
		/obj/item/stack/medical/bruise_pack = 3,
		/obj/item/stack/medical/ointment = 2
	)

/obj/item/firstaid/fire
	name = "fire first aid kit"
	desc = "It's an emergency medical kit for when the toxins lab <i>-spontaneously-</i> burns down."
	icon_state = "fire"
	item_state = "firstaid-ointment"
	possible_icon_states = list("fire", "fire2")

	starts_with = list(
		/obj/item/health_analyser,
		/obj/item/reagent_holder/hypospray/autoinjector,
		/obj/item/stack/medical/ointment = 3,
		/obj/item/reagent_holder/pill/kelotane = 2 // Replaced ointment with these since they actually work --Errorage
	)

/obj/item/firstaid/toxin
	name = "toxin first aid kit"
	desc = "Used to treat when you have a high amount of toxins in your body."
	icon_state = "toxin"
	item_state = "firstaid-toxin"
	possible_icon_states = list("toxin", "toxin2", "toxin3", "toxin4")

	starts_with = list(
		/obj/item/health_analyser,
		/obj/item/reagent_holder/syringe/preloaded/antitoxin = 3,
		/obj/item/reagent_holder/pill/antitox = 3
	)

/obj/item/firstaid/o2
	name = "oxygen deprivation first aid kit"
	desc = "A box full of oxygen goodies."
	icon_state = "oxygen"
	item_state = "firstaid-o2"

	starts_with = list(
		/obj/item/health_analyser,
		/obj/item/reagent_holder/hypospray/autoinjector,
		/obj/item/reagent_holder/syringe/preloaded/inaprovaline,
		/obj/item/reagent_holder/pill/dexalin = 4
	)

/obj/item/firstaid/adv
	name = "advanced first aid kit"
	desc = "Contains advanced medical treatments."
	icon_state = "advanced"
	item_state = "firstaid-advanced"

	starts_with = list(
		/obj/item/reagent_holder/hypospray/autoinjector,
		/obj/item/stack/medical/advanced/bruise_pack = 3,
		/obj/item/stack/medical/advanced/ointment = 2,
		/obj/item/stack/medical/splint
	)

// Added radiation first aid kit since there was an unused sprite for it. -Frenjo
/obj/item/firstaid/radiation
	name = "radiation first aid kit"
	desc = "Used to treat high amounts of radiation."
	icon_state = "radiation"
	item_state = "firstaid-radiation"
	possible_icon_states = list("radiation", "radiation2", "radiation3")

	starts_with = list(
		/obj/item/health_analyser,
		/obj/item/reagent_holder/hypospray/autoinjector,
		/obj/item/reagent_holder/syringe/preloaded/hyronalin,
		/obj/item/reagent_holder/syringe/preloaded/antitoxin,
		/obj/item/reagent_holder/pill/hyronalin,
		/obj/item/reagent_holder/pill/antitox,
		/obj/item/reagent_holder/pill/arithracaridine
	)

// Added a purple first aid kit containing surgery stuff, and redid sprite. -Frenjo
/obj/item/firstaid/purple
	name = "surgical first aid kit"
	desc = "Used to carry around surgical tools with you, so it's not really a first aid kit."
	icon_state = "purple"
	item_state = "firstaid-purple"

	starts_with = list(
		/obj/item/scalpel,
		/obj/item/circular_saw,
		/obj/item/hemostat,
		/obj/item/retractor,
		/obj/item/bonesetter,
		/obj/item/bonegel,
		/obj/item/FixOVein
	)