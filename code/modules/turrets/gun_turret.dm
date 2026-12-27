/*
 * Gun Turret
 *
 * This isn't used anywhere, it can only be spawned by admins.
 */
/obj/structure/turret/gun_turret
	name = "Gun Turret"
	density = TRUE
	anchored = TRUE
	var/cooldown = 20
	var/projectiles = 100
	var/projectiles_per_shot = 2
	var/spread = 7 // The most that shots can be off target by, in degrees either way.
	var/list/exclude = list()
	var/atom/cur_target
	var/scan_range = 7
	var/health = 40
	var/list/scan_for = list("human" = 0, "cyborg" = 0, "mecha" = 0, "alien" = 1)
	var/on = 0
	icon = 'icons/obj/turrets.dmi'
	icon_state = "gun_turret"

/obj/structure/turret/gun_turret/proc/take_damage(damage)
	src.health -= damage
	if(src.health <= 0)
		qdel(src)
	return

/obj/structure/turret/gun_turret/bullet_act(obj/projectile/Proj)
	take_damage(Proj.damage)
	..()
	return

/obj/structure/turret/gun_turret/ex_act()
	qdel(src)
	return

/obj/structure/turret/gun_turret/emp_act()
	qdel(src)
	return

/obj/structure/turret/gun_turret/meteorhit()
	qdel(src)
	return

/obj/structure/turret/gun_turret/attack_hand(mob/user)
	user.set_machine(src)
	var/dat = {"<html>
					<head><title>[src] Control</title></head>
					<body>
					<b>Power: </b><a href='byond://?src=\ref[src];power=1'>[on?"on":"off"]</a><br>
					<b>Scan Range: </b><a href='byond://?src=\ref[src];scan_range=-1'>-</a> [scan_range] <a href='byond://?src=\ref[src];scan_range=1'>+</a><br>
					<b>Scan for: </b>"}
	for(var/scan in scan_for)
		dat += "<div style=\"margin-left: 15px;\">[scan] (<a href='byond://?src=\ref[src];scan_for=[scan]'>[scan_for[scan]?"Yes":"No"]</a>)</div>"

	dat += {"<b>Ammo: </b>[max(0, projectiles)]<br>
				</body>
				</html>"}
	SHOW_BROWSER(user, dat, "window=turret")
	onclose(user, "turret")
	return

/obj/structure/turret/gun_turret/attack_ai(mob/user)
	return attack_hand(user)

/obj/structure/turret/gun_turret/Topic(href, href_list)
	. = ..()
	if(href_list["power"])
		src.on = !src.on
		if(src.on)
			spawn(50)
				if(src)
					src.process()
	if(href_list["scan_range"])
		scan_range = clamp(scan_range + text2num(href_list["scan_range"]), 1, 8)
	if(href_list["scan_for"])
		if(href_list["scan_for"] in scan_for)
			scan_for[href_list["scan_for"]] = !scan_for[href_list["scan_for"]]
	src.updateUsrDialog()
	return

/obj/structure/turret/gun_turret/proc/validate_target(atom/target)
	if(get_dist(target, src) > scan_range)
		return FALSE
	if(ismob(target))
		var/mob/M = target
		if(!M.stat && !M.is_lying_down())	//ninjas can't catch you if you're lying
			return TRUE
	else if(ismecha(target))
		return TRUE
	return FALSE

/obj/structure/turret/gun_turret/process()
	spawn()
		while(on)
			if(projectiles <= 0)
				on = 0
				return
			if(cur_target && !validate_target(cur_target))
				cur_target = null
			if(!cur_target)
				cur_target = get_target()
			fire(cur_target)
			sleep(cooldown)
	return

/obj/structure/turret/gun_turret/proc/get_target()
	var/list/pos_targets = list()
	var/target = null
	if(scan_for["human"])
		for(var/mob/living/carbon/human/M in oview(scan_range, src))
			if(M.is_lesser_form())
				continue
			if(M.stat || M.lying || (M in exclude))
				continue
			pos_targets += M
	if(scan_for["cyborg"])
		for(var/mob/living/silicon/M in oview(scan_range, src))
			if(M.stat || M.lying || (M in exclude))
				continue
			pos_targets += M
	if(scan_for["mecha"])
		for(var/obj/mecha/M in oview(scan_range, src))
			if(M in exclude)
				continue
			pos_targets += M
	if(scan_for["alien"])
		for(var/mob/living/carbon/alien/M in oview(scan_range, src))
			if(M.stat || M.lying || (M in exclude))
				continue
			pos_targets += M
	if(length(pos_targets))
		target = pick(pos_targets)
	return target

/obj/structure/turret/gun_turret/proc/fire(atom/target)
	if(!target)
		cur_target = null
		return
	src.set_dir(get_dir(src, target))
	var/turf/targloc = GET_TURF(target)
	var/target_x = targloc.x
	var/target_y = targloc.y
	var/target_z = targloc.z
	targloc = null
	spawn()
		for(var/i in 1 to min(projectiles, projectiles_per_shot))
			if(!src)
				break
			var/turf/curloc = GET_TURF(src)
			targloc = locate(target_x, target_y, target_z)
			if(isnull(targloc) || isnull(curloc))
				continue
			if(targloc == curloc)
				continue
			playsound(src, 'sound/weapons/gun/gunshot.ogg', 50, 1)
			var/obj/projectile/A = new /obj/projectile(curloc)
			src.projectiles--
			A.launch(targloc, src, null, null, spread)
			sleep(2)
	return