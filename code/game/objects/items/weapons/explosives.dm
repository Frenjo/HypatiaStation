/obj/item/plastique
	name = "plastic explosives"
	desc = "Used to put holes in specific areas without too much extra hole."
	gender = PLURAL
	icon = 'icons/obj/items/assemblies/assemblies.dmi'
	icon_state = "plastic-explosive0"
	item_state = "plasticx"
	item_flags = ITEM_FLAG_NO_BLUDGEON
	w_class = WEIGHT_CLASS_SMALL
	origin_tech = alist(/decl/tech/syndicate = 2)

	var/datum/wires/explosive/c4/wires = null
	var/timer = 10
	var/atom/target = null
	var/open_panel = 0
	var/mutable_appearance/plastic_overlay = null

/obj/item/plastique/New()
	wires = new(src)
	plastic_overlay = mutable_appearance('icons/obj/items/assemblies/assemblies.dmi', "plastic-explosive2")
	..()

/obj/item/plastique/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(
			tool, user, src,
			message = SPAN_NOTICE("You [open_panel ? "close" : "open"] the wire panel on \the [src]."),
			others_message = SPAN_NOTICE("[user] [open_panel ? "close" : "open"]s the wire panel on \the [src]."),
			heard_message = SPAN_INFO("You hear someone using a screwdriver.")
		))
			open_panel = !open_panel
		return TRUE

	if(iswirecutter(tool) || ismultitool(tool) || istype(tool, /obj/item/assembly/signaler))
		wires.Interact(user)
		return TRUE

	return ..()

/obj/item/plastique/attack_self(mob/user)
	var/newtime = input(usr, "Please set the timer.", "Timer", 10) as num
	if(user.get_active_hand() == src)
		newtime = clamp(newtime, 10, 60000)
		timer = newtime
		to_chat(user, SPAN_INFO("Timer set for [timer] seconds."))

/obj/item/plastique/afterattack(atom/movable/target, mob/user, flag)
	if(!flag)
		return
	if(ismob(target) || (istype(target, /turf/closed/wall/shuttle) || istype(target, /turf/open/floor/shuttle)) || isnotnull(target.get_storage()))
		return

	to_chat(user, SPAN_INFO("Planting explosives..."))
	if(do_after(user, 50) && in_range(user, target))
		user.drop_item()
		src.target = target
		loc = null

		if(ismob(target))
			var/mob/victim = target
			user.attack_log += "\[[time_stamp()]\] <font color='red'> [user.real_name] tried planting [name] on [victim.real_name] ([victim.ckey])</font>"
			message_admins("[key_name(user, user.client)](<A href='byond://?_src_=holder;adminmoreinfo=\ref[user]'>?</A>) planted [src.name] on [key_name(target)](<A href='byond://?_src_=holder;adminmoreinfo=\ref[target]'>?</A>) with [timer] second fuse",0,1)
			user.visible_message(SPAN_DANGER("[user.name] finished planting an explosive on [target.name]!"))
			log_game("[key_name(user)] planted [src.name] on [key_name(target)] with [timer] second fuse")
		else
			message_admins("[key_name(user, user.client)](<A href='byond://?_src_=holder;adminmoreinfo=\ref[user]'>?</A>) planted [src.name] on [target.name] at ([target.x],[target.y],[target.z] - <A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[target.x];Y=[target.y];Z=[target.z]'>JMP</a>) with [timer] second fuse",0,1)
			log_game("[key_name(user)] planted [src.name] on [target.name] at ([target.x],[target.y],[target.z]) with [timer] second fuse")

		target.add_overlay(plastic_overlay)

		to_chat(user, SPAN_INFO("Bomb has been planted. Timer counting down from [timer]."))
		spawn(timer*10)
			explode(GET_TURF(target))

/obj/item/plastique/proc/explode(var/location)
	if(!target)
		target = get_atom_on_turf(src)
	if(!target)
		target = src
	if(location)
		explosion(location, -1, -1, 2, 3)

	if(target)
		if (istype(target, /turf/closed/wall))
			var/turf/closed/wall/W = target
			W.dismantle_wall(1)
		else if(isliving(target))
			target.ex_act(EX_ACT_HEAVY) // c4 can't gib mobs anymore.
		else
			target.ex_act(EX_ACT_DEVASTATING)
	if(target)
		target.remove_overlay(plastic_overlay)
	qdel(src)

/obj/item/plastique/attack(mob/M, mob/user, def_zone)
	return