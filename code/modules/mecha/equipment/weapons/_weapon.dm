/obj/item/mecha_equipment/weapon
	name = "mecha weapon"
	origin_tech = alist(/decl/tech/materials = 3, /decl/tech/combat = 3)

	mecha_types = MECHA_TYPE_COMBAT

	equip_range = MECHA_EQUIP_RANGED

	destruction_sound = 'sound/mecha/voice/weapdestr.ogg'

	attaches_to_string = "<em><i>combat</i></em> exosuits"

	var/projectile //Type of projectile fired.
	var/fire_mode = GUN_MODE_PULSE //Whether projectiles which can be beams are fired as pulses or beams.
	var/projectiles = 1 //Amount of projectiles loaded.
	var/projectiles_per_shot = 1 //Amount of projectiles fired per single shot.
	var/deviation = 0 //Inaccuracy of shots.
	var/fire_cooldown = 0 //Duration of sleep between firing projectiles in single shot.
	var/fire_sound //Sound played while firing.
	var/fire_volume = 50 //How loud it is played.
	var/auto_rearm = 0 //Does the weapon reload itself after each shot?

/obj/item/mecha_equipment/weapon/action_checks(atom/target)
	if(projectiles <= 0)
		return FALSE
	return ..()

/obj/item/mecha_equipment/weapon/action(atom/target)
	if(!..())
		return FALSE
	var/turf/curloc = chassis.loc
	var/turf/targloc = GET_TURF(target)
	if(isnull(curloc) || isnull(targloc))
		return FALSE

	chassis.visible_message(SPAN_WARNING("[chassis] fires [src]!"))
	occupant_message(SPAN_WARNING("You fire [src]!"))
	log_message("Fired from [src], targeting [target].")

	for(var/i in 1 to min(projectiles, projectiles_per_shot))
		targloc = GET_TURF(target) || targloc // The target could have moved since our last shot.
		var/turf/aimloc = targloc
		if(deviation)
			aimloc = locate(targloc.x + GaussRandRound(deviation, 1), targloc.y + GaussRandRound(deviation, 1), targloc.z)
		if(!aimloc || aimloc == curloc)
			break
		playsound(chassis, fire_sound, fire_volume, 1)
		projectiles--
		var/P = new projectile(curloc)
		Fire(P, target, aimloc)
		if(fire_cooldown)
			sleep(fire_cooldown)

	if(auto_rearm)
		projectiles = projectiles_per_shot

	start_cooldown(projectiles_per_shot)
	return TRUE

/obj/item/mecha_equipment/weapon/proc/Fire(atom/A, atom/target, turf/aimloc)
	var/obj/projectile/P = A
	if(fire_mode == GUN_MODE_BEAM)
		P.become_beam()
	var/turf/targloc = GET_TURF(target)
	if(isnull(targloc)) // The target doesn't exist anymore, so just shoot where it was.
		target = aimloc
		targloc = aimloc
	P.launch(target, chassis.occupant || chassis, src, "chest", aimloc.x - targloc.x, aimloc.y - targloc.y)