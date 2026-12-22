#if !defined(CURRENT_MAP_DATUM)

	#include "tgstation2-hypatia-1.dmm"
	#include "tgstation2-hypatia-3.dmm"
	#include "tgstation2-hypatia-4.dmm"
	#include "tgstation2-hypatia-5.dmm"
	#include "tgstation2-hypatia-6.dmm"

	#define CURRENT_MAP_DATUM /datum/map/tgstation2_hypatia

#else

	#warn A map has already been included, ignoring tgstation2_hypatia.

#endif

/datum/map/tgstation2_hypatia
	name = "tgstation2-hypatia"
	station_name = "NSS Hypatia"
	short_name = "Hypatia"

	// This has to match the order of the includes above.
	levels = list(
		/datum/map_level/hypatia/station,
		/datum/map_level/hypatia/satellite,
		/datum/map_level/hypatia/engineering_outpost,
		/datum/map_level/hypatia/asteroid,
		/datum/map_level/hypatia/empty_space
	)

	ruins = list(
		/datum/map_template/ruin/derelict,
		/datum/map_template/ruin/dj_station,
		/datum/map_template/ruin/white_ship
	)

// The space travel weights were originally 30 for the satellite and 70 for the derelict.
// Spacing should be a reliable method of getting rid of a body -- Urist.
// Go away Urist, I'm restoring this to the longer list. ~Errorage
/datum/map_level/hypatia/station
	name = "Station"
	flags = MAP_LEVEL_FLAG_STATION | MAP_LEVEL_FLAG_CONTACT | MAP_LEVEL_FLAG_PLAYER
	space_travel_weight = 5

/datum/map_level/hypatia/satellite
	name = "Telecommunications Satellite"
	flags = MAP_LEVEL_FLAG_CONTACT | MAP_LEVEL_FLAG_PLAYER | MAP_LEVEL_FLAG_TELECOMS | MAP_LEVEL_FLAG_DEEP_SPACE | MAP_LEVEL_FLAG_RUINS
	space_travel_weight = 10

/datum/map_level/hypatia/engineering_outpost
	name = "Engineering Outpost"
	flags = MAP_LEVEL_FLAG_CONTACT | MAP_LEVEL_FLAG_PLAYER | MAP_LEVEL_FLAG_RUINS
	space_travel_weight = 15

/datum/map_level/hypatia/asteroid
	name = "Asteroid"
	flags = MAP_LEVEL_FLAG_CONTACT | MAP_LEVEL_FLAG_PLAYER | MAP_LEVEL_FLAG_MINING
	space_travel_weight = 10

/datum/map_level/hypatia/empty_space
	name = "Empty Space"
	flags = MAP_LEVEL_FLAG_PLAYER | MAP_LEVEL_FLAG_EMPTY | MAP_LEVEL_FLAG_RUINS
	space_travel_weight = 60

// Just putting this here since it's the best place I can think of.
/obj/structure/sign/hypatia_plaque
	name = "\improper Commissioning Plaque"
	desc = "NSS Hypatia\nA retrofitted G4407-series TG4407-type 'Box'-class station.\nDesigned 2554, commissioned 2555."
	icon_state = "goonplaque"