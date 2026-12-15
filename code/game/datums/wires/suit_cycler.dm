/datum/wires/suit_cycler
	holder_type = /obj/machinery/suit_cycler
	wire_count = 3

var/const/SUIT_CYCLER_WIRE_SAFETY = 1
var/const/SUIT_CYCLER_WIRE_LOCK = 2
var/const/SUIT_CYCLER_WIRE_SHOCK = 4

/datum/wires/suit_cycler/CanUse(mob/living/L)
	var/obj/machinery/suit_cycler/S = holder
	return S.panel_open && !(S.stat & (NOPOWER | BROKEN))

/datum/wires/suit_cycler/GetInteractWindow()
	var/obj/machinery/suit_cycler/S = holder
	. = ..()
	. += "<br>\nThe orange light is [S.electrified == 0 ? "off" : "on"]."
	. += "<br>\nThe red light is [S.safeties ? "blinking" : "off"]."
	. += "<br>\nThe yellow light is [S.locked ? "on" : "off"]."

/datum/wires/suit_cycler/UpdatePulsed(index)
	var/obj/machinery/suit_cycler/S = holder
	switch(index)
		if(SUIT_CYCLER_WIRE_SAFETY)
			S.safeties = !S.safeties
		if(SUIT_CYCLER_WIRE_LOCK)
			S.locked = !S.locked
		if(SUIT_CYCLER_WIRE_SHOCK)
			S.electrified = 30
	S.updateUsrDialog()

/datum/wires/suit_cycler/UpdateCut(index, mended)
	var/obj/machinery/suit_cycler/S = holder
	switch(index)
		if(SUIT_CYCLER_WIRE_SAFETY)
			if(!mended)
				S.safeties = FALSE
		if(SUIT_CYCLER_WIRE_LOCK)
			if(!mended)
				S.locked = FALSE
		if(SUIT_CYCLER_WIRE_SHOCK)
			S.electrified = mended ? 0 : -1
	S.updateUsrDialog()
