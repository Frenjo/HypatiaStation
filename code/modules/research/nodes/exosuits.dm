// Exosuits
/decl/tech_node/ripley
	name = "Ripley"
	desc = "An autonomous power loader unit for heavy lifting."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/working/ripley
	starts_unlocked = TRUE // Cargo can order its circuit boards, so it can be built without any research.
	designs = list(
		/datum/design/mechfab/part/ripley_chassis,
		/datum/design/mechfab/part/ripley_torso,
		/datum/design/mechfab/part/ripley_left_arm,
		/datum/design/mechfab/part/ripley_right_arm,
		/datum/design/mechfab/part/ripley_left_leg,
		/datum/design/mechfab/part/ripley_right_leg,
		/datum/design/circuit/mecha/ripley/main,
		/datum/design/circuit/mecha/ripley/peri
	)

/decl/tech_node/ripley_kits
	name = "Ripley Kits"
	desc = "Converts a Ripley into a Paddy or a Rogue."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /datum/design/mechfab/equipment/conversion_kit/paddy::build_path
	parents = list(/decl/tech_node/ripley)
	designs = list(
		/datum/design/mechfab/equipment/weapon/paddy_claw,
		/datum/design/mechfab/equipment/conversion_kit/paddy,
		/datum/design/mechfab/equipment/conversion_kit/rogue
	)

/decl/tech_node/rescue_ranger
	name = "Rescue Ranger"
	desc = "A medical refit of the Ripley."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/working/ripley/rescue_ranger
	parents = list(/decl/tech_node/ripley)
	designs = list(
		/datum/design/mechfab/part/rescue_ranger_chassis
	)

/decl/tech_node/odysseus
	name = "Odysseus"
	desc = "A fast medical rescue exosuit."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/medical/odysseus
	parents = list(/decl/tech_node/rescue_ranger)
	designs = list(
		/datum/design/mechfab/part/odysseus_chassis,
		/datum/design/mechfab/part/odysseus_torso,
		/datum/design/mechfab/part/odysseus_head,
		/datum/design/mechfab/part/odysseus_left_arm,
		/datum/design/mechfab/part/odysseus_right_arm,
		/datum/design/mechfab/part/odysseus_left_leg,
		/datum/design/mechfab/part/odysseus_right_leg,
		/datum/design/mechfab/part/odysseus_carapace,
		/datum/design/circuit/mecha/odysseus/main,
		/datum/design/circuit/mecha/odysseus/peri
	)

/decl/tech_node/clarke
	name = "Clarke"
	desc = "A tracked exosuit for hazardous mining."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/working/clarke
	parents = list(/decl/tech_node/ripley)
	designs = list(
		/datum/design/mechfab/part/clarke_chassis,
		/datum/design/mechfab/part/clarke_torso,
		/datum/design/mechfab/part/clarke_head,
		/datum/design/mechfab/part/clarke_left_arm,
		/datum/design/mechfab/part/clarke_right_arm,
		/datum/design/mechfab/part/clarke_treads,
		/datum/design/circuit/mecha/clarke/main,
		/datum/design/circuit/mecha/clarke/peripherals
	)

/decl/tech_node/dreadnought
	name = "Dreadnought"
	desc = "An armoured variant of the Ripley."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/working/dreadnought
	parents = list(/decl/tech_node/ripley)
	designs = list(
		/datum/design/mechfab/part/dreadnought_chassis,
		/datum/design/circuit/mecha/dreadnought/main,
		/datum/design/circuit/mecha/dreadnought/peri
	)

/decl/tech_node/firefighter
	name = "Firefighter"
	desc = "A fireproof variant of the Ripley."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/working/ripley/firefighter
	parents = list(/decl/tech_node/ripley)
	designs = list(
		/datum/design/mechfab/part/firefighter_chassis
	)

/decl/tech_node/honk
	name = "H.O.N.K."
	desc = "Comedy in exosuit form."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/honk
	parents = list(/decl/tech_node/gygax)
	designs = list(
		/datum/design/mechfab/part/honk_chassis,
		/datum/design/mechfab/part/honk_torso,
		/datum/design/mechfab/part/honk_head,
		/datum/design/mechfab/part/honk_left_arm,
		/datum/design/mechfab/part/honk_right_arm,
		/datum/design/mechfab/part/honk_left_leg,
		/datum/design/mechfab/part/honk_right_leg,
		/datum/design/circuit/mecha/honk/main,
		/datum/design/circuit/mecha/honk/peri,
		/datum/design/circuit/mecha/honk/targ
	)

/decl/tech_node/gygax
	name = "Gygax"
	desc = "A lightweight security exosuit, built for speed."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/gygax
	parents = list(/decl/tech_node/ripley)
	designs = list(
		/datum/design/mechfab/part/gygax_chassis,
		/datum/design/mechfab/part/gygax_torso,
		/datum/design/mechfab/part/gygax_head,
		/datum/design/mechfab/part/gygax_left_arm,
		/datum/design/mechfab/part/gygax_right_arm,
		/datum/design/mechfab/part/gygax_left_leg,
		/datum/design/mechfab/part/gygax_right_leg,
		/datum/design/mechfab/part/gygax_armour,
		/datum/design/circuit/mecha/gygax/main,
		/datum/design/circuit/mecha/gygax/peri,
		/datum/design/circuit/mecha/gygax/targ
	)

/decl/tech_node/durand
	name = "Durand"
	desc = "A heavily armoured combat exosuit."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/durand
	parents = list(/decl/tech_node/ripley)
	designs = list(
		/datum/design/mechfab/part/durand_chassis,
		/datum/design/mechfab/part/durand_torso,
		/datum/design/mechfab/part/durand_head,
		/datum/design/mechfab/part/durand_left_arm,
		/datum/design/mechfab/part/durand_right_arm,
		/datum/design/mechfab/part/durand_left_leg,
		/datum/design/mechfab/part/durand_right_leg,
		/datum/design/mechfab/part/durand_armour,
		/datum/design/circuit/mecha/durand/main,
		/datum/design/circuit/mecha/durand/peri,
		/datum/design/circuit/mecha/durand/targ
	)

/decl/tech_node/bulwark
	name = "Bulwark"
	desc = "A Dreadnought fitted with Durand armour."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/working/dreadnought/bulwark
	parents = list(/decl/tech_node/dreadnought, /decl/tech_node/durand)
	designs = list(
		/datum/design/mechfab/part/bulwark_chassis,
		/datum/design/circuit/mecha/bulwark_targ
	)

/decl/tech_node/reticence
	name = "Reticence"
	desc = "..."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/reticence
	parents = list(/decl/tech_node/gygax)
	designs = list(
		/datum/design/mechfab/part/reticence_chassis,
		/datum/design/mechfab/part/reticence_torso,
		/datum/design/mechfab/part/reticence_head,
		/datum/design/mechfab/part/reticence_left_arm,
		/datum/design/mechfab/part/reticence_right_arm,
		/datum/design/mechfab/part/reticence_left_leg,
		/datum/design/mechfab/part/reticence_right_leg,
		/datum/design/circuit/mecha/reticence/main,
		/datum/design/circuit/mecha/reticence/peri,
		/datum/design/circuit/mecha/reticence/targ
	)

/decl/tech_node/serenity
	name = "Serenity"
	desc = "A medical refit of the Gygax."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/gygax/serenity
	parents = list(/decl/tech_node/gygax)
	designs = list(
		/datum/design/mechfab/part/serenity_chassis,
		/datum/design/mechfab/part/serenity_carapace,
		/datum/design/circuit/mecha/serenity_medical
	)

/decl/tech_node/phazon
	name = "Phazon"
	desc = "An experimental exosuit that can walk through walls."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/phazon
	parents = list(/decl/tech_node/gygax)
	designs = list(
		/datum/design/mechfab/part/phazon_chassis,
		/datum/design/mechfab/part/phazon_torso,
		/datum/design/mechfab/part/phazon_head,
		/datum/design/mechfab/part/phazon_left_arm,
		/datum/design/mechfab/part/phazon_right_arm,
		/datum/design/mechfab/part/phazon_left_leg,
		/datum/design/mechfab/part/phazon_right_leg,
		/datum/design/mechfab/part/phazon_armour,
		/datum/design/circuit/mecha/phazon_main,
		/datum/design/circuit/mecha/phazon_peri,
		/datum/design/circuit/mecha/phazon_targ
	)

/decl/tech_node/archambeau
	name = "Archambeau"
	desc = "A defensive variant of the Durand."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/durand/archambeau
	parents = list(/decl/tech_node/durand)
	designs = list(
		/datum/design/mechfab/part/archambeau_chassis,
		/datum/design/mechfab/part/archambeau_armour,
		/datum/design/circuit/mecha/archambeau_main,
		/datum/design/circuit/mecha/archambeau_peri,
		/datum/design/circuit/mecha/archambeau_targ
	)

/decl/tech_node/brigand
	name = "Brigand"
	desc = "An aggressive variant of the Durand."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/brigand
	parents = list(/decl/tech_node/durand)
	designs = list(
		/datum/design/mechfab/part/brigand_chassis,
		/datum/design/mechfab/part/brigand_armour,
		/datum/design/circuit/mecha/brigand_main,
		/datum/design/circuit/mecha/brigand_peri,
		/datum/design/circuit/mecha/brigand_targ
	)

/decl/tech_node/paladin_kits
	name = "Paladin Kits"
	desc = "Convert a Durand into a Paladin."
	category = /decl/hierarchy/tech_category/science/exosuits
	parents = list(/decl/tech_node/durand)
	designs = list(
		/datum/design/mechfab/equipment/conversion_kit/paladin
	)

/decl/tech_node/janus
	name = "Janus"
	desc = "A prototype built from things that shouldn't work together."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/phazon/janus
	parents = list(/decl/tech_node/phazon, /decl/tech_node/durand)
	designs = list(
		/datum/design/mechfab/part/janus_chassis,
		/datum/design/mechfab/part/janus_torso,
		/datum/design/mechfab/part/janus_head,
		/datum/design/mechfab/part/janus_left_arm,
		/datum/design/mechfab/part/janus_right_arm,
		/datum/design/mechfab/part/janus_left_leg,
		/datum/design/mechfab/part/janus_right_leg,
		/datum/design/mechfab/part/janus_phase_coil
	)

/decl/tech_node/imperion
	name = "Imperion"
	desc = "The exosuit the Janus was trying to be."
	category = /decl/hierarchy/tech_category/science/exosuits
	icon_type = /obj/mecha/combat/phazon/imperion
	parents = list(/decl/tech_node/janus)
	designs = list(
		/datum/design/mechfab/part/imperion_chassis,
		/datum/design/mechfab/part/imperion_torso,
		/datum/design/mechfab/part/imperion_head,
		/datum/design/mechfab/part/imperion_left_arm,
		/datum/design/mechfab/part/imperion_right_arm,
		/datum/design/mechfab/part/imperion_left_leg,
		/datum/design/mechfab/part/imperion_right_leg,
		/datum/design/mechfab/part/imperion_armour
	)