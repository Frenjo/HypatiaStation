/*
 * Away Missions
 *
 * One of the maps listed in fileList.txt is picked each round and loaded onto a level of its own.
 */
/datum/map_template/away_mission
	name = "away mission"
	level_path = /datum/map_level/away_mission

/datum/map_template/away_mission/New(new_path)
	. = ..()
	path = new_path
	name = "[name] [path]"

// Nobody can get to or from these without the gateway.
/datum/map_level/away_mission
	flags = MAP_LEVEL_FLAG_AWAY

// Called during startup, before the master controller.
/proc/createRandomZlevel()
	to_world(SPAN_DANGER("↪ Searching for away missions..."))

	var/list/possible_maps = list()
	for(var/line in file2list("maps/RandomZLevels/fileList.txt"))
		line = trim(line)
		if(!length(line) || copytext(line, 1, 2) == "#")
			continue
		// Anything after a space is ignored. This can't be made lowercase, as that breaks paths on Linux.
		possible_maps.Add(splittext(line, " ")[1])

	if(!length(possible_maps))
		to_world(SPAN_DANGER("↪ No away missions found."))
		return

	to_world(SPAN_DANGER("↪ Loading away mission..."))
	var/datum/map_template/away_mission/mission = new /datum/map_template/away_mission(pick(possible_maps))
	mission.load_on_new_level()

	for_no_type_check(var/obj/effect/landmark/L, GLOBL.landmark_list)
		if(L.name == "awaystart")
			GLOBL.awaydestinations.Add(L)
	to_world(SPAN_DANGER("↪ Away mission loaded."))