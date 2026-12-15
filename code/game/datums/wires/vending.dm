/datum/wires/vending
	holder_type = /obj/machinery/vending
	wire_count = 4

var/const/VENDING_WIRE_EXTEND = 1 // Hidden inventory.
var/const/VENDING_WIRE_IDSCAN = 2
var/const/VENDING_WIRE_SHOCK = 4
var/const/VENDING_WIRE_SHOOTINV = 8

/datum/wires/vending/CanUse(mob/living/L)
	var/obj/machinery/vending/V = holder
	return V.panel_open && !(V.stat & (NOPOWER | BROKEN))

/datum/wires/vending/GetInteractWindow()
	var/obj/machinery/vending/V = holder
	. = ..()
	. += "<br>\nThe orange light is [V.seconds_electrified == 0 ? "off" : "on"]."
	. += "<br>\nThe red light is [V.shoot_inventory ? "off" : "blinking"]."
	. += "<br>\nThe green light is [V.extended_inventory ? "on" : "off"]."
	. += "<br>\nThe [IsIndexCut(VENDING_WIRE_IDSCAN) ? "yellow" : "purple"] light is on."

/datum/wires/vending/UpdatePulsed(index)
	var/obj/machinery/vending/V = holder
	switch(index)
		if(VENDING_WIRE_EXTEND)
			V.extended_inventory = !V.extended_inventory
		if(VENDING_WIRE_SHOCK)
			V.seconds_electrified = 30
		if(VENDING_WIRE_SHOOTINV)
			V.shoot_inventory = !V.shoot_inventory
	V.updateUsrDialog()

/datum/wires/vending/UpdateCut(index, mended)
	var/obj/machinery/vending/V = holder
	switch(index)
		if(VENDING_WIRE_EXTEND)
			if(!mended)
				V.extended_inventory = FALSE
		if(VENDING_WIRE_SHOCK)
			V.seconds_electrified = mended ? 0 : -1
		if(VENDING_WIRE_SHOOTINV)
			V.shoot_inventory = !mended
	V.updateUsrDialog()
