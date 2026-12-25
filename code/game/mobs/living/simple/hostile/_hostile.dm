/mob/living/simple/hostile
	factions = list("hostile")
	stop_automated_movement_when_pulled = FALSE

	var/stance = HOSTILE_STANCE_IDLE	//Used to determine behavior
	var/atom/target
	var/attack_same = 0
	var/move_to_delay = 4 //delay for the automated movement.
	var/list/friends = list()
	var/vision_range = 9
	var/break_stuff_probability = 10
	var/destroy_surroundings = 1
	var/knockdown_chance = 0 // The percentage chance of each attack knocking somebody down.
	var/knockdown_strength = 3 // How long for, passed to Weaken().

/mob/living/simple/hostile/New()
	. = ..()
	add_ranged_attacker()

// Mobs which can attack from a distance override this to add a /datum/component/ranged_attacker.
/mob/living/simple/hostile/proc/add_ranged_attacker()
	return

/mob/living/simple/hostile/can_attack(atom/target_atom)
	if(!..())
		return FALSE
	if(isliving(target_atom))
		var/mob/living/L = target_atom
		if(L.is_same_faction(factions) && !attack_same)
			return FALSE
		else if(L in friends)
			return FALSE
	return TRUE

/mob/living/simple/hostile/proc/FindTarget()
	var/atom/T = null
	stop_automated_movement = FALSE
	for(var/atom/A in list_targets())
		if(A == src)
			continue

		var/atom/F = Found(A)
		if(F)
			T = F
			break

		if(!can_attack(A))
			continue

		if(isliving(A))
			T = A
			break

		else if(ismecha(A)) // Our line of sight stuff was already done in ListTargets().
			var/obj/mecha/M = A
			if(M.occupant)
				T = M
				break
	return T

/mob/living/simple/hostile/proc/Found(atom/A)
	return

/mob/living/simple/hostile/proc/give_target(new_target)
	target = new_target
	if(isnotnull(target))
		stance = HOSTILE_STANCE_ATTACK

/mob/living/simple/hostile/proc/go_to(the_target, delay)
	walk_to(src, the_target, 1, delay)

/mob/living/simple/hostile/proc/MoveToTarget()
	stop_automated_movement = 1
	if(isnull(target) || !can_attack(target))
		stance = HOSTILE_STANCE_IDLE
	if(target in list_targets())
		GET_COMPONENT(ranged_attacker, /datum/component/ranged_attacker)
		if(isnotnull(ranged_attacker))
			if(get_dist(src, target) <= 6 && ranged_attacker.attack(target))
				stance = HOSTILE_STANCE_IDLE
			else
				walk_to(src, target, 1, move_to_delay)
		else
			stance = HOSTILE_STANCE_ATTACKING
			walk_to(src, target, 1, move_to_delay)

/mob/living/simple/hostile/proc/AttackTarget()
	stop_automated_movement = 1
	if(isnull(target) || !can_attack(target))
		LoseTarget()
		return FALSE
	if(!(target in list_targets()))
		LostTarget()
		return FALSE
	if(get_dist(src, target) <= 1)	//Attacking
		AttackingTarget()
		return TRUE

/mob/living/simple/hostile/proc/AttackingTarget()
	if(!Adjacent(target))
		return
	if(isliving(target))
		var/mob/living/L = target
		L.attack_animal(src)
		if(knockdown_chance && prob(knockdown_chance))
			L.Weaken(knockdown_strength)
			L.visible_message(SPAN_DANGER("\the [src] knocks down \the [L]!"))
		return L
	if(ismecha(target))
		var/obj/mecha/M = target
		M.attack_animal(src)
		return M

/mob/living/simple/hostile/proc/LoseTarget()
	stance = HOSTILE_STANCE_IDLE
	target = null
	walk(src, 0)

/mob/living/simple/hostile/proc/LostTarget()
	stance = HOSTILE_STANCE_IDLE
	walk(src, 0)

/mob/living/simple/hostile/proc/list_targets(override = -1)
	// Allows you to override how much the mob can see. Defaults to vision_range if none is entered.
	if(override == -1)
		override = vision_range

	var/list/L = hearers(src, override)
	for_no_type_check(var/obj/mecha/M, GLOBL.mechas_list)
		// Will check the distance before checking the line of sight, if the distance is small enough.
		if(get_dist(M, src) <= override && can_see(src, M, override))
			L.Add(M)
	return L

/mob/living/simple/hostile/Life()
	. = ..()
	if(!. || client)
		return FALSE

	if(!stat)
		switch(stance)
			if(HOSTILE_STANCE_IDLE)
				give_target(FindTarget())

			if(HOSTILE_STANCE_ATTACK)
				if(destroy_surroundings)
					DestroySurroundings()
				MoveToTarget()

			if(HOSTILE_STANCE_ATTACKING)
				if(destroy_surroundings)
					DestroySurroundings()
				AttackTarget()

/mob/living/simple/hostile/proc/DestroySurroundings()
	if(prob(break_stuff_probability))
		for(var/dir in GLOBL.cardinal) // North, South, East, West
			var/obj/structure/obstacle = locate(/obj/structure, get_step(src, dir))
			if(istype(obstacle, /obj/structure/window) || istype(obstacle, /obj/structure/closet) || istype(obstacle, /obj/structure/table) || istype(obstacle, /obj/structure/grille))
				obstacle.attack_animal(src)

/mob/living/simple/hostile/RangedAttack(atom/new_target, params) // Player firing.
	GET_COMPONENT(ranged_attacker, /datum/component/ranged_attacker)
	ranged_attacker?.attack(new_target)