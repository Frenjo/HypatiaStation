/obj/machinery/artifact_scanpad
	name = "anomaly scanner pad"
	desc = "Place things here for scanning."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "tele0"
	anchored = TRUE
	density = FALSE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/anomaly_scanner_pad

/obj/machinery/artifact_scanpad/Destroy()
	for(var/obj/machinery/artifact_analyser/analyser in orange(1, src))
		if(analyser.owned_scanner == src)
			analyser.owned_scanner = null
	for(var/obj/machinery/artifact_harvester/harvester in orange(1, src))
		if(harvester.owned_scanner == src)
			harvester.owned_scanner = null
	return ..()

// Returns a scanner pad next to this machine, preferring one that's in front of it.
/obj/machinery/proc/find_scanpad()
	return (locate(/obj/machinery/artifact_scanpad) in get_step(src, dir)) || (locate(/obj/machinery/artifact_scanpad) in orange(1, src))