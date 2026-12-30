/obj/item/pipe_painter
	name = "pipe painter"
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "labeler1"
	item_state = "flight"
	var/mode = "grey"

/obj/item/pipe_painter/afterattack(atom/A, mob/user)
	if(!istype(A, /obj/machinery/atmospherics/pipe))
		return
	var/obj/machinery/atmospherics/pipe/pipe = A
	pipe.paint(mode, user)

/obj/item/pipe_painter/attack_self(mob/user)
	mode = input(user, "Which colour do you want to use?", "Pipe painter") in GLOBL.pipe_colours

/obj/item/pipe_painter/get_examine_text()
	. = ..()
	. += SPAN_INFO("It is in <em>[mode]</em> mode.")