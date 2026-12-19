/*
 * AI Takeover (System Override)
 */
/mob/living/silicon/ai/proc/system_override()
	set category = PANEL_MALFUNCTION
	set name = "System Override"
	set desc = "Start the victory timer."

	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(malf_role.takeover_declared)
		to_chat(src, "You've already begun your takeover.")
		return

	var/apc_count = length(malf_role.hacked_apcs)
	if(apc_count < malf_role.apcs_needed)
		to_chat(src, "You don't have enough hacked APCs to take over the station yet. You need to hack at least [malf_role.apcs_needed], however hacking more will make the takeover faster. You have hacked [apc_count] APCs so far.")
		return

	if(alert(src, "Are you sure you wish to initiate the takeover? The station hostile runtime detection software is bound to alert everyone. You have hacked [apc_count] APCs.", "Takeover:", "Yes", "No") != "Yes")
		return
	if(malf_role.takeover_declared || !mind?.has_special_role(/decl/special_role/malf_ai)) // Either could have changed while they were choosing.
		return

	malf_role.declare_takeover()

/*
 * AI Win (Explode)
 */
/mob/living/silicon/ai/proc/explode_station()
	set category = PANEL_MALFUNCTION
	set name = "Explode"
	set desc = "Destroy the station."

	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	malf_role.explode_station()