/obj/effect/vaultspawner
	var/maxX = 6
	var/maxY = 6
	var/minX = 2
	var/minY = 2

/obj/effect/vaultspawner/New(turf/location, lX = minX, uX = maxX, lY = minY, uY = maxY, type = null)
	. = ..()
	if(!type)
		type = pick("sandstone", "rock", "alien")

	var/lowBoundX = location.x
	var/lowBoundY = location.y

	var/hiBoundX = location.x + rand(lX, uX)
	var/hiBoundY = location.y + rand(lY, uY)

	var/z = location.z

	for(var/i in lowBoundX to hiBoundX)
		for(var/j in lowBoundY to hiBoundY)
			var/turf/T = locate(i, j, z)
			if(i == lowBoundX || i == hiBoundX || j == lowBoundY || j == hiBoundY)
				T.change_turf(/turf/closed/wall/vault, type)
			else
				T.change_turf(/turf/open/floor/vault, type)

	qdel(src)