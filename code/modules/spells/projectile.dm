/datum/action/spell/targeted/projectile
	name = "Projectile"
	desc = "This spell fires a projectile at each of the targets."

	var/projectile_type = /obj/projectile/magic

/datum/action/spell/targeted/projectile/cast(list/targets, mob/living/user)
	for(var/atom/subject in targets)
		var/obj/projectile/projectile = new projectile_type(GET_TURF(user))
		projectile.launch(subject, user)