/*
 * Shells
 *
 * These are empty cyborgs which are remotely controlled by another silicon, see silicon_shells.dm for their side of it.
 */
/mob/living/silicon/robot
	var/is_shell = FALSE // Whether we can be remotely controlled.
	var/shell_noun = "shell" // What our controller calls us.
	var/mob/living/silicon/shell_controller = null // Who's currently controlling us.
	var/datum/action/release_control/release_action = null

// Returns TRUE if we're a shell which nobody's using.
/mob/living/silicon/robot/proc/is_empty_shell()
	return is_shell && isnull(shell_controller)

// Returns the AI that we're linked to, or null if there isn't one.
/mob/living/silicon/robot/proc/get_linked_ai()
	RETURN_TYPE(/mob/living/silicon/ai)

	return connected_ai

// Returns the only silicon of a controller's kind which can control us, or null if any can.
/mob/living/silicon/robot/proc/get_shell_owner(mob/living/silicon/controller)
	RETURN_TYPE(/mob/living/silicon)

	return connected_ai?.stat == DEAD ? null : connected_ai // Somebody else can take over if our owner dies.

// Returns why a silicon can't control us, or null if it can.
/mob/living/silicon/robot/proc/get_control_problem(mob/living/silicon/controller)
	if(!is_shell)
		return "It can't be remotely controlled."
	if(stat == DEAD)
		return "It's been destroyed."
	if(isnotnull(shell_controller) || isnotnull(key))
		return "Somebody else is inside it."
	var/mob/living/silicon/owner = get_shell_owner(controller)
	if(isnotnull(owner) && owner != controller)
		return "It's linked to somebody else."
	return null

/mob/living/silicon/robot/proc/can_be_controlled_by(mob/living/silicon/controller)
	return isnull(get_control_problem(controller))

// AIs can take control of shells by clicking on them.
/mob/living/silicon/robot/attack_ai(mob/living/silicon/ai/user)
	if(!isAI(user) || !is_shell)
		return ..()
	user.control_shell(src)

// Called before our new controller's player is moved into us.
/mob/living/silicon/robot/proc/start_shell_control(mob/living/silicon/controller)
	SHOULD_CALL_PARENT(TRUE)

	shell_controller = controller
	lawsync()
	updatename()
	updateicon()
	add_release_control()

// Called after our controller's player has left us.
/mob/living/silicon/robot/proc/stop_shell_control()
	SHOULD_CALL_PARENT(TRUE)

	shell_controller = null
	laws = new default_law_type() // We were using our controller's own laws.
	lawsync()
	updatename()
	updateicon()
	remove_release_control()

// Cuts the link between us and whoever controls us, so that somebody else can.
/mob/living/silicon/robot/proc/reset_shell_owner()
	if(!is_shell)
		return
	shell_controller?.return_from_shell("The connection to your [shell_noun] has been severed!")
	set_connected_ai(null)

// Lets our controller go back to their own body, with either a verb or a button.
/mob/living/silicon/robot/proc/add_release_control()
	verbs.Add(/mob/living/silicon/robot/proc/release_control)
	release_action = new /datum/action/release_control(shell_controller)
	release_action.grant(src)

/mob/living/silicon/robot/proc/remove_release_control()
	verbs.Remove(/mob/living/silicon/robot/proc/release_control)
	QDEL_NULL(release_action)

/mob/living/silicon/robot/proc/release_control()
	set category = "Robot Commands"
	set name = "Release Control"
	set desc = "Stop controlling this shell and return to your own body."

	shell_controller?.return_from_shell()

/datum/action/release_control
	name = "Release Control"
	button_icon = 'icons/hud/silicon_action.dmi'

/datum/action/release_control/New(mob/living/silicon/controller)
	. = ..()
	button_icon_state = controller.release_icon_state

/datum/action/release_control/trigger()
	. = ..()
	if(!.)
		return
	var/mob/living/silicon/robot/shell = owner
	shell.release_control()