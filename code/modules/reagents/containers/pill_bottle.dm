/*
 * Pill Bottles
 */
/obj/item/pill_bottle
	name = "pill bottle"
	desc = "It's an airtight container for storing medication."
	icon_state = "pill_canister"
	icon = 'icons/obj/chemical.dmi'
	item_state = "contsolid"
	w_class = WEIGHT_CLASS_SMALL
	storage_type = /datum/storage/pill_bottle

/obj/item/pill_bottle/kelotane
	name = "bottle of kelotane pills"
	desc = "Contains pills used to treat burns."

	starts_with = list(
		/obj/item/reagent_holder/pill/kelotane = 7
	)

/obj/item/pill_bottle/antitox
	name = "bottle of dylovene pills"
	desc = "Contains pills used to counter toxins."

	starts_with = list(
		/obj/item/reagent_holder/pill/antitox = 7
	)

/obj/item/pill_bottle/inaprovaline
	name = "bottle of inaprovaline pills"
	desc = "Contains pills used to stabilize patients."

	starts_with = list(
		/obj/item/reagent_holder/pill/inaprovaline = 7
	)

/obj/item/pill_bottle/tramadol
	name = "bottle of tramadol pills"
	desc = "Contains pills used to relieve pain."

	starts_with = list(
		/obj/item/reagent_holder/pill/tramadol = 7
	)

// Added this to go with the radiation first aid kit. -Frenjo
/obj/item/pill_bottle/hyronalin
	name = "bottle of hyronalin pills"
	desc = "Contains pills used to lower radiation levels."

	starts_with = list(
		/obj/item/reagent_holder/pill/hyronalin = 7
	)

// Added this along with stokaline for survival boxes. -Frenjo
/obj/item/pill_bottle/stokaline
	name = "bottle of stokaline pills"
	desc = "Contains pills used to provide essential nutrients in emergency situations."

	starts_with = list(
		/obj/item/reagent_holder/pill/stokaline = 7
	)

/obj/item/pill_bottle/dice
	name = "pack of dice"
	desc = "It's a small container with dice inside."

	starts_with = list(
		/obj/item/dice,
		/obj/item/dice/d20
	)

// Illicit drugs
/obj/item/pill_bottle/happy
	name = "bottle of happy pills"
	desc = "Highly illegal drug. When you want to see the rainbow."
	starts_with = list(/obj/item/reagent_holder/pill/happy = 7)

/obj/item/pill_bottle/zoom
	name = "bottle of zoom pills"
	desc = "Highly illegal drug. Trade brain for speed."
	starts_with = list(/obj/item/reagent_holder/pill/zoom = 7)