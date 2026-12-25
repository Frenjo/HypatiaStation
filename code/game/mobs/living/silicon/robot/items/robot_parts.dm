/obj/item/robot_part
	name = "robot parts"
	icon = 'icons/obj/items/robot_parts.dmi'
	item_state = "buildpipe"
	icon_state = "blank"
	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BELT

	var/list/part = null
	var/sabotaged = 0 // Emagging limbs can have repercussions when installed as prosthetics.

/obj/item/robot_part/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(sabotaged)
		to_chat(user, SPAN_WARNING("[src] is already sabotaged!"))
		return FALSE

	to_chat(user, SPAN_WARNING("You slide [emag] into the dataport on [src] and short out the safeties."))
	sabotaged = TRUE
	return TRUE

// Returns why we can't be fitted to an endoskeleton yet, or null if we can.
/obj/item/robot_part/proc/get_fitting_problem()
	return null

/obj/item/robot_part/l_arm
	name = "robot left arm"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "l_arm"
	matter_amounts = /datum/design/robofab/robot/left_arm::materials
	part = list("l_arm", "l_hand")

/obj/item/robot_part/r_arm
	name = "robot right arm"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "r_arm"
	matter_amounts = /datum/design/robofab/robot/right_arm::materials
	part = list("r_arm", "r_hand")

/obj/item/robot_part/l_leg
	name = "robot left leg"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "l_leg"
	matter_amounts = /datum/design/robofab/robot/left_leg::materials
	part = list("l_leg", "l_foot")

/obj/item/robot_part/r_leg
	name = "robot right leg"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "r_leg"
	matter_amounts = /datum/design/robofab/robot/right_leg::materials
	part = list("r_leg", "r_foot")

/obj/item/robot_part/torso
	name = "robot torso"
	desc = "A heavily reinforced case containing robot logic boards, with space for a standard power cell."
	icon_state = "torso"

	matter_amounts = /datum/design/robofab/robot/torso::materials

	var/wires = FALSE
	var/obj/item/cell/cell = null

/obj/item/robot_part/head
	name = "robot head"
	desc = "A standard reinforced braincase, with spine-plugged neural socket and sensor gimbals."
	icon_state = "head"

	matter_amounts = /datum/design/robofab/robot/head::materials

	var/obj/item/flash/flash1 = null
	var/obj/item/flash/flash2 = null

/obj/item/robot_part/chassis
	name = "robot endoskeleton"
	desc = "A complex metal backbone with standard limb sockets and pseudomuscle anchors."
	icon_state = "robo_suit"

	matter_amounts = /datum/design/robofab/robot/chassis::materials

	// The types of part that we need, in the order that they're drawn over each other.
	var/list/required_parts = list(
		/obj/item/robot_part/l_arm,
		/obj/item/robot_part/r_arm,
		/obj/item/robot_part/torso,
		/obj/item/robot_part/l_leg,
		/obj/item/robot_part/r_leg,
		/obj/item/robot_part/head
	)
	var/alist/fitted_parts = alist() // The parts that we have, by their type in the list above.

	var/can_hover = FALSE // Whether robots that are built on us can fly.
	var/starting_armour_type = null // The armour that robots built on us start with, if it isn't their usual kind.
	var/can_make_ed209 = TRUE // Whether we can be reinforced with steel to start building an ED-209.
	var/created_name = ""

/*
 * Flying Endoskeleton
 *
 * This doesn't have any legs.
 */
/obj/item/robot_part/chassis/flying
	name = "flying robot endoskeleton"
	desc = "A lightweight metal backbone with standard arm sockets, and a hover unit where the legs would usually go."
	icon = 'icons/obj/items/robot_parts_flying.dmi'

	matter_amounts = /datum/design/robofab/robot/flying_chassis::materials

	required_parts = list(
		/obj/item/robot_part/torso,
		/obj/item/robot_part/l_arm,
		/obj/item/robot_part/r_arm,
		/obj/item/robot_part/head
	)

	can_hover = TRUE
	starting_armour_type = /obj/item/robot_part/component/armour/light
	can_make_ed209 = FALSE

/obj/item/robot_part/chassis/initialise()
	. = ..()
	add_component(/datum/component/renameable/unfinished, nameof(created_name))
	updateicon()

/obj/item/robot_part/chassis/proc/updateicon()
	cut_overlays()
	for(var/part_type in required_parts)
		var/obj/item/robot_part/part = fitted_parts[part_type]
		if(isnotnull(part))
			add_overlay("[part.icon_state]+o")

/obj/item/robot_part/chassis/proc/check_completion()
	if(length(fitted_parts) < length(required_parts))
		return FALSE
	feedback_inc("cyborg_frames_built", 1)
	return TRUE

// Fits a part that somebody's holding, if we have a place for it.
/obj/item/robot_part/chassis/proc/try_fit_part(obj/item/robot_part/part, mob/user)
	if(!(part.type in required_parts))
		to_chat(user, SPAN_WARNING("\The [src] has nowhere to attach \the [part]."))
		return
	if(isnotnull(fitted_parts[part.type]))
		return
	var/problem = part.get_fitting_problem()
	if(isnotnull(problem))
		to_chat(user, SPAN_INFO(problem))
		return
	user.drop_item()
	part.forceMove(src)
	fitted_parts[part.type] = part
	updateicon()

// Gives us the limbs that are left when a robot is taken apart. Its torso comes loose instead, and its head is ruined.
/obj/item/robot_part/chassis/proc/fit_salvaged_limbs()
	for(var/part_type in required_parts - list(/obj/item/robot_part/torso, /obj/item/robot_part/head))
		fitted_parts[part_type] = new part_type(src)
	updateicon()

// Moves the torso's power cell into the provided robot.
/obj/item/robot_part/chassis/proc/install_cell(mob/living/silicon/robot/robby)
	var/obj/item/robot_part/torso/torso = fitted_parts[/obj/item/robot_part/torso]
	if(isnull(torso.cell))
		return
	robby.cell = torso.cell
	robby.cell.forceMove(robby)

	// Since we "magically" installed a cell, we also have to update the correct component.
	var/datum/robot_component/cell_component = robby.components[ROBOT_SLOT_CELL]
	cell_component.insert(robby.cell)

/obj/item/robot_part/chassis/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/stack/sheet/steel) && can_make_ed209 && !length(fitted_parts))
		var/obj/item/stack/sheet/steel/M = I
		var/obj/item/ed209_assembly/B = new /obj/item/ed209_assembly(GET_TURF(src))
		to_chat(user, SPAN_INFO("You reinforce the robot frame."))
		M.use(1)
		if(user.get_inactive_hand() == src)
			user.drop_from_inventory(src)
			user.put_in_inactive_hand(B)
		qdel(src)
		return TRUE

	if(istype(I, /obj/item/robot_part))
		try_fit_part(I, user)
		return TRUE

	if(isMMI(I))
		var/obj/item/mmi/M = I
		if(check_completion())
			if(!isturf(loc))
				to_chat(user, SPAN_WARNING("You can't put the [I] in, the frame has to be standing on the ground to be perfectly precise."))
				return TRUE
			if(isnull(M.brainmob))
				to_chat(user, SPAN_WARNING("Sticking an empty [I] into the frame would sort of defeat the purpose."))
				return TRUE
			if(isnull(M.brainmob.key))
				var/ghost_can_reenter = 0
				if(isnotnull(M.brainmob.mind))
					for(var/mob/dead/ghost/G in GLOBL.player_list)
						if(G.can_reenter_corpse && G.mind == M.brainmob.mind)
							ghost_can_reenter = TRUE
							break
				if(!ghost_can_reenter)
					to_chat(user, SPAN_NOTICE("The [I] is completely unresponsive; there's no point."))
					return TRUE

			if(M.brainmob.stat == DEAD)
				to_chat(user, SPAN_WARNING("Sticking a dead [I] into the frame would sort of defeat the purpose."))
				return TRUE

			if(M.brainmob.mind.has_special_role(/decl/special_role/revolutionary/head))
				to_chat(user, SPAN_WARNING("The frame's firmware lets out a shrill sound, and flashes 'Abnormal Memory Engram'. It refuses to accept the [I]."))
				return TRUE

			if(jobban_isbanned(M.brainmob, "Robot"))
				to_chat(user, SPAN_WARNING("This [I] does not seem to fit."))
				return TRUE

			var/mob/living/silicon/robot/O = new /mob/living/silicon/robot(GET_TURF(src), type)
			if(isnull(O))
				return TRUE

			user.drop_item()

			O.mmi = I
			O.invisibility = 0
			O.custom_name = created_name
			O.updatename()

			M.brainmob.mind.transfer_to(O)

			if(O.mind?.has_special_role())
				O.mind.store_memory("In case you look at this after being borged, the objectives are only here until I find a way to make them not show up for you, as I can't simply delete them without screwing up round-end reporting. --NeoFite")

			O.job = "Robot"

			install_cell(O)
			I.forceMove(O) // Should fix cybros run time erroring when blown up. It got deleted before, along with the frame.

			feedback_inc("robot_birth", 1)
			O.notify_ai(1)
			O.namepick()

			qdel(src)
		else
			to_chat(user, SPAN_INFO("The MMI must go in after everything else!"))
		return TRUE

	if(istype(I, /obj/item/shell_interface))
		if(!CONFIG_GET(/decl/configuration_entry/allow_ai_shells))
			to_chat(user, SPAN_WARNING("\The [I] can't find a network to connect to."))
			return TRUE
		if(!check_completion())
			to_chat(user, SPAN_INFO("\The [I] must go in after everything else!"))
			return TRUE
		if(!isturf(loc))
			to_chat(user, SPAN_WARNING("You can't put \the [I] in, the frame has to be standing on the ground to be perfectly precise."))
			return TRUE

		user.drop_item()
		var/mob/living/silicon/robot/ai_shell/shell = new /mob/living/silicon/robot/ai_shell(GET_TURF(src), type)
		shell.custom_name = created_name
		shell.updatename()
		install_cell(shell)
		qdel(I) // The shell already has its own.
		qdel(src)
		return TRUE

	return ..()

/obj/item/robot_part/torso/get_fitting_problem()
	if(!wires)
		return "You need to attach wires to it first!"
	if(isnull(cell))
		return "You need to attach a cell to it first!"
	return null

/obj/item/robot_part/torso/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/cell))
		if(isnotnull(cell))
			to_chat(user, SPAN_INFO("You have already inserted a cell!"))
		else
			user.drop_item()
			I.forceMove(src)
			cell = I
			to_chat(user, SPAN_INFO("You insert the cell!"))
		return TRUE

	if(iscable(I))
		if(wires)
			to_chat(user, SPAN_INFO("You have already inserted wire!"))
		else
			var/obj/item/stack/cable_coil/coil = I
			coil.use(1)
			wires = TRUE
			to_chat(user, SPAN_INFO("You insert the wire!"))
		return TRUE

	return ..()

/obj/item/robot_part/head/get_fitting_problem()
	return isnull(flash1) || isnull(flash2) ? "You need to attach a flash to it first!" : null

/obj/item/robot_part/head/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/flash))
		if(isnotnull(flash1) && isnotnull(flash2))
			to_chat(user, SPAN_INFO("You have already inserted the eyes!"))
		else if(isnotnull(flash1))
			user.drop_item()
			I.forceMove(src)
			flash2 = I
			to_chat(user, SPAN_INFO("You insert the flash into the eye socket!"))
		else
			user.drop_item()
			I.forceMove(src)
			flash1 = I
			to_chat(user, SPAN_INFO("You insert the flash into the eye socket!"))
		return TRUE

	if(istype(I, /obj/item/stock_part/manipulator))
		to_chat(user, SPAN_INFO("You install some manipulators and modify the head, creating a functional spider-bot!"))
		new /mob/living/simple/spiderbot(GET_TURF(src))
		user.drop_item()
		qdel(I)
		qdel(src)
		return TRUE

	return ..()