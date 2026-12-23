/*
 * Antagonist Bases
 *
 * These are only loaded when somebody needs them, each onto a level of its own.
 */
/datum/map_template/base
	// An area that's only in this base. If the base has a shuttle, this is also where it's docked.
	var/area_path
	var/shuttle_tag

/datum/map_template/base/load(turf/corner)
	. = ..()
	if(. && isnotnull(shuttle_tag))
		var/datum/shuttle/multi_shuttle/shuttle = global.PCshuttle.shuttles[shuttle_tag]
		shuttle.origin = locate(area_path)

// A second copy would share its areas with the first one, which would break its shuttle.
/datum/map_template/base/is_loaded()
	return length(get_area_turfs(area_path)) > 0

// Loads the provided base onto a level of its own, unless it's already been loaded.
/proc/load_base(base_path)
	var/datum/map_template/base/base = new base_path()
	if(!base.is_loaded())
		base.load_on_new_level()

/datum/map_template/base/wizard_den
	name = "wizard's den"
	path = "maps/~templates/bases/wizard_den.dmm"
	area_path = /area/enemy/wizard_station

/datum/map_template/base/vox_skipjack
	name = "vox skipjack"
	path = "maps/~templates/bases/vox_skipjack.dmm"
	area_path = /area/shuttle/vox/start
	shuttle_tag = "Vox Skipjack"

// Both the nuclear operatives and the elite commandos start here.
/datum/map_template/base/syndicate_mothership
	name = "Syndicate mothership"
	path = "maps/~templates/bases/syndicate_mothership.dmm"
	area_path = /area/shuttle/syndicate/mercenary/start
	shuttle_tag = "Mercenary"