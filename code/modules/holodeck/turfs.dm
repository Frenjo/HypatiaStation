// Contains: Holographic Turfs
// Base
/turf/open/floor/holo
	thermal_conductivity = 0

// HOLOFLOOR DOES NOT GIVE A FUCK
/turf/open/floor/holo/attack_tool(obj/item/tool, mob/user)
	SHOULD_CALL_PARENT(FALSE)

	return FALSE

/turf/open/floor/holo/attack_by(obj/item/I, mob/user)
	SHOULD_CALL_PARENT(FALSE)

	return FALSE

/turf/open/floor/holo/burnmix
	name = "burn-mix floor"
	icon_state = "engine"
	initial_gases = list(/decl/xgm_gas/oxygen = 2500, /decl/xgm_gas/plasma = 5000)
	temperature = 370

// Grass
/turf/open/floor/holo/grass
	name = "lush grass"
	icon = 'icons/turf/floors/grass.dmi'
	icon_state = "grass1"
	tile_path = /obj/item/stack/tile/grass

/turf/open/floor/holo/grass/initialise()
	. = ..()
	icon_state = "grass[pick("1", "2", "3", "4")]"
	spawn(4)
		update_icon()
		for(var/direction in GLOBL.cardinal)
			if(isfloorturf(get_step(src, direction)))
				var/turf/open/floor/FF = get_step(src, direction)
				FF.update_icon() //so siding get updated properly