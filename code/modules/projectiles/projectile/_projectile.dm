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

	// Movement
	var/speed = 1 // How many tiles it moves every tenth of a second.
	var/range = 50 // How many tiles it can still travel before it disappears.
	var/angle = 0 // The direction it's going in, in degrees clockwise from north.
	var/tmp/moving = FALSE // Whether it's being moved by the projectiles process.
	var/tmp/redirected = FALSE // Whether it was sent somewhere else by the last thing it hit.
	var/tmp/arrives_at = 0 // When it'll reach the edge of the tile that it's on.
	var/tmp/vector_x = 0 // How far it moves across for every pixel travelled.
	var/tmp/vector_y = 0 // How far it moves up for every pixel travelled.
	var/tmp/offset_x = 0 // How many pixels it is from the centre of its tile.
	var/tmp/offset_y = 0
	var/tmp/next_x = 0 // The tile that it's going into next, relative to the one it's on.
	var/tmp/next_y = 0
	var/tmp/edge_distance = 0 // How many pixels away the edge of its tile was when it started crossing it.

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
	var/penetrating = 0 // How many more mobs and objects the projectile can go through after hitting them.

	var/hitscan = FALSE // Whether the projectile hits instantly, like a beam.
	var/has_beam_mode = FALSE // Whether the projectile can be turned into a beam with become_beam().
	var/datum/plot_vector/trajectory // Used to plot the path of the projectile.
	var/datum/vector_loc/location // The projectile's current location in pixel space.

	var/matrix/effect_transform // Matrix to rotate and scale projectile effects - putting it here so it doesn't have to be recreated multiple times.
	// Visual effect types for the projectile.
	var/muzzle_type = null
	var/tracer_type = null
	var/impact_type = null

/obj/projectile/Destroy()
	if(moving)
		STOP_PROCESSING(PCprojectiles, src)
	return ..()

/obj/projectile/Bump(atom/A)
	if(A == src)
		return FALSE
	if(is_own_firer(A))
		abstract_move(GET_TURF(A))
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
			abstract_move(GET_TURF(A))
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

// Something has walked, or been pushed, into us.
/obj/projectile/Crossed(atom/movable/mover)
	set waitfor = FALSE

	. = ..()
	if(!moving || istype(mover, /obj/projectile))
		return
	if(mover == original || !mover.CanPass(src, loc, 1, 0))
		Bump(mover)

// Returns TRUE if the atom is whoever fired us, or the exosuit or vehicle that they're in.
/obj/projectile/proc/is_own_firer(atom/A)
	if(isnull(firer))
		return FALSE
	return A == firer || (ismovable(A) && (A == firer.loc || A == firer.buckled))

/*
 * Movement
 *
 * This is based on /tg/station's projectile movement.
 * We cross one tile at a time in a straight line, which is animated so that it looks smooth.
 * The projectiles process calls process() once we've had enough time to reach the edge, which moves us onto the next tile.
 */
/obj/projectile/process()
	set waitfor = FALSE // Some things sleep when they're hit, which shouldn't stop every other projectile.

	if(!isturf(loc))
		qdel(src)
		return
	if(bumped) // Whatever we hit is still dealing with it.
		return

	while(arrives_at <= world.time) // Fast projectiles can cross several tiles at once.
		if(!leave_tile())
			return

// Points us in a direction, in degrees clockwise from north.
/obj/projectile/proc/set_angle(new_angle)
	angle = new_angle
	vector_x = sin(angle)
	vector_y = cos(angle)

	// Projectile sprites face north by default, so this can turn them to face any direction.
	set_dir(NORTH)
	var/matrix/new_transform = new /matrix()
	new_transform.Turn(angle)
	transform = new_transform

// Works out where we'll leave our current tile, and starts gliding there.
/obj/projectile/proc/cross_tile()
	// Finds how far away the edges of our tile are.
	var/half_tile = world.icon_size / 2
	var/edge_x = INFINITY
	var/edge_y = INFINITY
	if(vector_x)
		edge_x = (sign(vector_x) * half_tile - offset_x) / vector_x
	if(vector_y)
		edge_y = (sign(vector_y) * half_tile - offset_y) / vector_y

	edge_distance = max(min(edge_x, edge_y, range * world.icon_size), 0)
	// The tiny bit extra makes sure that diagonal shots go through the corner, instead of clipping the tile next to it.
	next_x = (edge_distance + 0.01 >= edge_x) ? sign(vector_x) : 0
	next_y = (edge_distance + 0.01 >= edge_y) ? sign(vector_y) : 0

	// This carries on from when we should've left the last tile, as that's usually partway through a tick.
	// If the server's running slowly then we slow down with it, otherwise we'd catch up by jumping several tiles.
	arrives_at = max(arrives_at, world.time - 1) + edge_distance / (speed * world.icon_size)
	if(moving && arrives_at > world.time)
		animate(src, pixel_x = offset_x + vector_x * edge_distance, pixel_y = offset_y + vector_y * edge_distance, time = arrives_at - world.time)

// Moves us onto the next tile. Returns TRUE if we're still flying afterwards.
/obj/projectile/proc/leave_tile()
	range -= edge_distance / world.icon_size
	if(!next_x && !next_y) // We ran out of range before we got there.
		on_impact(loc)
		qdel(src)
		return FALSE

	var/turf/next_turf = locate(x + next_x, y + next_y, z)
	if(isnull(next_turf)) // It's left the world.
		qdel(src)
		return FALSE

	redirected = FALSE
	enter_turf(next_turf)
	if(GC_DESTROYED(src) || bumped || !isturf(loc))
		return FALSE
	if(redirected) // We're going somewhere else now, which has already been worked out.
		return TRUE

	offset_x += vector_x * edge_distance - next_x * world.icon_size
	offset_y += vector_y * edge_distance - next_y * world.icon_size
	pixel_x = offset_x
	pixel_y = offset_y
	cross_tile()
	return TRUE

// Moves us onto the next tile, hitting whatever's in the way.
/obj/projectile/proc/enter_turf(turf/next_turf)
	if(!Move(next_turf, NORTH))
		if(GC_DESTROYED(src) || bumped || redirected)
			return
		if(loc != next_turf) // We went through whatever it was.
			abstract_move(next_turf)
	else if(isspace(next_turf) && z != next_turf.z) // Shots don't carry on to other levels.
		qdel(src)
		return

	hit_original()

// Hits what we were aimed at if we've reached it, even if it wouldn't normally be in the way.
/obj/projectile/proc/hit_original()
	if(bumped || isturf(original) || loc != GET_TURF(original))
		return
	if(!(original in permutated))
		Bump(original)

// Moves a beam all the way to whatever it hits.
/obj/projectile/proc/process_beam()
	var/first_step = TRUE

	// Plots the initial trajectory.
	setup_trajectory()

	spawn while(isnotnull(src) && isnotnull(loc))
		if(range-- < 1)
			on_impact(loc)
			qdel(src)
			return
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

		hit_original()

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
	if(penetrating <= 0 || isturf(A)) // Walls stop everything.
		return FALSE

	penetrating--
	return TRUE

/obj/projectile/proc/check_fire(atom/target, mob/living/user) // Checks if you can hit them or not.
	if(!istype(target) || !istype(user))
		return 0

	if(user.Adjacent(target)) // There's nothing to trace through.
		return 1

	var/obj/projectile/test/trace = new /obj/projectile/test(hitscan ? get_step_to(user, target) : GET_TURF(user)) //Making the test....
	trace.hitscan = hitscan
	trace.range = range
	trace.target = target
	// Sets the flags to that of the real projectile.
	SET_ATOM_FLAGS(trace, atom_flags)
	SET_PASS_FLAGS(trace, pass_flags)
	trace.obj_flags = obj_flags
	trace.firer = user
	var/output = trace.trace_path() // Test it!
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
 * spread - The most that the shot can be off target by, in degrees either way.
 */
/obj/projectile/proc/launch(atom/target, atom/source, atom/launcher, target_zone, spread = 0)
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

	if(targloc == curloc) // Shooting ourselves, or something on the same tile as us.
		if(isliving(target) && target != source)
			attack_mob(target, 0)
		else
			target.bullet_act(src, def_zone)
		on_impact(target)
		qdel(src)
		return TRUE

	aim_at(targloc, spread)
	if(hitscan)
		spawn()
			process_beam()
		return TRUE

	set_angle(90 - Atan2(xo, yo))
	pulse_muzzle_effect()
	moving = TRUE
	arrives_at = world.time
	cross_tile()
	START_PROCESSING(PCprojectiles, src)
	return TRUE

// Turns the projectile into a beam, if it can be one. This has to be called before launch().
/obj/projectile/proc/become_beam()
	return

// Works out which way to go from our starting turf, which is up to spread degrees either side of the target.
/obj/projectile/proc/aim_at(turf/target, spread = 0)
	xo = target.x - starting.x
	yo = target.y - starting.y
	if(!spread)
		return

	var/distance = sqrt(xo ** 2 + yo ** 2)
	var/new_angle = 90 - Atan2(xo, yo) + (rand() * 2 - 1) * spread
	xo = sin(new_angle) * distance
	yo = cos(new_angle) * distance

// Sends the projectile back to where it came from, up to spread degrees either side of it.
/obj/projectile/proc/reflect(atom/source, spread = 0)
	var/turf/curloc = GET_TURF(source)
	var/turf/new_target = starting
	if(isnull(new_target) || new_target == curloc) // It was fired from the same tile.
		new_target = get_step(curloc, pick(GLOBL.cardinal)) || curloc

	if(ismob(source))
		firer = source
	original = new_target
	starting = curloc
	aim_at(new_target, spread)
	if(hitscan)
		setup_trajectory()
		return

	// Carries on from the middle of whatever sent us away.
	offset_x = 0
	offset_y = 0
	pixel_x = 0
	pixel_y = 0
	redirected = TRUE
	arrives_at = min(arrives_at, world.time)
	set_angle(90 - Atan2(xo, yo))
	cross_tile()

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
	trajectory.setup(starting, xo, yo, pixel_x, pixel_y)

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

// This is for everything other than beams, and goes just in front of the shooter.
/obj/projectile/proc/pulse_muzzle_effect()
	if(silenced || isnull(muzzle_type))
		return

	var/obj/effect/projectile/muzzle = new muzzle_type(starting)
	var/matrix/muzzle_transform = new /matrix()
	muzzle_transform.Turn(angle - 90) // These sprites face east.
	muzzle.set_transform(muzzle_transform)
	muzzle.pixel_x = vector_x * world.icon_size
	muzzle.pixel_y = vector_y * world.icon_size
	muzzle.activate()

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
	if(is_own_firer(A))
		abstract_move(GET_TURF(A))
		return //cannot shoot yourself
	if(istype(A, /obj/projectile))
		return
	bumped = TRUE
	if(isliving(A))
		result = 2 //We hit someone, return 1!
		return
	result = 1

/obj/projectile/test/proc/trace_path()
	var/turf/curloc = GET_TURF(src)
	var/turf/targloc = GET_TURF(target)
	if(isnull(curloc) || isnull(targloc))
		return 0

	starting = curloc
	yo = targloc.y - curloc.y
	xo = targloc.x - curloc.x
	target = targloc

	if(!hitscan)
		set_angle(90 - Atan2(xo, yo))
		cross_tile()
		while(!result && range > 0 && leave_tile())
			for(var/mob/living/M in loc)
				if(M != firer)
					return 1
		return max(result - 1, 0)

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