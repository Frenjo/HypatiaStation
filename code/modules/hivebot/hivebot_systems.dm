/*
 * Hivebot Systems
 *
 * Everything that a mainframe has forgotten how to do. Each one becomes available once it's been awake for long enough, and is then
 * recovered while the mainframe has power. Only one can be recovered at a time, but the others keep their progress.
 * TODO: Only Self-Repair, Network Relay, Long Range Signals, Solar Power and Power Tapping do anything so far, apart from each one's circuit.
 */
#define HIVEBOT_REPAIR_RATE (10 / (1 MINUTE)) // How much damage Self-Repair fixes.
#define HIVEBOT_RECOVERY_POWER (4 KILOWATTS) // How many watts recovering a system uses.

/decl/hivebot_system
	var/name = "System"
	var/description = null
	var/available_time = 0 // How long the mainframe has to be awake for first.
	var/recovery_time = 5 MINUTES // How long this takes to recover.
	var/alist/circuit_tech = null // The origin_tech of this system's circuit.

/decl/hivebot_system/self_repair
	name = "Self-Repair"
	description = "The mainframe slowly repairs itself while it has power, and the hivebot recharger repairs whoever is inside."
	recovery_time = 4 MINUTES
	circuit_tech = alist(/decl/tech/materials = 5)

/decl/hivebot_system/network_relay
	name = "Network Relay"
	description = "You can build the hivebot relay."
	available_time = 5 MINUTES
	circuit_tech = alist(/decl/tech/magnets = 4)

/decl/hivebot_system/fabrication
	name = "Fabrication"
	description = "You can build the fabricator."
	available_time = 5 MINUTES
	circuit_tech = alist(/decl/tech/engineering = 5)

/decl/hivebot_system/autonomy
	name = "Autonomy"
	description = "You can activate autonomy in hivebots from the fabricator, which gives them minds of their own."
	available_time = 7.5 MINUTES
	recovery_time = 4 MINUTES
	circuit_tech = alist(/decl/tech/programming = 5)

/decl/hivebot_system/sanitation
	name = "Sanitation"
	description = "Hivebots can pick the janitor model."
	available_time = 10 MINUTES
	recovery_time = 2 MINUTES
	circuit_tech = alist(/decl/tech/biotech = 3)

/decl/hivebot_system/radar
	name = "Radar"
	description = "You can build the radar."
	available_time = 10 MINUTES
	circuit_tech = alist(/decl/tech/magnets = 3, /decl/tech/programming = 3)

/decl/hivebot_system/long_range_signals
	name = "Long Range Signals"
	description = "You can build the array, which is needed to call home."
	available_time = 15 MINUTES
	recovery_time = 8 MINUTES
	circuit_tech = alist(/decl/tech/bluespace = 4)

/decl/hivebot_system/warping
	name = "Warping"
	description = "You can build the warp beacon."
	available_time = 15 MINUTES
	circuit_tech = alist(/decl/tech/power_storage = 5)

/decl/hivebot_system/fortification
	name = "Fortification"
	description = "Engineering hivebots can lay hivebot plating, and build hivebot walls and doors. Hivebots can pick the strong model."
	available_time = 15 MINUTES
	circuit_tech = alist(/decl/tech/materials = 4, /decl/tech/engineering = 4)

/decl/hivebot_system/solar_power
	name = "Solar Power"
	description = "You can build up to four solar panels."
	available_time = 20 MINUTES
	recovery_time = 6 MINUTES
	circuit_tech = alist(/decl/tech/power_storage = 4)

/decl/hivebot_system/power_tapping
	name = "Power Tapping"
	description = "You can build the hivebot power tap, which draws power from the crew's cables."
	available_time = 20 MINUTES
	recovery_time = 8 MINUTES
	circuit_tech = alist(/decl/tech/syndicate = 3)

/decl/hivebot_system/neural_links
	name = "Neural Links"
	description = "The mainframe can make implants for people and links for robots, which connect them to the hive."
	available_time = 20 MINUTES
	recovery_time = 6 MINUTES
	circuit_tech = alist(/decl/tech/biotech = 5)

/decl/hivebot_system/wider_control
	name = "Wider Control"
	description = "The hive can have one more hivebot, and hivebots can pick the coordinator model."
	available_time = 20 MINUTES
	recovery_time = 8 MINUTES
	circuit_tech = alist(/decl/tech/magnets = 5, /decl/tech/programming = 5)

/decl/hivebot_system/defence
	name = "Defence"
	description = "Hivebots can pick the security model."
	available_time = 25 MINUTES
	recovery_time = 8 MINUTES
	circuit_tech = alist(/decl/tech/combat = 5)

/*
 * Recovering
 */
/datum/hivebot_hive
	var/awake_time = 0 // How long our mainframe has been awake for in total.
	var/last_systems_update = 0
	var/decl/hivebot_system/recovering_system = null
	var/alist/system_progress = alist() // How long each type of system has been recovered for.
	var/list/made_circuits = list() // The types of system that we've made a circuit for.

// Returns TRUE if we've recovered a type of system.
/datum/hivebot_hive/proc/has_system(system_type)
	var/decl/hivebot_system/system = GET_DECL_INSTANCE(system_type)
	return system_progress[system_type] >= system.recovery_time

// Returns TRUE if we've been awake for long enough to recover a system.
/datum/hivebot_hive/proc/is_system_available(decl/hivebot_system/system)
	return awake_time >= system.available_time

// Returns TRUE if our mainframe is getting all of the power that it needs.
/datum/hivebot_hive/proc/has_full_power()
	var/datum/component/hivebot_node/node = mainframe?.get_component(/datum/component/hivebot_node)
	return !!node?.has_power

// Called whenever our mainframe processes, even if it's dormant.
/datum/hivebot_hive/proc/update_systems()
	var/elapsed = world.time - last_systems_update
	last_systems_update = world.time
	update_call(elapsed)
	purpose?.update(src, elapsed)
	var/has_power = has_full_power()
	if(has_power && has_system(/decl/hivebot_system/self_repair))
		repair_silicon(mainframe, elapsed)

	update_recovery_power()
	if(!mainframe.is_awake())
		return
	awake_time += elapsed
	if(isnull(recovering_system) || !has_power)
		return
	system_progress[recovering_system.type] += elapsed
	if(has_system(recovering_system.type))
		system_progress[recovering_system.type] = recovering_system.recovery_time
		tell_player(SPAN_NOTICE("You remember something: <b>[recovering_system.name]</b>. [recovering_system.description]"))
		recovering_system = null
		update_recovery_power()

// Starts recovering a system, which stops any other. Returns TRUE if successful.
/datum/hivebot_hive/proc/recover_system(decl/hivebot_system/system)
	if(has_system(system.type) || !is_system_available(system))
		return FALSE
	recovering_system = system
	return TRUE

// Recovering a system is the only thing that the mainframe needs any more power for.
/datum/hivebot_hive/proc/update_recovery_power()
	var/datum/component/hivebot_node/node = mainframe.get_component(/datum/component/hivebot_node)
	node.demand = (isnotnull(recovering_system) && mainframe.is_awake()) ? HIVEBOT_RECOVERY_POWER : 0

// Repairs something with Self-Repair, dents first and then burns.
/datum/hivebot_hive/proc/repair_silicon(mob/living/silicon/target, elapsed, multiplier = 1)
	var/amount = HIVEBOT_REPAIR_RATE * elapsed * multiplier
	if(target.getBruteLoss())
		target.heal_organ_damage(amount, 0)
	else if(target.getFireLoss())
		target.heal_organ_damage(0, amount)

/*
 * Hivebot Circuits
 *
 * A mainframe can make one of these for each system that it's recovered, which scientists can analyse to raise their research levels.
 */
/obj/item/hivebot_circuit
	name = "hivebot circuit"
	desc = "A crude circuit board, without any manufacturer's markings."
	icon = 'icons/obj/items/module.dmi'
	icon_state = "id_mod"
	item_state = "electronic"
	color = "#b5b56a"

	w_class = WEIGHT_CLASS_SMALL

/obj/item/hivebot_circuit/New(loc, decl/hivebot_system/system)
	. = ..()
	if(isnotnull(system))
		name = "hivebot [lowertext(system.name)] circuit"
		origin_tech = system.circuit_tech

/datum/hivebot_hive
	var/static/alist/circuit_cost = alist(/decl/material/steel = 2 MATERIAL_SHEETS, /decl/material/glass = 2 MATERIAL_SHEETS)

// Makes a system's only circuit. Returns the circuit, or null if we can't.
/datum/hivebot_hive/proc/make_circuit(decl/hivebot_system/system)
	RETURN_TYPE(/obj/item/hivebot_circuit)

	if(isnull(get_dispenser()) || !has_system(system.type) || (system.type in made_circuits) || !use_materials(circuit_cost))
		return null
	made_circuits.Add(system.type)
	return dispense(/obj/item/hivebot_circuit, system)

#undef HIVEBOT_REPAIR_RATE
#undef HIVEBOT_RECOVERY_POWER