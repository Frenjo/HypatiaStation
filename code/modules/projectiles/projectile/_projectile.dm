/*
#define BRUTE "brute"
#define BURN "burn"
#define TOX "tox"
#define OXY "oxy"
#define CLONE "clone"

#define ADD "add"
#define SET "set"
*/

/obj/projectile
	name = "projectile"
	icon = 'icons/obj/weapons/projectiles.dmi'
	icon_state = "bullet"

	density = TRUE
	anchored = TRUE // There's a reason this is here, Mport. God fucking damn it -Agouri. Find&Fix by Pete. The reason this is here is to stop the curving of emitter shots.
	mouse_opacity = FALSE
	animate_movement = NO_STEPS

	pass_flags = PASS_FLAG_TABLE
	obj_flags = OBJ_FLAG_UNACIDABLE

	var/bumped = FALSE		// Prevents it from hitting more than one guy at once
	var/def_zone = ""		// Aiming at
	var/mob/firer = null	// Who shot it
	var/silenced = FALSE		// Attack message
	var/yo = null
	var/xo = null
	var/current = null
	var/obj/shot_from = null // the object which shot us
	var/atom/original = null // the original target clicked
	var/turf/starting = null // the projectile's starting turf
	var/list/permutated = list() // we've passed through these atoms, don't try to hit them again

	var/p_x = 16
	var/p_y = 16 // the pixel location of the tile that the player clicked. Default is the center

	var/damage = 10
	var/damage_type = BRUTE //BRUTE, BURN, TOX, OXY, CLONE are the only things that should be in here
	var/nodamage = FALSE //Determines if the projectile will skip any damage inflictions
	var/flag = "bullet" //Defines what armor to use when it hits things. Must be set to bullet, laser, energy, or bomb	//Cael - bio and rad are also valid
	var/projectile_type = /obj/projectile
	var/kill_count = 50 //This will de-increment every process(). When 0, it will delete the projectile.

	// Effects
	var/stun = 0
	var/weaken = 0
	var/paralyze = 0
	var/irradiate = 0
	var/stutter = 0
	var/eyeblur = 0
	var/drowsy = 0
	var/agony = 0
	var/embed = 0 // whether or not the projectile can embed itself in the mob

	var/hitscan = FALSE // Whether the projectile hits instantly, like a beam.
	var/has_beam_mode = FALSE // Whether the projectile can be turned into a beam with become_beam().
	var/datum/plot_vector/trajectory // Used to plot the path of the projectile.
	var/datum/vector_loc/location // The projectile's current location in pixel space.

	var/matrix/effect_transform // Matrix to rotate and scale projectile effects - putting it here so it doesn't have to be recreated multiple times.
	// Visual effect types for the projectile.
	var/muzzle_type = null
	var/tracer_type = null
	var/impact_type = null

/obj/projectile/Bump(atom/A)
	if(A == src)
		return FALSE
	if(A == firer)
		loc = A.loc
		return FALSE //cannot shoot yourself

	if(bumped || (A in permutated))
		return FALSE

	var/distance = get_dist(starting, loc)
	var/passthrough = FALSE // If the projectile should keep flying.

	bumped = TRUE
	if(ismob(A))
		var/mob/M = A
		if(isliving(A))
			passthrough = !attack_mob(M, distance)
		else
			passthrough = TRUE // So that ghosts don't stop bullets.
	else
		passthrough = (A.bullet_act(src, def_zone) == -1) // Backwards compatibility.
		if(isturf(A))
			for(var/obj/O in A)
				O.bullet_act(src)
			for(var/mob/M in A)
				attack_mob(M, distance)

	// Penetrating projectiles can pass through things outside of this.
	if(!passthrough && on_penetrate(A))
		passthrough = TRUE

	// If the bullet passes through a dense object...
	if(passthrough)
		if(isnotnull(A))
			// Moves ourselves onto A so we can continue on our way.
			loc = GET_TURF(A)
			permutated.Add(A)
		bumped = FALSE // Resets the bumped variable.
		return FALSE

	// Stop flying.
	on_impact(A)

	density = FALSE
	invisibility = INVISIBILITY_MAXIMUM
	qdel(src)
	return TRUE

/obj/projectile/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	if(air_group || height == 0)
		return TRUE
	if(istype(mover, /obj/projectile))
		return prob(95)
	return TRUE

/obj/projectile/process()
	var/first_step = TRUE

	// Plots the initial trajectory.
	setup_trajectory()

	spawn while(isnotnull(src) && isnotnull(loc))
		if(kill_count-- < 1)
			on_impact(loc)
			qdel(src)
			return
		if(!current || loc == current)
			current = locate(min(max(x + xo, 1), world.maxx), min(max(y + yo, 1), world.maxy), z)
		if(x == 1 || x == world.maxx || y == 1 || y == world.maxy)
			qdel(src)
			return

		trajectory.increment() // Increments the current location.
		location = trajectory.return_location(location) // Updates the locally stored location data.
		if(isnull(location))
			qdel(src) // If it's left the world, then kills it.
			return
		Move(location.return_turf())

		if(first_step)
			muzzle_effect(effect_transform)
			first_step = FALSE
		else if(!bumped)
			tracer_effect(effect_transform)

		if(!bumped && !isturf(original))
			if(loc == GET_TURF(original))
				if(!(original in permutated))
					Bump(original)

		if(!hitscan)
			sleep(1) // Adds delay if the projectile isn't hitscan.

/obj/projectile/proc/on_hit(atom/target, blocked = 0)
	if(blocked >= 2)
		return FALSE // Full block.
	if(!isliving(target))
		return FALSE
	if(issimple(target))
		return FALSE

	var/mob/living/L = target
	L.apply_effects(stun, weaken, paralyze, irradiate, stutter, eyeblur, drowsy, agony, blocked) // add in AGONY!
	return TRUE

// Called when the projectile stops flying because it hit something.
/obj/projectile/proc/on_impact(atom/A)
	impact_effect(effect_transform)
	return

// Returns TRUE if the projectile penetrates, FALSE if not.
/obj/projectile/proc/on_penetrate(atom/A)
	return FALSE

/obj/projectile/proc/check_fire(atom/target, mob/living/user) // Checks if you can hit them or not.
	if(!istype(target) || !istype(user))
		return 0

	if(user.Adjacent(target)) // There's nothing to trace through.
		return 1

	var/obj/projectile/test/trace = new /obj/projectile/test(get_step_to(user, target)) //Making the test....
	trace.target = target
	// Sets the flags to that of the real projectile.
	SET_ATOM_FLAGS(trace, atom_flags)
	SET_PASS_FLAGS(trace, pass_flags)
	trace.obj_flags = obj_flags
	trace.firer = user
	var/output = trace.process() // Test it!
	qdel(trace) // No need for it anymore
	return output // Send it back to the gun!

// Sets the click point of the projectile using mouse input params.
/obj/projectile/proc/set_clickpoint(params)
	var/list/mouse_control = params2list(params)
	if(mouse_control["icon-x"])
		p_x = text2num(mouse_control["icon-x"])
	if(mouse_control["icon-y"])
		p_y = text2num(mouse_control["icon-y"])

/*
 * Fires the projectile at a target. Everything which shoots should use this.
 *
 * source - Whoever or whatever is firing, which is where the projectile starts from.
 * launcher - The gun or exosuit weapon it came from, if any.
 * target_zone - The body part to aim for, which is whatever the source is aiming at by default.
 * x_offset/y_offset - How many tiles off target the shot is.
 */
/obj/projectile/proc/launch(atom/target, atom/source, atom/launcher, target_zone, x_offset = 0, y_offset = 0)
	var/turf/curloc = GET_TURF(source)
	var/turf/targloc = GET_TURF(target)
	if(!istype(targloc) || !istype(curloc))
		qdel(src)
		return FALSE

	if(ismob(source))
		firer = source
		def_zone = target_zone || firer.get_target_zone()
	else
		def_zone = target_zone

	original = target
	shot_from = launcher
	if(istype(launcher, /obj/item/gun))
		var/obj/item/gun/gun = launcher
		silenced = !!gun.silenced // This can be the silencer itself.

	forceMove(curloc)
	starting = curloc
	current = curloc

	if(targloc == curloc) // Shooting ourselves, or something on the same tile as us.
		if(isliving(target) && target != source)
			attack_mob(target, 0)
		else
			target.bullet_act(src, def_zone)
		on_impact(target)
		qdel(src)
		return TRUE

	xo = targloc.x - curloc.x + x_offset
	yo = targloc.y - curloc.y + y_offset
	if(xo == 0 && yo == 0) // We can't be so far off target that we don't go anywhere.
		xo = targloc.x - curloc.x
		yo = targloc.y - curloc.y

	spawn()
		process()

	return TRUE

// Turns the projectile into a beam, if it can be one. This has to be called before launch().
/obj/projectile/proc/become_beam()
	return

// Sends the projectile somewhere else, such as when it gets reflected.
/obj/projectile/proc/redirect(new_x, new_y, atom/source)
	var/turf/curloc = GET_TURF(source)
	var/turf/new_target = locate(new_x, new_y, curloc.z)
	if(isnull(new_target) || new_target == curloc)
		new_target = starting // Back to where it came from.
	if(new_target == curloc) // It was fired from the same tile.
		new_target = get_step(curloc, pick(GLOBL.cardinal))

	if(ismob(source))
		firer = source
	original = new_target
	starting = curloc
	current = curloc
	xo = new_target.x - curloc.x
	yo = new_target.y - curloc.y
	setup_trajectory()

// Called when the projectile intercepts a mob. Returns TRUE if hit, FALSE if missed.
/obj/projectile/proc/attack_mob(mob/living/target_mob, distance, miss_modifier = -30)
	// Accuracy modifier from aiming.
	if(istype(shot_from, /obj/item/gun)) // If you aim at someone beforehead, it'll hit more often.
		var/obj/item/gun/daddy = shot_from // Kinda balanced by fact you need like 2 seconds to aim.
		if(isnotnull(daddy.aim_targets) && (original in daddy.aim_targets)) // As opposed to no-delay pew pew.
			miss_modifier += -30

	var/hit_zone = get_zone_with_miss_chance(def_zone, target_mob, miss_modifier + 15 * distance)
	if(!hit_zone)
		visible_message(SPAN_INFO("\The [src] misses \the [target_mob] narrowly!"))
		return FALSE

	// Set def_zone, so if the projectile ends up hitting someone else later (to be implemented), it is more likely to hit the same part.
	def_zone = hit_zone

	// Hit messages.
	if(silenced)
		to_chat(target_mob, SPAN_WARNING("You've been shot in the [parse_zone(def_zone)] by \the [src]!"))
	else
		// X has fired Y is now given by the guns so you cant tell who shot you if you could not see the shooter.
		visible_message(SPAN_WARNING("[target_mob] is hit by \the [src] in the [parse_zone(def_zone)]!"))

	// Admin attack logging.
	if(ismob(firer))
		target_mob.attack_log += "\[[time_stamp()]\] <b>[firer]/[firer.ckey]</b> shot <b>[target_mob]/[target_mob.ckey]</b> with a <b>[type]</b>"
		firer.attack_log += "\[[time_stamp()]\] <b>[firer]/[firer.ckey]</b> shot <b>[target_mob]/[target_mob.ckey]</b> with a <b>[type]</b>"
		msg_admin_attack("[firer] ([firer.ckey]) shot [target_mob] ([target_mob.ckey]) with a [src] (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[firer.x];Y=[firer.y];Z=[firer.z]'>JMP</a>)") //BS12 EDIT ALG
	else
		target_mob.attack_log += "\[[time_stamp()]\] <b>UNKNOWN SUBJECT (No longer exists)</b> shot <b>[target_mob]/[target_mob.ckey]</b> with a <b>[src]</b>"
		// There's no firer to jump to, so this goes to whoever got shot instead.
		msg_admin_attack("UNKNOWN shot [target_mob] ([target_mob.ckey]) with a [src] (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[target_mob.x];Y=[target_mob.y];Z=[target_mob.z]'>JMP</a>)") //BS12 EDIT ALG

	// Sometimes bullet_act() wants the projectile to keep flying.
	if(target_mob.bullet_act(src, def_zone) == -1)
		return FALSE

	return TRUE

/obj/projectile/proc/setup_trajectory()
	// Plots the initial trajectory.
	trajectory = new /datum/plot_vector()
	var/turf/aim_turf = locate(clamp(starting.x + xo, 1, world.maxx), clamp(starting.y + yo, 1, world.maxy), starting.z)
	trajectory.setup(starting, aim_turf, pixel_x, pixel_y)

	// Generate this now since all visual effects the projectile makes can use it.
	effect_transform = new /matrix()
	effect_transform.Scale(trajectory.return_hypotenuse(), 1)
	effect_transform.Turn(-trajectory.return_angle()) // No idea why this has to be inverted, but it works!

/obj/projectile/proc/muzzle_effect(matrix/mat)
	if(silenced)
		return
	if(isnull(muzzle_type))
		return

	var/obj/effect/projectile/proj = new muzzle_type(GET_TURF(src))
	if(istype(proj))
		proj.set_transform(mat)
		proj.pixel_x = location.pixel_x
		proj.pixel_y = location.pixel_y
		proj.activate()

/obj/projectile/proc/tracer_effect(matrix/mat)
	if(isnull(tracer_type))
		return

	var/obj/effect/projectile/proj = new tracer_type(location.loc)
	if(istype(proj))
		proj.set_transform(mat)
		proj.pixel_x = location.pixel_x
		proj.pixel_y = location.pixel_y
		proj.activate()

/obj/projectile/proc/impact_effect(matrix/mat)
	if(isnull(impact_type))
		return

	if(isnull(location)) // We hit something before we'd gone anywhere.
		var/obj/effect/projectile/point_blank_proj = new impact_type(GET_TURF(src))
		point_blank_proj.activate()
		return

	var/obj/effect/projectile/proj = new impact_type(location.loc)
	if(istype(proj))
		proj.set_transform(mat)
		proj.pixel_x = location.pixel_x
		proj.pixel_y = location.pixel_y
		proj.activate()

// "Tracing" projectile
/obj/projectile/test // Used to see if you can hit them.
	invisibility = INVISIBILITY_MAXIMUM // Nope! Can't see me!
	yo = null
	xo = null

	var/atom/target = null
	var/result = 0 // To pass the message back to the gun.

/obj/projectile/test/Bump(atom/A)
	if(A == firer)
		loc = A.loc
		return //cannot shoot yourself
	if(istype(A, /obj/projectile))
		return
	if(isliving(A))
		result = 2 //We hit someone, return 1!
		return
	result = 1

/obj/projectile/test/process()
	var/turf/curloc = GET_TURF(src)
	var/turf/targloc = GET_TURF(target)
	if(isnull(curloc) || isnull(targloc))
		return 0

	starting = curloc
	yo = targloc.y - curloc.y
	xo = targloc.x - curloc.x
	target = targloc

	// Plots the initial trajectory.
	setup_trajectory()

	while(isnotnull(src)) // Loop on through!
		if(result)
			return (result - 1)

		if(!target || loc == target)
			target = locate(min(max(x + xo, 1), world.maxx), min(max(y + yo, 1), world.maxy), z) //Finding the target turf at map edge

		trajectory.increment() // Increments the current location.
		location = trajectory.return_location(location) // Updates the locally stored location data.
		if(isnull(location))
			return 0 // It's left the world without hitting anybody.
		Move(location.return_turf())

		var/mob/living/M = locate() in GET_TURF(src)
		if(istype(M)) //If there is someting living...
			return 1 //Return 1
		else
			M = locate() in get_step(src, target)
			if(istype(M))
				return 1