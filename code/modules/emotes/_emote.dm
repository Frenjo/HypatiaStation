#define EMOTE_VISIBLE 1
#define EMOTE_AUDIBLE 2

/decl/emote
	var/key = ""
	var/message = ""
	var/message_type = EMOTE_VISIBLE
	var/message_self = "" // If set, this is also sent to the user.

	var/accepts_target = FALSE
	var/target_preposition = "at" // Goes between the message and the target's name, IE "glares at [target]."
	var/parameter_hint = "" // Shown after the key in *help for emotes that take something other than a target, IE "-#".

	var/sound_path = null
	var/sound_volume = 100
	var/sound_variance = FALSE

	var/maximum_stat = CONSCIOUS // The worst stat a mob can have and still use the emote, if it's worse than the mob's own emote_stat.
	var/check_restrained = FALSE // If TRUE, restrained mobs can't use the emote.
	var/check_buckled = FALSE // If TRUE, buckled mobs can't use the emote.

	var/check_muzzle = FALSE
	var/message_muzzle = "" // If this is empty, muzzled mobs can't use the emote.
	var/check_miming = FALSE
	var/message_miming = "" // If this is empty, the normal message is used.

// Returns TRUE if this type of mob has access to the emote.
/decl/emote/proc/can_use_emote(mob/user)
	return TRUE

// Returns TRUE if the mob's current condition allows it to perform the emote.
/decl/emote/proc/can_perform_emote(mob/user)
	var/allowed_stat = maximum_stat
	if(isliving(user))
		var/mob/living/L = user
		allowed_stat = max(allowed_stat, L.emote_stat)
	if(user.stat > allowed_stat)
		return FALSE
	if(check_restrained && user.restrained())
		return FALSE
	if(check_buckled && isnotnull(user.buckled))
		return FALSE
	return TRUE

/decl/emote/proc/is_miming(mob/user)
	if(!check_miming || !ishuman(user))
		return FALSE
	var/mob/living/carbon/human/H = user
	return H.miming

/decl/emote/proc/is_muzzled(mob/user)
	return check_muzzle && istype(user.wear_mask, /obj/item/clothing/mask/muzzle)

/decl/emote/proc/get_message_type(mob/user)
	if(is_miming(user))
		return EMOTE_VISIBLE
	if(is_muzzled(user))
		return EMOTE_AUDIBLE
	return message_type

// Returns the text that goes after the mob's name.
/decl/emote/proc/get_emote_message(mob/user, param)
	if(is_miming(user))
		return message_miming ? message_miming : message
	if(is_muzzled(user))
		return message_muzzle

	if(accepts_target)
		var/mob/target = get_target(user, param)
		if(isnotnull(target))
			return "[copytext(message, 1, -1)] [target_preposition] [target][copytext(message, -1)]"

	return message

// Returns the mob with the provided name if the user can see it within range.
/decl/emote/proc/get_target(mob/user, param, range = null)
	if(!param)
		return null
	for(var/mob/target in view(range, user))
		if(param == target.name)
			return target
	return null

// Returns the full text that gets shown to everyone. Nothing happens if this is empty.
// Emotes that use \his, \himself and so on have to override this, as those only work in the same string as the mob.
/decl/emote/proc/get_output_message(mob/user, param)
	var/emote_message = get_emote_message(user, param)
	return emote_message ? "<B>\The [user]</B>[emote_message]" : null

// Returns TRUE if the emote was performed.
/decl/emote/proc/do_emote(mob/user, param)
	if(!can_use_emote(user) || !can_perform_emote(user))
		return FALSE

	var/output_message = get_output_message(user, param)
	if(!output_message)
		return FALSE

	if(message_self)
		to_chat(user, message_self)

	// Only logs emotes from players and shows them to distant ghosts, otherwise both would be flooded by monkeys and slimes.
	if(isnotnull(user.client))
		log_emote("[user.name]/[user.key] : [output_message]")

		for_no_type_check(var/mob/M, GLOBL.dead_mob_list)
			if(isnull(M.client) || isnewplayer(M))
				continue // Skip leavers and new players.
			if(M.stat == DEAD && (M.client.prefs.toggles & CHAT_GHOSTSIGHT) && !(M in viewers(user, null)))
				M.show_message(output_message)

	var/output_type = get_message_type(user)
	if(output_type & EMOTE_VISIBLE)
		for(var/mob/O in get_mobs_in_view(world.view, user))
			O.show_message(output_message, output_type)
	else if(output_type & EMOTE_AUDIBLE)
		for(var/mob/O in (hearers(user.loc, null) | get_mobs_in_view(world.view, user)))
			O.show_message(output_message, output_type)

	if(isnotnull(sound_path))
		playsound(user, sound_path, sound_volume, sound_variance)
	return TRUE
