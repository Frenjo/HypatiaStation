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

	var/external_type = null // The kind of part that fits us, which includes its subtypes. This is also what most new robots have.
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
		component_part.on_fit(owner)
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
		component_part.on_remove(owner)
	if(installed == ROBOT_COMPONENT_INSTALLED)
		uninstall()
	installed = ROBOT_COMPONENT_UNINSTALLED
	wrapped = null

/datum/robot_component/proc/install()
/datum/robot_component/proc/uninstall()

/datum/robot_component/proc/destroy()
	var/obj/item/broken_device/remains = new /obj/item/broken_device()
	var/obj/item/robot_part/component/part = get_part()
	if(isnotnull(part))
		part.on_remove(owner)
		remains.icon_state = part.broken_icon_state
	if(wrapped)
		qdel(wrapped)

	wrapped = remains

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

/datum/robot_component/armour/take_damage(brute, electronics, sharp, edge)
	var/obj/item/robot_part/component/armour/plating = get_part()
	if(istype(plating))
		brute *= 1 - plating.damage_blocked
		electronics *= 1 - plating.damage_blocked
	return ..()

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

/*
 * Returns how much our parts and VTEC systems change our movement delay.
 *
 * Anything which slows us down always counts in full, but there's a limit to how much faster we can get.
 */
/mob/living/silicon/robot/proc/get_parts_movement_delay()
	. = max(speed, 0)
	var/bonus = min(speed, 0)
	for(var/component_name in components)
		var/datum/robot_component/component = components[component_name]
		var/part_delay = component.get_part()?.movement_delay
		if(part_delay > 0)
			. += part_delay
		else if(part_delay < 0 && is_component_functioning(component_name))
			bonus += part_delay
	. += max(bonus, -ROBOT_MAX_SPEED_BONUS)

// Returns the type of part that we have in one of our slots when we're created.
/mob/living/silicon/robot/proc/get_starting_part_type(component_name)
	if(component_name == ROBOT_SLOT_ARMOUR && isnotnull(frame_type::starting_armour_type))
		return frame_type::starting_armour_type
	var/datum/robot_component/component = components[component_name]
	return component.external_type

// Leaves any parts that we didn't start with on the floor, for when we're being taken apart.
/mob/living/silicon/robot/proc/drop_fitted_parts(turf/location)
	for(var/component_name in components)
		var/datum/robot_component/component = components[component_name]
		var/obj/item/robot_part/component/part = component.get_part()
		if(isnull(part) || part.type == get_starting_part_type(component_name))
			continue
		component.remove()
		part.forceMove(location)

// Returns the part which decides whether we can use robot talk or a hive's trinary, or null if it isn't working.
/mob/living/silicon/robot/proc/get_binary_link()
	RETURN_TYPE(/obj/item/robot_part/component/binary_communication_device)

	if(!is_component_functioning(ROBOT_SLOT_BINARY_LINK))
		return null
	var/datum/robot_component/component = components[ROBOT_SLOT_BINARY_LINK]
	return component.get_part()

// Makes sure that we know the language that our link is for. We don't forget the other one, or we'd end up saying things out loud instead.
/mob/living/silicon/robot/proc/learn_link_language()
	var/datum/robot_component/component = components?[ROBOT_SLOT_BINARY_LINK] // New robots have a model before they have any components.
	var/obj/item/robot_part/component/binary_communication_device/link = component?.get_part()
	if(isnotnull(link))
		add_language(link.language_type)

/obj/item/broken_device
	name = "broken component"
	icon = 'icons/obj/items/robot_component.dmi'
	icon_state = "broken"

/*
 * Robot Parts
 *
 * The things which fit into a robot's slots.
 * Their sprites are originally from Polaris under CC BY-SA 3.0, the binary link and radio are by Belsima and the rest are by Atlantiscze.
 */
/obj/item/robot_part/component
	icon = 'icons/obj/items/robot_component.dmi'
	icon_state = "working"
	matter_amounts = /datum/design/robofab/robot_component::materials

	var/max_damage = 30 // How much damage we can take before breaking. Some robots change this, see get_component_max_damage().
	var/energy_consumption = 0 // How much power we use while we're switched on.
	var/movement_delay = 0 // How much we slow a robot down by, or speed it up by if this is negative.
	var/broken_icon_state = "broken" // What our remains look like when we break.
	var/brute_damage = 0 // How damaged we were when we were taken out of a robot.
	var/electronics_damage = 0

// Called after we're put into a robot.
/obj/item/robot_part/component/proc/on_fit(mob/living/silicon/robot/robby)
	return

// Called when we're taken out of a robot, when we break, or when the robot's deleted.
/obj/item/robot_part/component/proc/on_remove(mob/living/silicon/robot/robby)
	return

/*
 * Binary Communication Device
 *
 * There's another version of this which hivebots use, see hivebot_link.dm.
 */
/obj/item/robot_part/component/binary_communication_device
	name = "binary communication device"
	icon_state = "binary_link"

	broken_icon_state = "binary_link_broken"

	var/language_type = /decl/language/binary // The channel that robots can use while they have us.

/obj/item/robot_part/component/binary_communication_device/on_fit(mob/living/silicon/robot/robby)
	. = ..()
	robby.add_language(language_type)

/*
 * Actuators
 */
/obj/item/robot_part/component/actuator
	name = "actuator"
	icon_state = "actuator"

	max_damage = 50
	energy_consumption = 2
	broken_icon_state = "actuator_broken"

/obj/item/robot_part/component/actuator/high_speed
	name = "high-speed actuator"
	desc = "It moves a robot faster than usual, but it uses more power and breaks more easily."
	icon_state = "actuator_fast"
	matter_amounts = /datum/design/robofab/robot_component/high_speed_actuator::materials

	max_damage = 35
	energy_consumption = 6
	movement_delay = -0.4

/obj/item/robot_part/component/actuator/reinforced
	name = "reinforced actuator"
	desc = "It takes a lot to break this, but it's a little slower than usual."
	icon_state = "actuator_strong"
	matter_amounts = /datum/design/robofab/robot_component/reinforced_actuator::materials

	max_damage = 90
	movement_delay = 0.2

/*
 * Armour Plating
 */
/obj/item/robot_part/component/armour
	name = "armour plating"
	icon_state = "armour"

	max_damage = 60
	broken_icon_state = "armour_broken"

	var/damage_blocked = 0 // How much damage we stop completely, from 0 to 1.

/obj/item/robot_part/component/armour/light
	name = "light armour plating"
	desc = "Thinner plating with holes cut in it to save weight, for robots which would rather not be hit at all."
	icon_state = "armour_light"
	matter_amounts = /datum/design/robofab/robot_component/light_armour::materials

	max_damage = 40
	movement_delay = -0.2

/obj/item/robot_part/component/armour/heavy
	name = "heavy armour plating"
	desc = "Thick plating which shrugs off some of every hit, but it weighs a robot down."
	icon_state = "armour_heavy"
	matter_amounts = /datum/design/robofab/robot_component/heavy_armour::materials

	max_damage = 90
	movement_delay = 0.4
	damage_blocked = 0.2

/*
 * Cameras
 */
/obj/item/robot_part/component/camera
	name = "camera"
	icon_state = "camera"

	max_damage = 40
	energy_consumption = 1
	broken_icon_state = "camera_broken"

/obj/item/robot_part/component/camera/night_vision
	name = "night vision camera"
	desc = "It lets a robot see in the dark, but it uses more power and breaks more easily than a normal camera."
	icon_state = "camera_night"
	matter_amounts = /datum/design/robofab/robot_component/night_vision_camera::materials

	max_damage = 30
	energy_consumption = 4

	var/datum/action/robot_sight/night/night_vision = null

/obj/item/robot_part/component/camera/night_vision/New()
	. = ..()
	night_vision = new /datum/action/robot_sight/night(src)

/obj/item/robot_part/component/camera/night_vision/Destroy()
	QDEL_NULL(night_vision)
	return ..()

/obj/item/robot_part/component/camera/night_vision/on_fit(mob/living/silicon/robot/robby)
	. = ..()
	night_vision.grant(robby)

/obj/item/robot_part/component/camera/night_vision/on_remove(mob/living/silicon/robot/robby)
	. = ..()
	night_vision.remove()

/obj/item/robot_part/component/diagnosis_unit
	name = "diagnosis unit"
	icon_state = "diagnosis_unit"

	energy_consumption = 1
	broken_icon_state = "diagnosis_unit_broken"

/obj/item/robot_part/component/radio
	name = "radio"
	icon_state = "radio"

	max_damage = 40
	energy_consumption = 1
	broken_icon_state = "radio_broken"