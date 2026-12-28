/mob/living/simple/hostile/retaliate
	var/list/datum/weakref/enemies = list() // Everybody that we're angry with.

/mob/living/simple/hostile/retaliate/Found(atom/A)
	if(isliving(A))
		var/mob/living/L = A
		if(!L.stat)
			stance = HOSTILE_STANCE_ATTACK
			return L
		else
			enemies -= L.get_weakref()
	else if(ismecha(A))
		var/obj/mecha/M = A
		if(M.occupant)
			stance = HOSTILE_STANCE_ATTACK
			return A

/mob/living/simple/hostile/retaliate/list_targets()
	. = list()
	if(!length(enemies))
		return
	for_no_type_check(var/atom/movable/target_atom, ..())
		if(target_atom.weak_reference in enemies) // Anybody who doesn't have one yet can't be an enemy.
			. += target_atom

/mob/living/simple/hostile/retaliate/proc/Retaliate()
	var/list/around = view(src, vision_range)

	for(var/atom/movable/A in around)
		if(A == src)
			continue
		if(isliving(A))
			var/mob/living/M = A
			if(!attack_same && !M.is_same_faction(factions))
				enemies |= M.get_weakref()
		else if(ismecha(A))
			var/obj/mecha/M = A
			if(M.occupant)
				enemies |= M.get_weakref()
				enemies |= M.occupant.get_weakref()

	for(var/mob/living/simple/hostile/retaliate/H in around)
		if(!attack_same && !H.attack_same && H.is_same_faction(factions))
			H.enemies |= enemies
	return FALSE

/mob/living/simple/hostile/retaliate/react_to_damage()
	Retaliate()