// TODO: remove the robot.mmi and robot.cell variables and completely rely on the robot component system

/*
 * Robot Component
 *
 * One of a robot's slots, which holds a part. How tough the part is and how much power it uses both come from the part itself.
 */
/datum/robot_component
	var/name
	var/installed = ROBOT_COMPONENT_UNINSTALLED
	var/powered = FALSE
	var/toggleable = TRUE
	var/toggled = TRUE
	var/brute_damage = 0
	var/electronics_damage = 0
	var/max_damage = 0 // How much damage we can take when we're holding something that isn't a robot part, such as a power cell.
	var/mob/living/silicon/robot/owner

	var/external_type = null // The kind of part that fits us, which includes its subtypes. This is also what new robots have.
	var/obj/item/wrapped = null // The wrapped device(e.g. radio), only set if external_type isn't null.

/datum/robot_component/New(mob/living/silicon/robot/robby)
	owner = robby

// Returns the part inside of us, or null if it's missing, broken or isn't a robot part.
/datum/robot_component/proc/get_part()
	RETURN_TYPE(/obj/item/robot_part/component)

	return istype(wrapped, /obj/item/robot_part/component) ? wrapped : null

// Returns what we should be called, which is the name of our part if we have one.
/datum/robot_component/proc/get_display_name()
	return get_part()?.name || name

// Returns how much damage we can take before breaking.
/datum/robot_component/proc/get_max_damage()
	return owner.get_component_max_damage(src)

// Returns how much power we use.
/datum/robot_component/proc/get_energy_consumption()
	return get_part()?.energy_consumption || 0

// Puts a part into us, which brings any damage that it already has.
/datum/robot_component/proc/insert(obj/item/part)
	installed = ROBOT_COMPONENT_INSTALLED
	wrapped = part
	var/obj/item/robot_part/component/component_part = part
	if(istype(component_part))
		brute_damage = component_part.brute_damage
		electronics_damage = component_part.electronics_damage
	else if(brute_damage + electronics_damage >= get_max_damage()) // Power cells don't have their own damage, but this has replaced a broken one.
		brute_damage = 0
		electronics_damage = 0
	install()

// Leaves our damage on the part that's being taken out of us.
/datum/robot_component/proc/remove()
	var/obj/item/robot_part/component/component_part = wrapped
	if(istype(component_part))
		component_part.brute_damage = brute_damage
		component_part.electronics_damage = electronics_damage
	if(installed == ROBOT_COMPONENT_INSTALLED)
		uninstall()
	installed = ROBOT_COMPONENT_UNINSTALLED
	wrapped = null

/datum/robot_component/proc/install()
/datum/robot_component/proc/uninstall()

/datum/robot_component/proc/destroy()
	if(wrapped)
		qdel(wrapped)

	wrapped = new /obj/item/broken_device()

	// The thing itself isn't there anymore, but some fried remains are.
	installed = ROBOT_COMPONENT_BROKEN
	uninstall()

/datum/robot_component/proc/take_damage(brute, electronics, sharp, edge)
	if(installed != ROBOT_COMPONENT_INSTALLED)
		return

	brute_damage += brute
	electronics_damage += electronics

	if(brute_damage + electronics_damage >= get_max_damage())
		destroy()

/datum/robot_component/proc/heal_damage(brute, electronics)
	if(installed != ROBOT_COMPONENT_INSTALLED)
		// If it's not installed, can't repair it.
		return 0

	brute_damage = max(0, brute_damage - brute)
	electronics_damage = max(0, electronics_damage - electronics)

/datum/robot_component/proc/is_powered()
	return (installed == ROBOT_COMPONENT_INSTALLED) && (brute_damage + electronics_damage < get_max_damage()) && (!get_energy_consumption() || powered)

/datum/robot_component/proc/update_power_state()
	if(!toggled)
		powered = FALSE
		return
	var/energy_consumption = get_energy_consumption()
	if(isnotnull(owner.cell) && owner.cell.charge >= energy_consumption)
		owner.cell.use(energy_consumption)
		powered = TRUE
	else
		powered = FALSE

/datum/robot_component/armour
	name = "armour plating"
	toggleable = FALSE
	external_type = /obj/item/robot_part/component/armour

/datum/robot_component/actuator
	name = "actuator"
	external_type = /obj/item/robot_part/component/actuator

//A fixed and much cleaner implementation of /tg/'s special snowflake code.
/datum/robot_component/actuator/is_powered()
	return (installed == ROBOT_COMPONENT_INSTALLED) && (brute_damage + electronics_damage < get_max_damage())

/datum/robot_component/cell
	name = "power cell"
	toggleable = FALSE
	max_damage = 50

/datum/robot_component/cell/destroy()
	..()
	owner.cell = null

/datum/robot_component/radio
	name = "radio"
	external_type = /obj/item/robot_part/component/radio

/datum/robot_component/binary_communication
	name = "binary communication device"
	external_type = /obj/item/robot_part/component/binary_communication_device

/datum/robot_component/camera
	name = "camera"
	external_type = /obj/item/robot_part/component/camera

/datum/robot_component/diagnosis_unit
	name = "self-diagnosis unit"
	external_type = /obj/item/robot_part/component/diagnosis_unit

/mob/living/silicon/robot/proc/initialize_components()
	// This only initializes the components, it doesn't set them to installed.
	components = list(
		ROBOT_SLOT_ACTUATOR = new /datum/robot_component/actuator(src),
		ROBOT_SLOT_RADIO = new /datum/robot_component/radio(src),
		ROBOT_SLOT_CELL = new /datum/robot_component/cell(src),
		ROBOT_SLOT_DIAGNOSIS_UNIT = new /datum/robot_component/diagnosis_unit(src),
		ROBOT_SLOT_CAMERA = new /datum/robot_component/camera(src),
		ROBOT_SLOT_BINARY_LINK = new /datum/robot_component/binary_communication(src),
		ROBOT_SLOT_ARMOUR = new /datum/robot_component/armour(src)
	)

/mob/living/silicon/robot/proc/is_component_functioning(module_name)
	var/datum/robot_component/C = components[module_name]
	return isnotnull(C) && C.installed == ROBOT_COMPONENT_INSTALLED && C.toggled && C.is_powered()

// Returns how much damage one of our components can take before breaking.
/mob/living/silicon/robot/proc/get_component_max_damage(datum/robot_component/component)
	var/obj/item/robot_part/component/part = component.get_part()
	return isnotnull(part) ? part.max_damage : component.max_damage

/obj/item/broken_device
	name = "broken component"
	icon = 'icons/obj/items/robot_component.dmi'
	icon_state = "broken"

/obj/item/robot_part/component
	icon = 'icons/obj/items/robot_component.dmi'
	icon_state = "working"
	matter_amounts = /datum/design/robofab/robot_component::materials

	var/max_damage = 30 // How much damage we can take before breaking. Some robots change this, see get_component_max_damage().
	var/energy_consumption = 0 // How much power we use while we're switched on.
	var/brute_damage = 0 // How damaged we were when we were taken out of a robot.
	var/electronics_damage = 0

// TODO: actual icons ;)
/obj/item/robot_part/component/binary_communication_device
	name = "binary communication device"

/obj/item/robot_part/component/actuator
	name = "actuator"

	max_damage = 50
	energy_consumption = 2

/obj/item/robot_part/component/armour
	name = "armour plating"

	max_damage = 60

/obj/item/robot_part/component/camera
	name = "camera"

	max_damage = 40
	energy_consumption = 1

/obj/item/robot_part/component/diagnosis_unit
	name = "diagnosis unit"

	energy_consumption = 1

/obj/item/robot_part/component/radio
	name = "radio"

	max_damage = 40
	energy_consumption = 1