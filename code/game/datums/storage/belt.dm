/*
 * Belts
 */
/datum/storage/belt/utility
	can_hold = list(
		/obj/item/crowbar,
		/obj/item/screwdriver,
		/obj/item/welding_torch,
		/obj/item/wirecutters,
		/obj/item/wrench,
		/obj/item/multitool,
		/obj/item/flashlight,
		/obj/item/stack/cable_coil,
		/obj/item/t_scanner,
		/obj/item/gas_analyser,
		/obj/item/taperoll/engineering
	)

/datum/storage/belt/medical
	can_hold = list(
		/obj/item/health_analyser,
		/obj/item/dnainjector,
		/obj/item/reagent_holder/dropper,
		/obj/item/reagent_holder/glass/beaker,
		/obj/item/reagent_holder/glass/bottle,
		/obj/item/reagent_holder/pill,
		/obj/item/reagent_holder/syringe,
//		/obj/item/reagent_holder/glass/dispenser, // I don't know what this one would map to in current code.
		/obj/item/storage/pill_bottle,
		/obj/item/stack/medical,
		/obj/item/flashlight/pen,
		/obj/item/clothing/mask/surgical,
		/obj/item/clothing/gloves/latex,
		/obj/item/reagent_holder/hypospray
	)

/datum/storage/belt/security
	max_w_class = WEIGHT_CLASS_NORMAL
	max_combined_w_class = 21
	can_hold = list(
		/obj/item/grenade/flashbang,
		/obj/item/reagent_holder/spray/pepper,
		/obj/item/handcuffs,
		/obj/item/flash,
		/obj/item/clothing/glasses,
		/obj/item/ammo_casing/shotgun,
		/obj/item/ammo_magazine,
		/obj/item/reagent_holder/food/snacks/donut/normal,
		/obj/item/reagent_holder/food/snacks/donut/jelly,
		/obj/item/melee/baton,
		/obj/item/gun/energy/taser,
		/obj/item/clothing/glasses/hud/security,
		/obj/item/flashlight,
		/obj/item/pda,
		/obj/item/radio/headset,
		/obj/item/melee,
		/obj/item/taperoll/police,
		/obj/item/gun/energy/taser
	)

/datum/storage/belt/soulstone
	storage_slots = 6
	can_hold = list(
		/obj/item/soulstone
	)

/datum/storage/belt/champion
	storage_slots = 1
	can_hold = list(
		/obj/item/clothing/mask/luchador
	)

/datum/storage/belt/security/tactical
	storage_slots = 9
	can_hold = list(
		/obj/item/grenade/flashbang,
		/obj/item/reagent_holder/spray/pepper,
		/obj/item/handcuffs,
		/obj/item/flash,
		/obj/item/clothing/glasses,
		/obj/item/ammo_casing/shotgun,
		/obj/item/ammo_magazine,
		/obj/item/reagent_holder/food/snacks/donut/normal,
		/obj/item/reagent_holder/food/snacks/donut/jelly,
		/obj/item/melee/baton,
		/obj/item/gun/energy/taser,
		/obj/item/clothing/glasses/hud/security,
		/obj/item/flashlight,
		/obj/item/pda,
		/obj/item/radio/headset,
		/obj/item/melee
	)

/datum/storage/belt/archaeology
	can_hold = list(
		/obj/item/storage/box/samplebags,
		/obj/item/core_sampler,
		/obj/item/beacon_locator,
		/obj/item/radio/beacon,
		/obj/item/relay_device,
		/obj/item/measuring_tape,
		/obj/item/flashlight,
		/obj/item/pickaxe,
		/obj/item/depth_scanner,
		/obj/item/camera,
		/obj/item/paper,
		/obj/item/photo,
		/obj/item/folder,
		/obj/item/pen,
		/obj/item/folder,
		/obj/item/clipboard,
		/obj/item/anodevice,
		/obj/item/clothing/glasses,
		/obj/item/wrench,
		/obj/item/storage/box/excavation,
		/obj/item/anobattery
	)