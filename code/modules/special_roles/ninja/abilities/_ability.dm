/*
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
+++++++++++++++++++++++++++++++++//                     //+++++++++++++++++++++++++++++++++
===================================SPACE NINJA ABILITIES===================================
___________________________________________________________________________________________
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
The code that the abilities share. Each ability is in its own file in this folder.
*/

//=======//ABILITIES//=======//

/datum/action/ninja/ability
	/// How much energy this uses.
	var/energy_cost = 0
	/// How long it is until any ability can be used again, as they all share the suit's cooldown.
	var/cooldown = 0
	/// If using this uncloaks the ninja.
	var/cancels_stealth = FALSE

/datum/action/ninja/ability/get_button_name()
	if(!energy_cost)
		return name
	if(energy_cost < 1000)
		return "[name] ([energy_cost]E)"
	return "[name] ([round(energy_cost / 1000)],[num2text(energy_cost % 1000, 3, 10)]E)"

/datum/action/ninja/ability/get_problem()
	var/obj/item/clothing/suit/space/ninja/suit = target
	if(suit.affecting.stat || suit.affecting.incorporeal_move)
		return "You must be conscious and solid to do this."
	if(suit.cell.charge < energy_cost)
		return "Not enough energy."
	return null

/datum/action/ninja/ability/trigger()
	. = ..()
	if(.)
		pressed()

// Called when the button is pressed, if the ability can be used.
/datum/action/ninja/ability/proc/pressed()
	activate()

/*
 * activate()
 *
 * Uses the ability and pays for it, the chosen thing is only for abilities which need a target.
 * Returns TRUE if it was used.
 */
/datum/action/ninja/ability/proc/activate(atom/chosen)
	var/obj/item/clothing/suit/space/ninja/suit = target
	var/mob/living/carbon/human/ninja = suit.affecting
	var/problem = get_problem()
	if(isnotnull(problem))
		to_chat(ninja, SPAN_WARNING(problem))
		return FALSE
	if(!COOLDOWN_FINISHED(suit, suit_cooldown))
		return FALSE

	if(cancels_stealth)
		suit.cancel_stealth()
	if(!use_ability(suit, ninja, chosen))
		return FALSE
	pay_costs(suit)
	suit.update_actions()
	return TRUE

// What the ability does. Returns TRUE if it worked, it's free if it didn't.
/datum/action/ninja/ability/proc/use_ability(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, atom/chosen)
	return FALSE

/datum/action/ninja/ability/proc/pay_costs(obj/item/clothing/suit/space/ninja/suit)
	if(energy_cost)
		suit.cell.use(energy_cost)
	if(cooldown)
		COOLDOWN_START(suit, suit_cooldown, cooldown)

// Called when an AI in control of the suit triggers this.
/datum/action/ninja/ability/proc/trigger_remotely(mob/living/silicon/ai/hacker, atom/chosen)
	var/obj/item/clothing/suit/space/ninja/suit = target
	to_chat(hacker, "You trigger [name].")
	to_chat(suit.affecting, "[name] suddenly triggered!")
	activate(chosen)

//=======//TARGETED ABILITIES//=======//

/*
 * These are turned on by their button and then used on whatever the ninja clicks with an empty hand.
 * The click comes from the gloves, see /obj/item/clothing/gloves/ninja/Touch().
 */
/datum/action/ninja/ability/targeted
	/// What the ninja is told when they press the button.
	var/instructions = null
	/// What the targets are called when an AI can't find any.
	var/target_description = "targets"

/datum/action/ninja/ability/targeted/Destroy()
	if(is_active())
		var/obj/item/clothing/suit/space/ninja/suit = target
		suit.n_gloves.selected_ability = null
	return ..()

/datum/action/ninja/ability/targeted/is_active()
	var/obj/item/clothing/suit/space/ninja/suit = target
	return suit?.n_gloves?.selected_ability == src

/datum/action/ninja/ability/targeted/trigger()
	if(is_active()) // This can always be cancelled, even if it can't be used any more.
		select(FALSE)
		to_chat(owner, SPAN_INFO("You decide not to use [name]."))
		return TRUE
	return ..()

/datum/action/ninja/ability/targeted/pressed()
	select(TRUE)
	to_chat(owner, SPAN_INFO("[instructions] Press the button again to cancel."))

// Sets if this will be used on the next thing that the ninja clicks.
/datum/action/ninja/ability/targeted/proc/select(selected)
	var/obj/item/clothing/suit/space/ninja/suit = target
	suit.n_gloves.selected_ability = selected ? src : null
	suit.update_actions()

// Called when the ninja clicks something while this is turned on.
/datum/action/ninja/ability/targeted/proc/click_on(atom/clicked)
	var/atom/chosen = get_target(clicked)
	if(isnull(chosen))
		to_chat(owner, SPAN_WARNING("You cannot use [name] on that."))
		return
	if(activate(chosen))
		select(FALSE)

// Returns what the ability should be used on when the ninja clicks the provided thing, or null if it can't be.
/datum/action/ninja/ability/targeted/proc/get_target(atom/clicked)
	return null

// Returns a list of things which an AI could use this on.
/datum/action/ninja/ability/targeted/proc/get_nearby_targets()
	return list()

/datum/action/ninja/ability/targeted/trigger_remotely(mob/living/silicon/ai/hacker)
	var/list/targets = get_nearby_targets()
	if(!length(targets))
		to_chat(hacker, "There are no potential [target_description] in view.")
		return
	..(hacker, pick(targets))

//=======//TELEPORTING//=======//

// Moves anybody that the ninja is grabbing to somewhere near the provided turf.
/datum/action/ninja/ability/proc/teleport_grabbed(mob/living/carbon/human/ninja, turf/destination)
	for(var/obj/item/grab/grab in list(ninja.get_active_hand(), ninja.get_inactive_hand()))
		var/turf/nearby = locate(destination.x + rand(-1, 1), destination.y + rand(-1, 1), destination.z)
		grab.affecting.forceMove(nearby || destination)

// The effects for when the ninja disappears, the provided turf is where they left from.
/datum/action/ninja/ability/proc/phase_out(mob/living/carbon/human/ninja, turf/origin, sound = "sparks")
	set waitfor = FALSE

	playsound(origin, sound, 50, 1)
	anim(origin, ninja, 'icons/mob/mob.dmi', , "phaseout", , ninja.dir)

// The effects for when the ninja appears again.
/datum/action/ninja/ability/proc/phase_in(obj/item/clothing/suit/space/ninja/suit, mob/living/carbon/human/ninja, sound = "sparks")
	set waitfor = FALSE

	suit.spark_system.start()
	playsound(ninja.loc, 'sound/effects/phasein.ogg', 25, 1)
	playsound(ninja.loc, sound, 50, 1)
	anim(ninja.loc, ninja, 'icons/mob/mob.dmi', , "phasein", , ninja.dir)

// Shows the ninja appearing on a turf that they aren't on.
/datum/action/ninja/ability/proc/show_afterimage(mob/living/carbon/human/ninja, turf/location)
	set waitfor = FALSE

	anim(location, ninja, 'icons/mob/mob.dmi', , "phasein", , ninja.dir)