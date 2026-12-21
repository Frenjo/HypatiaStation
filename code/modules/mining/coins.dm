/*
 * Coins
 */
/obj/item/coin
	icon = 'icons/obj/items/coins.dmi'
	name = "coin"
	icon_state = "coin"
	obj_flags = OBJ_FLAG_CONDUCT
	force = 0
	throwforce = 0
	w_class = WEIGHT_CLASS_TINY

	var/decl/material/material
	var/string_attached = FALSE
	var/sides = 2

/obj/item/coin/initialise()
	if(isnotnull(material))
		material = GET_DECL_INSTANCE(material)
	. = ..()
	pixel_x = rand(0, 16) - 8
	pixel_y = rand(0, 8) - 8

/obj/item/coin/iron
	name = "iron coin"
	icon_state = "iron"
	material = /decl/material/iron

/obj/item/coin/steel
	name = "steel coin"
	icon_state = "steel"
	material = /decl/material/steel

/obj/item/coin/silver
	name = "silver coin"
	icon_state = "silver"
	material = /decl/material/silver

/obj/item/coin/gold
	name = "gold coin"
	icon_state = "gold"
	material = /decl/material/gold

/obj/item/coin/diamond
	name = "diamond coin"
	icon_state = "diamond"
	material = /decl/material/diamond

/obj/item/coin/uranium
	name = "uranium coin"
	icon_state = "uranium"
	material = /decl/material/uranium

/obj/item/coin/plasma
	name = "solid plasma coin"
	icon_state = "plasma"
	material = /decl/material/plasma

/obj/item/coin/bananium
	name = "bananium coin"
	icon_state = "bananium"
	material = /decl/material/bananium

/obj/item/coin/tranquilite
	name = "tranquilite coin"
	icon_state = "tranquilite"
	material = /decl/material/tranquilite

/obj/item/coin/adamantine
	name = "adamantine coin"
	icon_state = "adamantine"
	material = /decl/material/adamantine

/obj/item/coin/mythril
	name = "mythril coin"
	icon_state = "mythril"
	material = /decl/material/mythril

/obj/item/coin/attack_tool(obj/item/tool, mob/user)
	if(iscable(tool))
		if(string_attached)
			to_chat(user, SPAN_INFO("There is already a string attached to this coin."))
			return TRUE
		var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(cable.do_job(tool, user, src, message = SPAN_INFO("You attach a string to the coin."), amount = 1) && !string_attached && cable.use_up(tool, 1))
			add_overlay("coin_string_overlay")
			string_attached = TRUE
		return TRUE

	if(iswirecutter(tool) && string_attached)
		var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wirecutters.do_job(tool, user, src, message = SPAN_INFO("You detach the string from the coin.")))
			new /obj/item/stack/cable_coil(user.loc, 1)
			cut_overlays()
			string_attached = FALSE
		return TRUE

	return ..()

/obj/item/coin/attack_self(mob/user)
	var/result = rand(1, sides)
	var/comment = ""
	if(result == 1)
		comment = "tails"
	else if(result == 2)
		comment = "heads"
	user.visible_message(
		SPAN_NOTICE("[user] has thrown \the [src]. It lands on [comment]!"),
		SPAN_NOTICE("You throw \the [src]. It lands on [comment]!")
	)