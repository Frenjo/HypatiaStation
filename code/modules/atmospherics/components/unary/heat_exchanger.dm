/obj/machinery/atmospherics/unary/heat_exchanger
	icon = 'icons/obj/atmospherics/heat_exchanger.dmi'
	icon_state = "intact"
	density = TRUE

	name = "heat exchanger"
	desc = "Exchanges heat between two input gases. Setup for fast heat transfer"

	var/obj/machinery/atmospherics/unary/heat_exchanger/partner = null
	var/update_cycle

	unwrenchable = TRUE

/obj/machinery/atmospherics/unary/heat_exchanger/update_icon()
	if(node)
		icon_state = "intact"
	else
		icon_state = "exposed"

/obj/machinery/atmospherics/unary/heat_exchanger/atmos_initialise()
	. = ..()
	if(isnull(partner))
		var/partner_connect = turn(dir, 180)

		for(var/obj/machinery/atmospherics/unary/heat_exchanger/target in get_step(src, partner_connect))
			if(target.dir & get_dir(src, target))
				partner = target
				partner.partner = src
				break

/obj/machinery/atmospherics/unary/heat_exchanger/process()
	..()
	if(isnull(partner))
		return 0

	if(!global.PCair || global.PCair.current_cycle <= update_cycle)
		return 0

	update_cycle = global.PCair.current_cycle
	partner.update_cycle = global.PCair.current_cycle

	var/air_heat_capacity = air_contents.heat_capacity()
	var/other_air_heat_capacity = partner.air_contents.heat_capacity()
	var/combined_heat_capacity = other_air_heat_capacity + air_heat_capacity

	var/old_temperature = air_contents.temperature
	var/other_old_temperature = partner.air_contents.temperature

	if(combined_heat_capacity > 0)
		var/combined_energy = partner.air_contents.temperature * other_air_heat_capacity + air_heat_capacity * air_contents.temperature

		var/new_temperature = combined_energy/combined_heat_capacity
		air_contents.temperature = new_temperature
		partner.air_contents.temperature = new_temperature

	if(isnotnull(network))
		if(abs(old_temperature - air_contents.temperature) > 1)
			network.update = TRUE

	if(isnotnull(partner.network))
		if(abs(other_old_temperature - partner.air_contents.temperature) > 1)
			partner.network.update = TRUE

	return 1