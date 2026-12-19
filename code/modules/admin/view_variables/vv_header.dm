// Returns the HTML for the top of this datum's View Variables window.
// Clients use this as well, as they're a subtype of /datum.
/datum/proc/get_vv_header()
	return "<b>[src]</b>"

/atom/get_vv_header()
	return "<a href='byond://?_src_=vars;datumedit=\ref[src];varnameedit=name'><b>[src]</b></a>[get_vv_direction_links()]"

/mob/living/get_vv_header()
	. = "<a href='byond://?_src_=vars;rename=\ref[src]'><b>[src]</b></a>[get_vv_direction_links()]"
	. += "<br><font size='1'><a href='byond://?_src_=vars;datumedit=\ref[src];varnameedit=ckey'>[ckey ? ckey : "No ckey"]</a> / <a href='byond://?_src_=vars;datumedit=\ref[src];varnameedit=real_name'>[real_name ? real_name : "No real name"]</a></font>"
	. += {"
			<br><font size='1'>
			BRUTE:<font size='1'><a href='byond://?_src_=vars;mobToDamage=\ref[src];adjustDamage=brute'>[getBruteLoss()]</a>
			FIRE:<font size='1'><a href='byond://?_src_=vars;mobToDamage=\ref[src];adjustDamage=fire'>[getFireLoss()]</a>
			TOXIN:<font size='1'><a href='byond://?_src_=vars;mobToDamage=\ref[src];adjustDamage=toxin'>[getToxLoss()]</a>
			OXY:<font size='1'><a href='byond://?_src_=vars;mobToDamage=\ref[src];adjustDamage=oxygen'>[getOxyLoss()]</a>
			CLONE:<font size='1'><a href='byond://?_src_=vars;mobToDamage=\ref[src];adjustDamage=clone'>[getCloneLoss()]</a>
			BRAIN:<font size='1'><a href='byond://?_src_=vars;mobToDamage=\ref[src];adjustDamage=brain'>[getBrainLoss()]</a>
			</font>


			"}

// Returns the HTML for showing and changing which way this is facing.
/atom/proc/get_vv_direction_links()
	if(!dir)
		return ""
	return "<br><font size='1'><a href='byond://?_src_=vars;rotatedatum=\ref[src];rotatedir=left'><<</a> <a href='byond://?_src_=vars;datumedit=\ref[src];varnameedit=dir'>[dir2text(dir)]</a> <a href='byond://?_src_=vars;rotatedatum=\ref[src];rotatedir=right'>>></a></font>"