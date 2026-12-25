// Dreadnought
/obj/item/mecha_part/chassis/dreadnought
	name = "\improper Dreadnought chassis"

	matter_amounts = /datum/design/mechfab/part/dreadnought_chassis::materials

	construct_type = /datum/component/construction/unordered/mecha_chassis/ripley/dreadnought
	target_icon = 'icons/obj/mecha/construction/durand.dmi'

// Circuit Boards
/obj/item/circuitboard/mecha/dreadnought
	matter_amounts = /datum/design/circuit/mecha/dreadnought::materials
	origin_tech = /datum/design/circuit/mecha/dreadnought::req_tech

/obj/item/circuitboard/mecha/dreadnought/main
	name = "circuit board (\"Dreadnought\" central control module)"

/obj/item/circuitboard/mecha/dreadnought/peripherals
	name = "circuit board (\"Dreadnought\" peripherals control module)"
	icon_state = "mcontroller"