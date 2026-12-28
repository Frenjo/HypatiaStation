/obj/machinery/door/poddoor/shutters
	name = "Shutters"
	icon = 'icons/obj/doors/pod/poddoor_single.dmi'
	icon_state = "shutter1"

	power_channel = ENVIRON

/obj/machinery/door/poddoor/shutters/New()
	..()
	layer = 3.1

/obj/machinery/door/poddoor/shutters/force_open()
	operating = 1
	flick("shutterc0", src)
	icon_state = "shutter0"
	sleep(1.5 SECONDS)
	density = FALSE
	set_opacity(0)
	operating = 0

/obj/machinery/door/poddoor/shutters/open()
	set waitfor = FALSE

	if(operating == 1) //doors can still open when emag-disabled
		return
	if(!global.PCticker)
		return FALSE
	if(!operating) //in case of emag
		operating = 1
	flick("shutterc0", src)
	icon_state = "shutter0"
	sleep(10)
	density = FALSE
	set_opacity(0)
	update_nearby_tiles()

	if(operating == 1) //emag again
		operating = 0
	if(autoclose)
		spawn(150)
			autoclose()		//TODO: note to self: look into this ~Carn
	return TRUE

/obj/machinery/door/poddoor/shutters/close()
	set waitfor = FALSE

	if(operating)
		return
	operating = 1
	flick("shutterc1", src)
	icon_state = "shutter1"
	density = TRUE
	if(visible)
		set_opacity(1)
	update_nearby_tiles()

	sleep(10)
	operating = 0
	return