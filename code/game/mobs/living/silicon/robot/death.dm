/mob/living/silicon/robot/dust()
	//Delete the MMI first so that it won't go popping out.
	if(mmi)
		qdel(mmi)
	..()

// Brings us back online after we've died, without repairing us.
/mob/living/silicon/robot/proc/reboot()
	if(stat != DEAD)
		return
	GLOBL.dead_mob_list.Remove(src)
	GLOBL.living_mob_list |= src
	stat = CONSCIOUS
	tod = null
	add_silicon_verbs()
	update_canmove()
	updateicon()

/mob/living/silicon/robot/death(gibbed)
	shell_controller?.return_from_shell("The connection to your [shell_noun] has been lost!")
	if(camera)
		camera.status = 0

	if(model)
		var/obj/item/gripper/G = locate(/obj/item/gripper) in model
		if(G)
			G.drop_item()

	sql_report_cyborg_death(src)

	..(gibbed)