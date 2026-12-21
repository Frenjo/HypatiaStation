/*
 * Hivebot Blueprints
 *
 * What a hive needs to know to build each of its structures. These are next to the structures themselves.
 */
/decl/hivebot_blueprint
	var/obj/machinery/hivebot/structure_type = null
	var/description = null // How the mainframe's window describes the structure.

	var/alist/kit_cost = alist()
	var/unpack_time = 20 SECONDS
	var/max_count = 1 // How many of these a hive can have.
	var/decl/hivebot_system/required_system = null // The type of system that a hive has to recover before it can make these.
	var/needs_cable = FALSE // Whether this has to be unpacked on top of one of the crew's cables.