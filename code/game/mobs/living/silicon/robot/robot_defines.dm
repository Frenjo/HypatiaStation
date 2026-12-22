/mob/living/silicon/robot
	name = "Robot"
	real_name = "Robot"
	icon = 'icons/mob/silicon/robot/standard.dmi'
	icon_state = "robot"
	maxHealth = 100
	health = 100

	hud_type = /datum/hud/robot

	death_message = "shudders violently for a moment, then becomes motionless, its eyes slowly darkening."

	mob_bump_flag = ROBOT
	mob_swap_flags = ROBOT | MONKEY | SLIME | SIMPLE_ANIMAL
	mob_push_flags = ALLMOBS //trundle trundle

	req_access = list(ACCESS_ROBOTICS)

	// The overlay for the robot's "eye" lights.
	var/mutable_appearance/eye_lights = null
	var/panel_icon = 'icons/mob/silicon/robot/overlays.dmi' // The file that our open panel's overlays are in.

	var/datum/wires/robot/wires

	var/sight_mode = 0
	var/custom_name = ""
	var/crisis //Admin-settable for combat module use.

	//3 Modules can be activated at any one time.
	var/obj/item/robot_model/model = null
	var/model_sprite = null // The model's sprite that we chose, as our icon state changes while we're rolling or overcharging.
	var/obj/item/module_active = null // The selected module, which is always in one of the slots.
	var/list/obj/item/module_slots = list(null, null, null)

	var/mob/living/silicon/ai/connected_ai = null
	var/obj/item/cell/cell = null
	var/obj/machinery/camera/camera = null

	var/is_expanded = FALSE // Whether this robot has been equipped with an expander module.

	// Components are basically robot organs.
	var/list/components

	var/obj/item/robot_part/chassis/frame_type = /obj/item/robot_part/chassis // The type of endoskeleton that we're built on.
	var/starting_model_type = /obj/item/robot_model/default // The type of model that we're created with.
	var/starting_cell_type = /obj/item/cell/apc // The type of power cell that we're created with.

	var/obj/item/mmi/mmi = null

	var/obj/item/pda/ai/rbPDA = null

	var/opened = FALSE
	var/emagged = FALSE
	var/wiresexposed = 0
	var/locked = 1
	var/has_power = 1
	var/ident = 0
	//var/list/laws = list()
	var/lower_mod = 0
	var/datum/effect/system/ion_trail_follow/ion_trail = null
	var/datum/effect/system/spark_spread/spark_system //So they can initialize sparks whenever/N
	var/jeton = 0
	var/killswitch = 0
	var/killswitch_time = 60
	var/weapon_lock = FALSE
	var/weaponlock_time = 120
	var/lawupdate = TRUE // Cyborgs will sync their laws with their AI by default.
	var/lockcharge //Used when locking down a borg to preserve cell charge
	var/speed = 0 //Cause sec borgs gotta go fast //No they dont!
	var/scrambledcodes = FALSE // Used to determine if a borg shows up on the robotics console.  Setting to one hides them.
	var/braintype = "Robot"
	var/pose

	var/static/alist/mmi_types_by_title = alist(
		"Android" = /obj/item/mmi/digital/positronic,
		"Cyborg" = /obj/item/mmi,
		"Drone" = /obj/item/mmi/digital/robot,
		"Robot" = /obj/item/mmi/digital/robot
	)