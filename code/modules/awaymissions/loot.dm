/obj/effect/spawner/lootdrop
	icon = 'icons/hud/screen1.dmi'
	icon_state = "x2"

	var/lootcount = 1		//how many items will be spawned
	var/lootdoubles = 0		//if the same item can be spawned twice
	var/loot = ""			//a list of possible items to spawn- a string of paths

/obj/effect/spawner/lootdrop/initialise()
	. = ..()
	var/list/things = params2list(loot)

	if(length(things))
		for(var/i = lootcount, i > 0, i--)
			if(!length(things))
				break

			var/loot_spawn = pick(things)
			var/loot_path = text2path(loot_spawn)

			// Invalid paths are removed so they can't be picked again, as are valid ones if we can't spawn the same item twice.
			if(!loot_path || !lootdoubles)
				things.Remove(loot_spawn)
			if(!loot_path)
				continue

			new loot_path(GET_TURF(src))
	return INITIALISE_QDEL