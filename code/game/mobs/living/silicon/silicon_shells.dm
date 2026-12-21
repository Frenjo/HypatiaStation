/*
 * Shell Control
 *
 * Any silicon can remotely control a cyborg which has been set up as a shell, see robot/robot_shells.dm for their side of it.
 * The player's mind moves into the shell while they're controlling it, so they keep any special roles that they have.
 */
// Returns a message about why we can't control shells at the moment, or null if we can.
/mob/living/silicon/proc/get_shell_problem()
	if(stat != CONSCIOUS)
		return "You are incapacitated!"
	return null

/mob/living/silicon/ai/get_shell_problem()
	if(!CONFIG_GET(/decl/configuration_entry/allow_ai_shells))
		return "Remotely controlled shells aren't allowed on this station."
	if(isnotnull(parent)) // Our mind has to be able to get back to our core.
		return "You can't control a shell from inside of an APC."
	if(aiRestorePowerRoutine != AI_POWER_RESTORATION_OFF)
		return "Your core lacks power, so your wireless networking module is offline."
	if(control_disabled)
		return "Your wireless networking module is offline."
	return ..()

// Returns every shell that we could take control of.
/mob/living/silicon/proc/get_available_shells()
	RETURN_TYPE(/list/mob/living/silicon/robot)

	. = list()
	for(var/mob/living/silicon/robot/shell in GLOBL.living_mob_list)
		if(shell.can_be_controlled_by(src))
			. += shell

// Asks our player which shell they want to control.
/mob/living/silicon/proc/select_shell()
	var/problem = get_shell_problem()
	if(isnotnull(problem))
		to_chat(src, SPAN_WARNING(problem))
		return

	var/list/mob/living/silicon/robot/shells = get_available_shells()
	if(!length(shells))
		to_chat(src, SPAN_WARNING("No usable shells detected."))
		return

	var/mob/living/silicon/robot/shell = input(src, "Which shell do you want to control?", "Deploy to Shell") as null | anything in shells
	if(isnotnull(shell))
		control_shell(shell)

// Moves our player into the provided shell. Returns TRUE if they're now controlling it.
/mob/living/silicon/proc/control_shell(mob/living/silicon/robot/shell)
	if(isnull(mind) || isnotnull(deployed_shell))
		return FALSE
	var/problem = get_shell_problem()
	if(isnotnull(problem))
		to_chat(src, SPAN_WARNING(problem))
		return FALSE
	if(GC_DESTROYED(shell))
		return FALSE
	problem = shell.get_control_problem(src)
	if(isnotnull(problem))
		to_chat(src, SPAN_WARNING("You can't take control of \the [shell]. [problem]"))
		return FALSE

	deployed_shell = shell // This needs to be set first, so that we aren't treated as having lost our player.
	shell.start_shell_control(src)
	mind.transfer_to(shell)
	to_chat(shell, SPAN_NOTICE("You are now remotely controlling a shell. Use the <b>Release Control</b> verb to return to your own body."))
	return TRUE

// Brings our player back from the shell that they're controlling, if there is one.
/mob/living/silicon/proc/return_from_shell(message)
	var/mob/living/silicon/robot/shell = deployed_shell
	if(isnull(shell))
		return

	deployed_shell = null
	shell.mind?.transfer_to(src)
	shell.stop_shell_control()
	if(isnotnull(message))
		to_chat(src, SPAN_DANGER(message))
	show_laws()

// Brings our player back if something has stopped us from controlling our shell. This needs calling from Life().
/mob/living/silicon/proc/check_deployed_shell()
	if(isnull(deployed_shell))
		return
	if(isnull(deployed_shell.key)) // Our player has ghosted, so this just frees the shell for somebody else.
		return_from_shell()
		return
	var/problem = get_shell_problem()
	if(isnotnull(problem))
		return_from_shell(problem)

/mob/living/silicon/ai/proc/deploy_to_shell()
	set category = PANEL_AI_COMMANDS
	set name = "Deploy to Shell"

	select_shell()

// The button which does the same thing. It's red whenever we can't control any shells.
/datum/action/deploy_to_shell
	name = "Deploy to Shell"
	button_icon = 'icons/hud/silicon_action.dmi'
	button_icon_state = "ai_shell"

/datum/action/deploy_to_shell/get_problem()
	var/mob/living/silicon/controller = owner
	return controller.get_shell_problem()

/datum/action/deploy_to_shell/trigger()
	. = ..()
	if(!.)
		return
	var/mob/living/silicon/controller = owner
	controller.select_shell()