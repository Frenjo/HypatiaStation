/obj/machinery/door/airlock/gold
	name = "Gold Airlock"
	icon = 'icons/obj/doors/station/mineral_base.dmi'
	door_colour = "#9f891f"
	trim_colour = "#d8b92b"
	stripe_colour = "#756517"
	stripe_highlight_colour = "#ac9522"
	stripe_base = "groove"
	overlays_file = 'icons/obj/doors/station/mineral_overlays.dmi'
	mineral = /decl/material/gold

/obj/machinery/door/airlock/silver
	name = "Silver Airlock"
	icon = 'icons/obj/doors/station/mineral_base.dmi'
	door_colour = "#c9c9c9"
	trim_colour = "#f1f1f1"
	stripe_colour = "#b4b4b4"
	stripe_highlight_colour = "#d1d1d1"
	stripe_base = "groove"
	overlays_file = 'icons/obj/doors/station/mineral_overlays.dmi'
	mineral = /decl/material/silver

/obj/machinery/door/airlock/diamond
	name = "Diamond Airlock"
	icon = 'icons/obj/doors/station/mineral_base.dmi'
	door_colour = "#4ab4b4"
	trim_colour = "#a5e9e9"
	stripe_colour = "#2b6868"
	stripe_highlight_colour = "#3d9191"
	stripe_base = "groove"
	overlays_file = 'icons/obj/doors/station/mineral_overlays.dmi'
	mineral = /decl/material/diamond

/obj/machinery/door/airlock/uranium
	name = "Uranium Airlock"
	desc = "And they said I was crazy."
	icon = 'icons/obj/doors/station/mineral_base.dmi'
	door_colour = "#0e2c03"
	trim_colour = "#2f6213"
	stripe_colour = "#001a0e"
	stripe_highlight_colour = "#1b4008"
	stripe_base = "groove"
	overlays_file = 'icons/obj/doors/station/mineral_overlays.dmi'
	mineral = /decl/material/uranium

	var/last_event = 0

/obj/machinery/door/airlock/uranium/process()
	if(world.time > last_event + 20)
		if(prob(50))
			radiate()
		last_event = world.time

/obj/machinery/door/airlock/uranium/proc/radiate()
	for(var/mob/living/L in range (3, src))
		L.apply_effect(15, IRRADIATE, 0)

/obj/machinery/door/airlock/plasma
	name = "Plasma Airlock"
	desc = "No way this can end badly."
	icon = 'icons/obj/doors/station/mineral_base.dmi'
	door_colour = "#65217b"
	trim_colour = "#982db3"
	stripe_colour = "#4b1a5e"
	stripe_highlight_colour = "#7a2490"
	stripe_base = "groove"
	overlays_file = 'icons/obj/doors/station/mineral_overlays.dmi'
	mineral = /decl/material/plasma

/obj/machinery/door/airlock/plasma/fire_act(datum/gas_mixture/air, exposed_temperature, exposed_volume)
	if(exposed_temperature > 300)
		PlasmaBurn(exposed_temperature)

/obj/machinery/door/airlock/plasma/proc/ignite(exposed_temperature)
	if(exposed_temperature > 300)
		PlasmaBurn(exposed_temperature)

/obj/machinery/door/airlock/plasma/proc/PlasmaBurn(temperature)
	for(var/turf/open/floor/target_tile in RANGE_TURFS(src, 2))
		target_tile.assume_gas(/decl/xgm_gas/plasma, 35, 400 + T0C)
		spawn(0)
			target_tile.hotspot_expose(temperature, 400)
	for(var/obj/structure/falsewall/plasma/F in range(3, src))	//Hackish as fuck, but until temperature_expose works, there is nothing I can do -Sieve
		var/turf/T = GET_TURF(F)
		T.change_turf(/turf/closed/wall/plasma)
		qdel(F)
	for(var/turf/closed/wall/plasma/W in RANGE_TURFS(src, 3))
		W.ignite(temperature / 4)	//Added so that you can't set off a massive chain reaction with a small flame
	for(var/obj/machinery/door/airlock/plasma/D in range(3, src))
		D.ignite(temperature / 4)
	new /obj/structure/door_assembly(loc)
	qdel(src)

/obj/machinery/door/airlock/clown
	name = "Bananium Airlock"
	icon = 'icons/obj/doors/station/mineral_base.dmi'
	door_colour = "#ffff00"
	trim_colour = "#bab901"
	stripe_colour = "#898900"
	stripe_highlight_colour = "#e2e200"
	stripe_base = "groove"
	overlays_file = 'icons/obj/doors/station/mineral_overlays.dmi'
	mineral = /decl/material/bananium

	additional_sound_path = 'sound/items/bikehorn.ogg'

/obj/machinery/door/airlock/sandstone
	name = "Sandstone Airlock"
	icon = 'icons/obj/doors/station/mineral_base.dmi'
	door_colour = "#c09a72"
	trim_colour = "#dfbc99"
	stripe_colour = "#b98f63"
	stripe_highlight_colour = "#c6a480"
	stripe_base = "groove"
	overlays_file = 'icons/obj/doors/station/mineral_overlays.dmi'
	mineral = /decl/material/sandstone