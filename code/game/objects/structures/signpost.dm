/obj/structure/signpost
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "signpost"
	anchored = TRUE
	density = TRUE

/obj/structure/signpost/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE

	attack_hand(user)
	return I.would_hit(user)

/obj/structure/signpost/attack_hand(mob/user)
	switch(alert(user, "Travel back to ss13?", , "Yes", "No"))
		if("Yes")
			if(user.z != src.z)
				return
			user.loc.loc.Exited(user)
			user.forceMove(pick(GLOBL.latejoin))
		if("No")
			return