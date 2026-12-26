// Technology datum disk
/obj/item/disk/tech
	name = "technology disk"
	desc = "A disk for storing technology data for further research."
	icon = 'icons/obj/cloning.dmi'
	icon_state = "datadisk2"
	matter_amounts = /datum/design/tech_disk::materials
	origin_tech = /datum/design/tech_disk::req_tech

	var/decl/tech/stored = null	// The typepath of the stored tech.
	var/stored_level = 0		// The level of the stored tech.

/obj/item/disk/tech/New()
	. = ..()
	pixel_x = rand(-5.0, 5)
	pixel_y = rand(-5.0, 5)

// Design datum disk
/obj/item/disk/design
	name = "component design disk"
	desc = "A disk for storing device design data for construction in lathes."
	icon = 'icons/obj/cloning.dmi'
	icon_state = "datadisk2"
	matter_amounts = /datum/design/design_disk::materials
	origin_tech = /datum/design/design_disk::req_tech

	var/datum/design/blueprint = null	// The stored design.
	var/reliability_mod = 0				// The reliability modifier of the stored design.

/obj/item/disk/design/New()
	. = ..()
	pixel_x = rand(-5.0, 5)
	pixel_y = rand(-5.0, 5)