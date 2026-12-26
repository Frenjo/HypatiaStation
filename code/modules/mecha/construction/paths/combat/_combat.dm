/datum/component/construction/mecha/combat
	var/internal_armour = null
	var/external_armour = null
	var/is_external_carapace = FALSE

/datum/component/construction/mecha/combat/get_other_steps()
	. = ..()
	. += list(
		list(
			"desc" = "The [capacitor::name] is secured.",
			"key" = internal_armour,
			"amount" = 5,
			"message" = "installed internal armour layer",
			"back_key" = /decl/tool/screwdriver,
			"back_message" = "unfastened [capacitor::name]"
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
			"message" = "installed external [is_external_carapace ? "carapace" : "armour plates"]",
			"back_key" = /decl/tool/welder,
			"back_message" = "cut away internal armour layer"
		),
		list(
			"desc" = "The external [is_external_carapace ? "carapace is" : "armour plates are"] installed.",
			"key" = /decl/tool/wrench,
			"message" = "wrenched external [is_external_carapace ? "carapace" : "armour plates"]",
			"back_key" = /decl/tool/crowbar,
			"back_message" = "removed external [is_external_carapace ? "carapace" : "armour plates"]"
		),
		list(
			"desc" = "The external [is_external_carapace ? "carapace is" : "armour plates are"] wrenched.",
			"key" = /decl/tool/welder,
			"message" = "welded external [is_external_carapace ? "carapace" : "armour plates"]",
			"back_key" = /decl/tool/wrench,
			"back_message" = "unfastened external [is_external_carapace ? "carapace" : "armour plates"]"
		)
	)