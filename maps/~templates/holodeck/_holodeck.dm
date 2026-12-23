/*
 * Holodeck Programs
 *
 * These are loaded straight onto the holodeck whenever somebody picks one, see code/modules/holodeck/computer.dm.
 * Their maps have to be the same size and shape as the holodeck, and use its area.
 */
/datum/map_template/holodeck
	// Whether this can only be used once the safety protocols are off.
	var/restricted = FALSE

	// Everything that has been made by the current load.
	var/list/atom/movable/created

// Loads this program onto the provided holodeck, returning everything on it that isn't real.
/datum/map_template/holodeck/proc/project(area/special/holodeck/holodeck)
	RETURN_TYPE(/list)

	. = list()
	if(!length(holodeck.turf_list))
		return

	var/turf/corner = holodeck.turf_list[1]
	for_no_type_check(var/turf/T, holodeck.turf_list)
		corner = locate(min(corner.x, T.x), min(corner.y, T.y), T.z)

	created = list()
	load(corner)
	for_no_type_check(var/atom/movable/A, created)
		if(!GC_DESTROYED(A)) // Some things delete themselves when they're initialised, such as floor decals.
			. += A
	created = null

// Holes in the holodeck have to be repaired properly, and it can't project outside of itself.
/datum/map_template/holodeck/can_replace(turf/T)
	return istype(T.loc, /area/special/holodeck) && !isspace(T)

// The floor always has to be new, so that nothing from the last program is left on it.
/datum/map_template/holodeck/load_turf(turf/T, datum/parsed_tile/tile)
	create_with_attributes(tile.turf_path, T, tile.turf_attributes)

/datum/map_template/holodeck/load_movables(turf/T, datum/parsed_tile/tile)
	var/list/already_there = T.contents.Copy()
	..()
	created += T.contents - already_there // This also finds anything made by something else's New(), such as costumes.

/datum/map_template/holodeck/empty_court
	name = "Empty Court"
	path = "maps/~templates/holodeck/empty_court.dmm"

/datum/map_template/holodeck/boxing_court
	name = "Boxing Court"
	path = "maps/~templates/holodeck/boxing_court.dmm"

/datum/map_template/holodeck/basketball_court
	name = "Basketball Court"
	path = "maps/~templates/holodeck/basketball_court.dmm"

/datum/map_template/holodeck/thunderdome_court
	name = "Thunderdome Court"
	path = "maps/~templates/holodeck/thunderdome_court.dmm"

/datum/map_template/holodeck/beach
	name = "Beach"
	path = "maps/~templates/holodeck/beach.dmm"

/datum/map_template/holodeck/desert
	name = "Desert"
	path = "maps/~templates/holodeck/desert.dmm"

/datum/map_template/holodeck/space
	name = "Space"
	path = "maps/~templates/holodeck/space.dmm"

/datum/map_template/holodeck/picnic_area
	name = "Picnic Area"
	path = "maps/~templates/holodeck/picnic_area.dmm"

/datum/map_template/holodeck/snow_field
	name = "Snow Field"
	path = "maps/~templates/holodeck/snow_field.dmm"

/datum/map_template/holodeck/theatre
	name = "Theatre"
	path = "maps/~templates/holodeck/theatre.dmm"

/datum/map_template/holodeck/meeting_hall
	name = "Meeting Hall"
	path = "maps/~templates/holodeck/meeting_hall.dmm"

// What the holodeck looks like when it's turned off.
/datum/map_template/holodeck/plating
	name = "Off"
	path = "maps/~templates/holodeck/plating.dmm"

/datum/map_template/holodeck/burn_test
	name = "Atmospheric Burn Simulation"
	path = "maps/~templates/holodeck/burn_test.dmm"
	restricted = TRUE

/datum/map_template/holodeck/wildlife
	name = "Wildlife Simulation"
	path = "maps/~templates/holodeck/wildlife.dmm"
	restricted = TRUE