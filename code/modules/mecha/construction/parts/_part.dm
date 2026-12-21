/////////////////////////
////// Mecha Parts //////
/////////////////////////
/obj/item/mecha_part
	name = "mecha part"
	icon = 'icons/obj/mecha/parts/common.dmi'
	icon_state = "blank"

	obj_flags = OBJ_FLAG_CONDUCT
	w_class = WEIGHT_CLASS_HUGE

	origin_tech = alist(/decl/tech/materials = 2, /decl/tech/programming = 2)

/obj/item/mecha_part/chassis
	name = "mecha chassis"
	icon_state = "backbone"
	density = TRUE

	var/construct_type
	var/target_icon = null

/obj/item/mecha_part/chassis/initialise()
	. = ..()
	if(isnotnull(construct_type))
		add_component(construct_type)

/obj/item/mecha_part/chassis/attack_by(obj/item/I, mob/user)
	GET_COMPONENT(construct, /datum/component/construction/reversible/mecha)
	if(construct?.action(I, user))
		return TRUE
	return ..()

/obj/item/mecha_part/chassis/attack_hand()
	return

// Circuit Boards
/obj/item/circuitboard/mecha
	name = "circuit board (exosuit)"
	icon_state = "mainboard"

	throw_speed = 3
	throw_range = 15

	obj_flags = OBJ_FLAG_CONDUCT
	throwforce = 5
	force = 5

	board_type = "other"