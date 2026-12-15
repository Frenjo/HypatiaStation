// Only secure smartfridges have a maintenance panel.
/datum/wires/smartfridge
	holder_type = /obj/machinery/smartfridge/secure
	wire_count = 3

var/const/SMARTFRIDGE_WIRE_SHOCK = 1
var/const/SMARTFRIDGE_WIRE_SHOOTINV = 2
var/const/SMARTFRIDGE_WIRE_IDSCAN = 4

/datum/wires/smartfridge/CanUse(mob/living/L)
	var/obj/machinery/smartfridge/secure/S = holder
	return S.panel_open && !(S.stat & (NOPOWER | BROKEN))

/datum/wires/smartfridge/GetInteractWindow()
	var/obj/machinery/smartfridge/secure/S = holder
	. = ..()
	. += "<br>\nThe orange light is [S.seconds_electrified == 0 ? "off" : "on"]."
	. += "<br>\nThe green light is [S.locked == 1 ? "off" : (S.locked == -1 ? "blinking" : "on")]."

/datum/wires/smartfridge/UpdatePulsed(index)
	var/obj/machinery/smartfridge/secure/S = holder
	switch(index)
		if(SMARTFRIDGE_WIRE_SHOCK)
			S.seconds_electrified = 30
		if(SMARTFRIDGE_WIRE_SHOOTINV)
			S.shoot_inventory = !S.shoot_inventory
		if(SMARTFRIDGE_WIRE_IDSCAN)
			S.locked = -1
	S.updateUsrDialog()

/datum/wires/smartfridge/UpdateCut(index, mended)
	var/obj/machinery/smartfridge/secure/S = holder
	switch(index)
		if(SMARTFRIDGE_WIRE_SHOCK)
			S.seconds_electrified = mended ? 0 : -1
		if(SMARTFRIDGE_WIRE_SHOOTINV)
			S.shoot_inventory = !mended
		if(SMARTFRIDGE_WIRE_IDSCAN)
			S.locked = !mended
	S.updateUsrDialog()
