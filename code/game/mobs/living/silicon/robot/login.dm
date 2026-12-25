/mob/living/silicon/robot/Login()
	. = ..()
	s_active?.close(src) // The screen has just been cleared, so this isn't being shown any more.
	regenerate_icons()
	if(isnull(shell_controller)) // Our controller already knows their own laws.
		show_laws()
	if(mind)
		var/decl/special_role/revolutionary/rev_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		rev_role.deconvert(mind)
	set_hud_model_icon(model.model_icon) // Temporary fix for model icons being funky on the UI.