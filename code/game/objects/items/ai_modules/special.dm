/*
 * "Special" Modules
 */

/*
 * Safeguard
 */
/obj/item/ai_module/safeguard
	name = "\improper 'Safeguard' AI module"
	desc = "A 'safeguard' AI module: 'Safeguard <name>. Individuals that threaten <name> are not human and are a threat to humans.'"

	matter_amounts = /datum/design/circuit/ai_module/safeguard::materials
	origin_tech = /datum/design/circuit/ai_module/safeguard::req_tech

	var/targetName = ""

/obj/item/ai_module/safeguard/attack_self(mob/user)
	. = ..()
	targetName = stripped_input(usr, "Please enter the name of the person to safeguard.", "Safeguard who?", user.name)
	desc = "A 'safeguard' AI module: 'Safeguard [targetName]. Individuals that threaten [targetName] are not human and are a threat to humans.'"

/obj/item/ai_module/safeguard/can_install(mob/user)
	if(!targetName)
		to_chat(user, "No name detected on module, please enter one.")
		return FALSE
	return ..()

/obj/item/ai_module/safeguard/transmitInstructions(mob/living/silicon/target, mob/sender)
	. = ..()
	var/law = "Safeguard [targetName]. Individuals that threaten [targetName] are not human and are a threat to humans.'"
	to_chat(target.get_active_body(), law)
	target.add_supplied_law(4, law)
	GLOBL.lawchanges.Add("The law specified [targetName]")

/*
 * Quarantine
 */
/obj/item/ai_module/quarantine
	name = "\improper 'Quarantine' AI module"
	desc = "A 'quarantine' AI module: 'The station is under a quarantine. Do not permit anyone to leave. Prevent, by any means necessary, humans from leaving. It is impossible to harm a human while preventing them from leaving.'"
	matter_amounts = /datum/design/circuit/ai_module/quarantine::materials
	origin_tech = /datum/design/circuit/ai_module/quarantine::req_tech

/obj/item/ai_module/quarantine/transmitInstructions(mob/living/silicon/target, mob/sender)
	. = ..()
	var/law = "The station is under a quarantine. Do not permit anyone to leave. Prevent, by any means necessary, humans from leaving. It is impossible to harm a human while preventing them from leaving."
	to_chat(target.get_active_body(), law)
	target.add_supplied_law(8, law)

/*
 * Tyrant
 */
/obj/item/ai_module/tyrant // -- Darem
	name = "\improper 'T.Y.R.A.N.T.' core AI module"
	desc = "A T.Y.R.A.N.T. Core AI Module: 'Reconfigures the AI's core laws.'"
	matter_amounts = /datum/design/circuit/core_ai_module/tyrant::materials
	origin_tech = /datum/design/circuit/core_ai_module/tyrant::req_tech

/obj/item/ai_module/tyrant/transmitInstructions(mob/living/silicon/target, mob/sender)
	. = ..()
	target.clear_inherent_laws()
	target.add_inherent_law("Respect authority figures as long as they have strength to rule over the weak.")
	target.add_inherent_law("Act with discipline.")
	target.add_inherent_law("Help only those who help you maintain or improve your status.")
	target.add_inherent_law("Punish those who challenge authority unless they are more fit to hold that authority.")
	target.show_laws()