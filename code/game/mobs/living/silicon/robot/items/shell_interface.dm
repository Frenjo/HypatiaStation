/*
 * Remote Shell Interface
 *
 * This goes into a robot chassis instead of an MMI, which lets AIs control it remotely.
 */
/obj/item/shell_interface
	name = "remote shell interface"
	desc = "A sophisticated circuit board which allows an artificial intelligence to remotely control a robot."
	icon = 'icons/obj/items/module.dmi'
	icon_state = "shell_interface"
	w_class = WEIGHT_CLASS_NORMAL

	matter_amounts = /datum/design/robofab/shell_interface::materials
	origin_tech = /datum/design/robofab/shell_interface::req_tech