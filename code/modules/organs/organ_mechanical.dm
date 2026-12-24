/*
 * Mechanical Organs
 *
 * These are made in the robotic fabricator and work in any species that needs that kind of organ.
 * They can't get infected and are a little tougher, but are damaged by EMPs.
 * Mending them takes nanopaste or a screwdriver instead of a trauma kit.
 */
/obj/item/organ/internal/heart/mechanical
	name = "mechanical heart"
	desc = "It ticks instead of beating."
	icon = 'icons/obj/organs.dmi'
	icon_state = "mechanical_heart"
	matter_amounts = /datum/design/robofab/organ/heart::materials
	origin_tech = /datum/design/robofab/organ/heart::req_tech
	robotic = 2

/obj/item/organ/internal/lungs/mechanical
	name = "mechanical lungs"
	desc = "A pair of pumps and filters. They wheeze a little."
	icon_state = "mechanical_lungs"
	matter_amounts = /datum/design/robofab/organ/lungs::materials
	origin_tech = /datum/design/robofab/organ/lungs::req_tech
	robotic = 2

/obj/item/organ/internal/liver/mechanical
	name = "mechanical liver"
	desc = "A filter that can handle a drink just as well as the original."
	icon_state = "mechanical_liver"
	matter_amounts = /datum/design/robofab/organ/liver::materials
	origin_tech = /datum/design/robofab/organ/liver::req_tech
	robotic = 2

/obj/item/organ/internal/kidney/mechanical
	name = "mechanical kidneys"
	desc = "A pair of little boxes, which are full of even smaller filters."
	icon_state = "mechanical_kidneys"
	gender = PLURAL
	matter_amounts = /datum/design/robofab/organ/kidneys::materials
	origin_tech = /datum/design/robofab/organ/kidneys::req_tech
	robotic = 2

/obj/item/organ/internal/eyes/mechanical
	name = "mechanical eyes"
	desc = "They still seem to follow you around the room, but now they glow."
	icon_state = "mechanical_eyes"
	matter_amounts = /datum/design/robofab/organ/eyes::materials
	origin_tech = /datum/design/robofab/organ/eyes::req_tech
	robotic = 2