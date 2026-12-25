/*
 * Robot Verbs
 */

/*
 * Namepick
 */
/mob/living/silicon/robot/verb/namepick()
	set category = "Robot Commands"
	set name = "Namepick"

	if(custom_name)
		return FALSE

	spawn(0)
		var/newname
		newname = input(src,"You are a robot. Enter a name, or leave blank for the default name.", "Name change","") as text
		if(newname != "")
			custom_name = newname

		updatename()
		updateicon()

/*
 * Reset Identity Codes
 */
/mob/living/silicon/robot/proc/reset_identity_codes()
	set category = "Robot Commands"
	set name = "Reset Identity Codes"
	set desc = "Scrambles your security and identification codes and resets your current buffers. Unlocks you, permanently severs you from your AI and the robotics console and will deactivate your camera system."

	if(isnotnull(src))
		unlink_self()
		to_chat(src, "Buffers flushed and reset. Camera system shutdown. All systems operational.")
		verbs.Remove(/mob/living/silicon/robot/proc/reset_identity_codes)

/mob/living/silicon/robot/proc/unlink_self()
	reset_shell_owner()
	set_connected_ai(null)
	lawupdate = FALSE
	lockcharge = 0
	canmove = TRUE
	scrambledcodes = TRUE

	// Disconnect it's camera so it's not so easily tracked.
	if(isnotnull(camera))
		camera.network = list()
		global.CTcameranet.remove_camera(camera)

/*
 * Activate Held Object
 */
/mob/living/silicon/robot/mode()
	set category = PANEL_IC
	set name = "Activate Held Object"
	set src = usr

	var/obj/item/W = get_active_hand()
	if(isnotnull(W))
		W.attack_self(src)

/*
 * Set Pose
 */
/mob/living/silicon/robot/verb/pose()
	set category = PANEL_IC
	set name = "Set Pose"
	set desc = "Sets a description which will be shown when someone examines you."

	pose = copytext(sanitize(input(usr, "This is [src]. It is...", "Pose", null) as text), 1, MAX_MESSAGE_LEN)

/*
 * Set Flavour Text
 */
/mob/living/silicon/robot/verb/set_flavour()
	set category = PANEL_IC
	set name = "Set Flavour Text"
	set desc = "Sets an extended description of your character's features."

	flavor_text = copytext(sanitize(input(usr, "Please enter your new flavour text.", "Flavour text", null) as text), 1)