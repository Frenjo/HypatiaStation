/datum/wires/autolathe
	holder_type = /obj/machinery/autolathe
	wire_count = 6

var/const/AUTOLATHE_HACK_WIRE = 1
var/const/AUTOLATHE_SHOCK_WIRE = 2
var/const/AUTOLATHE_DISABLE_WIRE = 4

/datum/wires/autolathe/GetInteractWindow()
	var/obj/machinery/autolathe/A = holder
	. += ..()
	. += "<BR>The red light is [A.disabled ? "off" : "on"]."
	. += "<BR>The green light is [A.shocked ? "off" : "on"]."
	. += "<BR>The blue light is [A.hacked ? "off" : "on"].<BR>"

/datum/wires/autolathe/CanUse()
	var/obj/machinery/autolathe/A = holder
	if(A.panel_open)
		return TRUE
	return FALSE

/datum/wires/autolathe/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	var/obj/machinery/autolathe/A = holder
	if(A.shocked && A.shock(user, 50))
		return
	return ..()

/datum/wires/autolathe/UpdateCut(index, mended)
	var/obj/machinery/autolathe/A = holder
	switch(index)
		if(AUTOLATHE_HACK_WIRE)
			A.set_hacked(!mended)
		if(AUTOLATHE_SHOCK_WIRE)
			A.shocked = !mended
		if(AUTOLATHE_DISABLE_WIRE)
			A.disabled = !mended

/datum/wires/autolathe/UpdatePulsed(index)
	if(IsIndexCut(index))
		return
	var/obj/machinery/autolathe/A = holder
	switch(index)
		if(AUTOLATHE_HACK_WIRE)
			A.set_hacked(!A.hacked)
		if(AUTOLATHE_SHOCK_WIRE)
			A.shocked = !A.shocked
		if(AUTOLATHE_DISABLE_WIRE)
			A.disabled = !A.disabled

	spawn(5 SECONDS)
		if(!GC_DESTROYED(A) && !IsIndexCut(index))
			UpdateCut(index, TRUE) // This has the same effect as mending the wire.
			if(usr?.machine == A && can_handle_topic(usr)) // Only update the window if they're still using the wires.
				Interact(usr)