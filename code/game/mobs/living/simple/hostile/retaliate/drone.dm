
//malfunctioning combat drones
/mob/living/simple/hostile/retaliate/malf_drone
	name = "combat drone"
	desc = "An automated combat drone armed with state of the art weaponry and shielding."
	icon_state = "drone3"
	icon_living = "drone3"
	icon_dead = "drone_dead"
	speak_chance = 5
	turns_per_move = 3
	response_help = "pokes the"
	response_disarm = "gently pushes aside the"
	response_harm = "hits the"
	speak = list("ALERT.", "Hostile-ile-ile entities dee-twhoooo-wected.", "Threat parameterszzzz- szzet.", "Bring sub-sub-sub-systems uuuup to combat alert alpha-a-a.")
	emote_see = list("beeps menacingly.", "whirrs threateningly.", "scans its immediate vicinity.")
	a_intent = "harm"
	stop_automated_movement_when_pulled = FALSE
	health = 300
	maxHealth = 300
	speed = 8
	destroy_surroundings = 0

	death_message = "suddenly breaks apart."

	// Drones aren't affected by atmos.
	min_oxy = 0
	max_tox = 0
	max_co2 = 0
	minbodytemp = 0

	factions = list("malf_drone")

	var/datum/effect/system/ion_trail_follow/ion_trail

	//the drone randomly switches between these states because it's malfunctioning
	var/hostile_drone = 0
	//0 - retaliate, only attack enemies that attack it
	//1 - hostile, attack everything that comes near

	var/turf/patrol_target
	var/explode_chance = 1
	var/disabled = 0
	var/exploding = 0

	var/has_loot = 1

/mob/living/simple/hostile/retaliate/malf_drone/New()
	..()
	ion_trail = new
	ion_trail.set_up(src)
	ion_trail.start()

/mob/living/simple/hostile/retaliate/malf_drone/add_ranged_attacker()
	if(prob(5))
		add_component(/datum/component/ranged_attacker, /obj/projectile/energy/beam/pulse/drone, 'sound/weapons/gun/pulse2.ogg', 3, 6 SECONDS, "fire", GUN_MODE_BEAM)
	else
		add_component(/datum/component/ranged_attacker, /obj/projectile/energy/beam/laser/drone, 'sound/weapons/gun/laser3.ogg', 3, 6 SECONDS, "fire", GUN_MODE_BEAM)

/mob/living/simple/hostile/retaliate/malf_drone/Process_Spacemove(check_drift = 0)
	return TRUE

/*
// This did literally exactly the same thing as the new parent proc does.
/mob/living/simple/hostile/retaliate/malf_drone/list_targets()
	if(hostile_drone)
		return view(src, 10)
	else
		return ..()
*/

//self repair systems have a chance to bring the drone back to life
/mob/living/simple/hostile/retaliate/malf_drone/Life()
	//emps and lots of damage can temporarily shut us down
	if(disabled > 0)
		stat = UNCONSCIOUS
		icon_state = "drone_dead"
		disabled--
		wander = FALSE
		speak_chance = 0
		if(disabled <= 0)
			stat = CONSCIOUS
			icon_state = "drone0"
			wander = TRUE
			speak_chance = 5

	//repair a bit of damage
	if(prob(1))
		visible_message(SPAN_WARNING("[icon2html(src, viewers(src))] [src] shudders and shakes as some of it's damaged systems come back online."))
		make_sparks(3, TRUE, src)
		health += rand(25,100)

	//spark for no reason
	if(prob(5))
		make_sparks(3, TRUE, src)

	//sometimes our targetting sensors malfunction, and we attack anyone nearby
	if(prob(disabled ? 0 : 1))
		if(hostile_drone)
			visible_message(SPAN_INFO("[icon2html(src, viewers(src))] [src] retracts several targetting vanes, and dulls it's running lights."))
			hostile_drone = 0
		else
			visible_message(SPAN_WARNING("[icon2html(src, viewers(src))] [src] suddenly lights up, and additional targetting vanes slide into place."))
			hostile_drone = 1

	if(health / maxHealth > 0.9)
		icon_state = "drone3"
		explode_chance = 0
	else if(health / maxHealth > 0.7)
		icon_state = "drone2"
		explode_chance = 0
	else if(health / maxHealth > 0.5)
		icon_state = "drone1"
		explode_chance = 0.5
	else if(health / maxHealth > 0.3)
		icon_state = "drone0"
		explode_chance = 5
	else if(health > 0)
		//if health gets too low, shut down
		icon_state = "drone_dead"
		exploding = 0
		if(!disabled)
			if(prob(50))
				visible_message(SPAN_INFO("[icon2html(src, viewers(src))] [src] suddenly shuts down!"))
			else
				visible_message(SPAN_INFO("[icon2html(src, viewers(src))] [src] suddenly lies still and quiet."))
			disabled = rand(150, 600)
			walk(src, 0)

	if(exploding && prob(20))
		if(prob(50))
			visible_message(SPAN_WARNING("[icon2html(src, viewers(src))] [src] begins to spark and shake violenty!"))
		else
			visible_message(SPAN_WARNING("[icon2html(src, viewers(src))] [src] sparks and shakes like it's about to explode!"))
		make_sparks(3, TRUE, src)

	if(!exploding && !disabled && prob(explode_chance))
		exploding = 1
		stat = UNCONSCIOUS
		wander = TRUE
		walk(src,0)
		spawn(rand(50, 150))
			if(!disabled && exploding)
				explosion(GET_TURF(src), 0, 1, 4, 7)
				//proc/explosion(turf/epicenter, devastation_range, heavy_impact_range, light_impact_range, flash_range, adminlog = 1)
	..()

//ion rifle!
/mob/living/simple/hostile/retaliate/malf_drone/emp_act(severity)
	health -= rand(3,15) * (severity + 1)
	disabled = rand(150, 600)
	hostile_drone = 0
	walk(src,0)

/mob/living/simple/hostile/retaliate/malf_drone/death()
	..(null)
	qdel(src)

/mob/living/simple/hostile/retaliate/malf_drone/Destroy()
	//some random debris left behind
	if(has_loot)
		make_sparks(3, TRUE, src)
		var/obj/O

		//shards
		O = new /obj/item/shard(loc)
		step_to(O, GET_TURF(pick(view(7, src))))
		if(prob(75))
			O = new /obj/item/shard(loc)
			step_to(O, GET_TURF(pick(view(7, src))))
		if(prob(50))
			O = new /obj/item/shard(loc)
			step_to(O, GET_TURF(pick(view(7, src))))
		if(prob(25))
			O = new /obj/item/shard(loc)
			step_to(O, GET_TURF(pick(view(7, src))))

		//rods
		O = new /obj/item/stack/rods(loc)
		step_to(O, GET_TURF(pick(view(7, src))))
		if(prob(75))
			O = new /obj/item/stack/rods(loc)
			step_to(O, GET_TURF(pick(view(7, src))))
		if(prob(50))
			O = new /obj/item/stack/rods(loc)
			step_to(O, GET_TURF(pick(view(7, src))))
		if(prob(25))
			O = new /obj/item/stack/rods(loc)
			step_to(O, GET_TURF(pick(view(7, src))))

		//plasteel
		O = new /obj/item/stack/sheet/plasteel(loc)
		step_to(O, GET_TURF(pick(view(7, src))))
		if(prob(75))
			O = new /obj/item/stack/sheet/plasteel(loc)
			step_to(O, GET_TURF(pick(view(7, src))))
		if(prob(50))
			O = new /obj/item/stack/sheet/plasteel(loc)
			step_to(O, GET_TURF(pick(view(7, src))))
		if(prob(25))
			O = new /obj/item/stack/sheet/plasteel(loc)
			step_to(O, GET_TURF(pick(view(7, src))))

		// Also drops 1 to 4 different dummy circuit boards, which can be deconstructed for research.
		var/list/board_types = list( // The name of each board = the tech that it gives.
			"drone CPU motherboard" = /decl/tech/programming,
			"drone neural interface" = /decl/tech/biotech,
			"drone suspension processor" = /decl/tech/magnets,
			"drone shielding controller" = /decl/tech/bluespace,
			"drone power capacitor" = /decl/tech/power_storage,
			"drone hull reinforcer" = /decl/tech/materials,
			"drone auto-repair system" = /decl/tech/engineering,
			"drone plasma overcharge counter" = /decl/tech/plasma,
			"drone targeting circuit" = /decl/tech/combat,
			"corrupted drone morality core" = /decl/tech/syndicate
		)
		for(var/i in 1 to rand(1, 4))
			var/board_name = pick(board_types)
			var/obj/item/circuitboard/board = new /obj/item/circuitboard(loc)
			board.name = "circuit board ([board_name])"
			board.origin_tech = alist(board_types[board_name] = rand(3, 6))
			board_types.Remove(board_name)

	return ..()

/obj/projectile/energy/beam/laser/drone
	damage = 15

/obj/projectile/energy/beam/pulse/drone
	damage = 10
