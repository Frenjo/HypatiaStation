/*
 * Shells
 *
 * These are empty cyborgs which are remotely controlled by another silicon, see silicon_shells.dm for their side of it.
 */
/mob/living/silicon/robot
	var/is_shell = FALSE // Whether we can be remotely controlled.
	var/shell_noun = "shell" // What our controller calls us.
	var/mob/living/silicon/shell_controller = null // Who's currently controlling us.

// Returns TRUE if we're a shell which nobody's using.
/mob/living/silicon/robot/proc/is_empty_shell()
	return is_shell && isnull(shell_controller)

// Returns the only silicon which can control us, or null if anyone can.
/mob/living/silicon/robot/proc/get_shell_owner()
	RETURN_TYPE(/mob/living/silicon)

	return connected_ai?.stat == DEAD ? null : connected_ai // Somebody else can take over if our owner dies.

/mob/living/silicon/robot/proc/can_be_controlled_by(mob/living/silicon/controller)
	if(!is_shell || stat == DEAD || isnotnull(shell_controller) || isnotnull(key))
		return FALSE
	var/mob/living/silicon/owner = get_shell_owner()
	return isnull(owner) || owner == controller

// Called before our new controller's player is moved into us.
/mob/living/silicon/robot/proc/start_shell_control(mob/living/silicon/controller)
	SHOULD_CALL_PARENT(TRUE)

	shell_controller = controller
	lawsync()
	updatename()
	updateicon()
	verbs.Add(/mob/living/silicon/robot/proc/release_control)

// Called after our controller's player has left us.
/mob/living/silicon/robot/proc/stop_shell_control()
	SHOULD_CALL_PARENT(TRUE)

	shell_controller = null
	laws = new default_law_type() // We were using our controller's own laws.
	lawsync()
	updatename()
	updateicon()
	verbs.Remove(/mob/living/silicon/robot/proc/release_control)

// Cuts the link between us and whoever controls us, so that somebody else can.
/mob/living/silicon/robot/proc/reset_shell_owner()
	if(!is_shell)
		return
	shell_controller?.return_from_shell("The connection to your [shell_noun] has been severed!")
	connected_ai?.connected_robots.Remove(src)
	connected_ai = null

/mob/living/silicon/robot/proc/release_control()
	set category = "Robot Commands"
	set name = "Release Control"
	set desc = "Stop controlling this shell and return to your own body."

	shell_controller?.return_from_shell()