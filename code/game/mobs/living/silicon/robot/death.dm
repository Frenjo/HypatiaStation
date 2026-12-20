/mob/living/silicon/robot/dust()
	//Delete the MMI first so that it won't go popping out.
	if(mmi)
		qdel(mmi)
	..()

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