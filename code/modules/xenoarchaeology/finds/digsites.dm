/*
 * Digsites
 *
 * Each one is a group of rocks that contain similar archaeological finds, see setup_xenoarch().
 */
/decl/xenoarch_digsite
	var/weight = 0 // How likely this is to be picked.
	var/list/finds = null // The types of /decl/archaeological_find that are here, along with how likely each one is.
	var/can_have_artifacts = TRUE // Whether there can be artifact machinery here too.

/proc/get_random_digsite()
	RETURN_TYPE(/decl/xenoarch_digsite)

	var/static/list/digsite_weights = null
	if(isnull(digsite_weights))
		digsite_weights = list()
		for_no_type_check(var/decl/xenoarch_digsite/digsite, GET_DECL_SUBTYPE_INSTANCES(/decl/xenoarch_digsite))
			digsite_weights[digsite] = digsite.weight
	return pickweight(digsite_weights)

/decl/xenoarch_digsite/garden
	weight = 100
	finds = list(
		/decl/archaeological_find/fossil/plant = 100,
		/decl/archaeological_find/fossil/shell = 25,
		/decl/archaeological_find/fossil = 25,
		/decl/archaeological_find/bear_trap = 5
	)
	can_have_artifacts = FALSE

/decl/xenoarch_digsite/animal
	weight = 95
	finds = list(
		/decl/archaeological_find/fossil = 100,
		/decl/archaeological_find/fossil/shell = 50,
		/decl/archaeological_find/fossil/plant = 50,
		/decl/archaeological_find/bear_trap = 25
	)
	can_have_artifacts = FALSE

/decl/xenoarch_digsite/house
	weight = 90
	finds = list(
		/decl/archaeological_find/bowl = 100,
		/decl/archaeological_find/bowl/urn = 100,
		/decl/archaeological_find/cutlery = 100,
		/decl/archaeological_find/statuette = 100,
		/decl/archaeological_find/instrument = 100,
		/decl/archaeological_find/pen = 100,
		/decl/archaeological_find/lighter = 100,
		/decl/archaeological_find/box = 100,
		/decl/archaeological_find/coin = 75,
		/decl/archaeological_find/unknown = 75,
		/decl/archaeological_find/shard = 50,
		/decl/archaeological_find/rods = 50,
		/decl/archaeological_find/sheets = 25
	)

/decl/xenoarch_digsite/technical
	weight = 85
	finds = list(
		/decl/archaeological_find/sheets = 100,
		/decl/archaeological_find/gas_tank = 100,
		/decl/archaeological_find/beacon = 100,
		/decl/archaeological_find/tool = 100,
		/decl/archaeological_find/stock_part = 100,
		/decl/archaeological_find/shard = 75,
		/decl/archaeological_find/rods = 75,
		/decl/archaeological_find/unknown = 75,
		/decl/archaeological_find/handcuffs = 50,
		/decl/archaeological_find/bear_trap = 50
	)

/decl/xenoarch_digsite/temple
	weight = 80
	finds = list(
		/decl/archaeological_find/cult_robes = 200,
		/decl/archaeological_find/bowl/urn = 100,
		/decl/archaeological_find/bowl = 100,
		/decl/archaeological_find/knife = 100,
		/decl/archaeological_find/crystal = 100,
		/decl/archaeological_find/cult_blade = 75,
		/decl/archaeological_find/soulstone = 50,
		/decl/archaeological_find/unknown = 50,
		/decl/archaeological_find/handcuffs = 25,
		/decl/archaeological_find/bear_trap = 25,
		/decl/archaeological_find/claymore/katana = 10,
		/decl/archaeological_find/claymore = 10,
		/decl/archaeological_find/shard = 10,
		/decl/archaeological_find/rods = 10,
		/decl/archaeological_find/sheets = 10
	)

/decl/xenoarch_digsite/war
	weight = 75
	finds = list(
		/decl/archaeological_find/revolver = 100,
		/decl/archaeological_find/knife = 100,
		/decl/archaeological_find/energy_gun = 75,
		/decl/archaeological_find/claymore/katana = 75,
		/decl/archaeological_find/claymore = 75,
		/decl/archaeological_find/unknown = 50,
		/decl/archaeological_find/cult_robes = 50,
		/decl/archaeological_find/cult_blade = 50,
		/decl/archaeological_find/handcuffs = 25,
		/decl/archaeological_find/bear_trap = 25,
		/decl/archaeological_find/tool = 25
	)