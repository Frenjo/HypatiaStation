// Special
// This is only used for Phazon variants and the Eidolon currently.
/datum/component/construction/mecha/special
	var/internal_armour = null
	var/external_armour = null

/datum/component/construction/mecha/special/get_other_steps()
	. = ..()
	. += list(
		list(
			"desc" = "The [capacitor::name] is secured.",
			"key" = /obj/item/bluespace_crystal/artificial,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed artificial bluespace crystal",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "unfastened [capacitor::name]"
		),
		list(
			"desc" = "An artificial bluespace crystal is installed.",
			"key" = /obj/item/stack/cable_coil,
			"amount" = 4,
			"message" = "wired artificial bluespace crystal",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed artificial bluespace crystal"
		),
		list(
			"desc" = "The artificial bluespace crystal is wired.",
			"key" = /decl/tool/screwdriver,
			"amount" = 4,
			"message" = "secured artificial bluespace crystal",
			"back_key" = /decl/tool/wirecutters,
			"back_message" = "disconnected artificial bluespace crystal"
		),
		list(
			"desc" = "The artificial bluespace crystal is secured.",
			"key" = internal_armour,
			"amount" = 5,
			"message" = "installed internal armour layer",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "unfastened artificial bluespace crystal"
		),
		list(
			"desc" = "The internal armour layer is installed.",
			"key" = /decl/tool/wrench,
			"message" = "wrenched internal armour layer",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed internal armour layer"
		),
		list(
			"desc" = "The internal armour layer is wrenched.",
			"key" = /decl/tool/welder,
			"message" = "welded internal armour layer",
			"back_key" = /decl/tool/wrench,
			"back_message" = "unfastened internal armour layer"
		),
		list(
			"desc" = "The internal armour layer is welded.",
			"key" = external_armour,
			"action" = CONSTRUCTION_ACTION_DELETE,
			"message" = "installed external armour plates",
			"back_key" = /decl/tool/welder,
			"back_message" = "cut away internal armour layer"
		),
		list(
			"desc" = "The external armour plates are installed.",
			"key" = /decl/tool/wrench,
			"message" = "wrenched external armour plates",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed external armour plates"
		),
		list(
			"desc" = "The external armour plates are wrenched.",
			"key" = /decl/tool/welder,
			"message" = "welded external armour plates",
			"back_key" = /decl/tool/wrench,
			"back_message" = "unfastened external armour plates"
		)
	)