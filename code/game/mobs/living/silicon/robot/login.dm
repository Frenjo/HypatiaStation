/mob/living/silicon/robot/Login()
	. = ..()
	regenerate_icons()
	show_laws(0)
	if(mind)
		var/decl/special_role/revolutionary/rev_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		rev_role.deconvert(mind)
	hands?.icon_state = model.model_icon // Temporary fix for model icons being funky on the UI.