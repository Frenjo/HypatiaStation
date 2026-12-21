/*
 * Newscaster
 *
 * These are the buttons of the admin newscaster, which is shown again after each one is used.
 * The ac_ prefix on their keys stands for AdminCaster.
 */
/decl/admin_topic/newscaster
	// The screen that this goes to, if that's all it does.
	var/screen = null

/decl/admin_topic/newscaster/execute(mob/user, datum/admins/admin, list/href_list)
	update(user, admin, href_list)
	admin.access_news_network()

// Does whatever the button is for.
/decl/admin_topic/newscaster/proc/update(mob/user, datum/admins/admin, list/href_list)
	if(isnotnull(screen))
		admin.admincaster_screen = screen

/decl/admin_topic/newscaster/view_wanted
	href_key = "ac_view_wanted"
	screen = 18

/decl/admin_topic/newscaster/set_channel_name
	href_key = "ac_set_channel_name"

/decl/admin_topic/newscaster/set_channel_name/update(mob/user, datum/admins/admin, list/href_list)
	admin.admincaster_feed_channel.channel_name = strip_html_simple(input(user, "Provide a Feed Channel Name", "Network Channel Handler", ""))
	while (findtext(admin.admincaster_feed_channel.channel_name," ") == 1)
		admin.admincaster_feed_channel.channel_name = copytext(admin.admincaster_feed_channel.channel_name,2,length(admin.admincaster_feed_channel.channel_name)+1)

/decl/admin_topic/newscaster/toggle_channel_lock
	href_key = "ac_set_channel_lock"

/decl/admin_topic/newscaster/toggle_channel_lock/update(mob/user, datum/admins/admin, list/href_list)
	admin.admincaster_feed_channel.locked = !admin.admincaster_feed_channel.locked

/decl/admin_topic/newscaster/submit_channel
	href_key = "ac_submit_new_channel"

/decl/admin_topic/newscaster/submit_channel/update(mob/user, datum/admins/admin, list/href_list)
	var/check = 0
	for_no_type_check(var/datum/feed_channel/FC, global.CTeconomy.news_network.channels)
		if(FC.channel_name == admin.admincaster_feed_channel.channel_name)
			check = 1
			break
	if(admin.admincaster_feed_channel.channel_name == "" || admin.admincaster_feed_channel.channel_name == "\[REDACTED\]" || check )
		admin.admincaster_screen=7
	else
		var/choice = alert(user, "Please confirm Feed channel creation","Network Channel Handler","Confirm","Cancel")
		if(choice=="Confirm")
			var/datum/feed_channel/newChannel = new /datum/feed_channel
			newChannel.channel_name = admin.admincaster_feed_channel.channel_name
			newChannel.author = admin.admincaster_signature
			newChannel.locked = admin.admincaster_feed_channel.locked
			newChannel.is_admin_channel = TRUE
			feedback_inc("newscaster_channels",1)
			global.CTeconomy.news_network.channels.Add(newChannel)	// Adds the channel to the global network.
			log_admin("[key_name_admin(user)] created command feed channel: [admin.admincaster_feed_channel.channel_name]!")
			admin.admincaster_screen=5

/decl/admin_topic/newscaster/set_receiving_channel
	href_key = "ac_set_channel_receiving"

/decl/admin_topic/newscaster/set_receiving_channel/update(mob/user, datum/admins/admin, list/href_list)
	var/list/available_channels = list()
	for_no_type_check(var/datum/feed_channel/F, global.CTeconomy.news_network.channels)
		available_channels += F.channel_name
	admin.admincaster_feed_channel.channel_name = adminscrub(input(user, "Choose receiving Feed Channel", "Network Channel Handler") in available_channels )

/decl/admin_topic/newscaster/set_story
	href_key = "ac_set_new_message"

/decl/admin_topic/newscaster/set_story/update(mob/user, datum/admins/admin, list/href_list)
	admin.admincaster_feed_message.body = adminscrub(input(user, "Write your Feed story", "Network Channel Handler", ""))
	while (findtext(admin.admincaster_feed_message.body," ") == 1)
		admin.admincaster_feed_message.body = copytext(admin.admincaster_feed_message.body,2,length(admin.admincaster_feed_message.body)+1)

/decl/admin_topic/newscaster/submit_story
	href_key = "ac_submit_new_message"

/decl/admin_topic/newscaster/submit_story/update(mob/user, datum/admins/admin, list/href_list)
	if(admin.admincaster_feed_message.body =="" || admin.admincaster_feed_message.body =="\[REDACTED\]" || admin.admincaster_feed_channel.channel_name == "" )
		admin.admincaster_screen = 6
	else
		global.CTeconomy.news_network.submit_message(
			admin.admincaster_signature, admin.admincaster_feed_message.body, admin.admincaster_feed_channel.channel_name, null, TRUE
		)
		feedback_inc("newscaster_stories",1)
		admin.admincaster_screen = 4

	for_no_type_check(var/obj/machinery/newscaster/caster, GLOBL.all_newscasters)
		caster.newsAlert(admin.admincaster_feed_channel.channel_name)

	log_admin("[key_name_admin(user)] submitted a feed story to channel: [admin.admincaster_feed_channel.channel_name]!")

/decl/admin_topic/newscaster/create_channel
	href_key = "ac_create_channel"
	screen = 2

/decl/admin_topic/newscaster/create_story
	href_key = "ac_create_feed_story"
	screen = 3

/decl/admin_topic/newscaster/story_censorship
	href_key = "ac_menu_censor_story"
	screen = 10

/decl/admin_topic/newscaster/channel_censorship
	href_key = "ac_menu_censor_channel"
	screen = 11

/decl/admin_topic/newscaster/wanted_menu
	href_key = "ac_menu_wanted"

/decl/admin_topic/newscaster/wanted_menu/update(mob/user, datum/admins/admin, list/href_list)
	var/already_wanted = 0
	if(global.CTeconomy.news_network.wanted_issue)
		already_wanted = 1

	if(already_wanted)
		admin.admincaster_feed_message.author = global.CTeconomy.news_network.wanted_issue.author
		admin.admincaster_feed_message.body = global.CTeconomy.news_network.wanted_issue.body
	admin.admincaster_screen = 14

/decl/admin_topic/newscaster/set_wanted_name
	href_key = "ac_set_wanted_name"

/decl/admin_topic/newscaster/set_wanted_name/update(mob/user, datum/admins/admin, list/href_list)
	admin.admincaster_feed_message.author = adminscrub(input(user, "Provide the name of the Wanted person", "Network Security Handler", ""))
	while (findtext(admin.admincaster_feed_message.author," ") == 1)
		admin.admincaster_feed_message.author = copytext(admin.admincaster_feed_message.author,2,length(admin.admincaster_feed_message.author)+1)

/decl/admin_topic/newscaster/set_wanted_description
	href_key = "ac_set_wanted_desc"

/decl/admin_topic/newscaster/set_wanted_description/update(mob/user, datum/admins/admin, list/href_list)
	admin.admincaster_feed_message.body = adminscrub(input(user, "Provide the a description of the Wanted person and any other details you deem important", "Network Security Handler", ""))
	while (findtext(admin.admincaster_feed_message.body," ") == 1)
		admin.admincaster_feed_message.body = copytext(admin.admincaster_feed_message.body,2,length(admin.admincaster_feed_message.body)+1)

/decl/admin_topic/newscaster/submit_wanted
	href_key = "ac_submit_wanted"

/decl/admin_topic/newscaster/submit_wanted/update(mob/user, datum/admins/admin, list/href_list)
	var/input_param = text2num(href_list["ac_submit_wanted"])
	if(admin.admincaster_feed_message.author == "" || admin.admincaster_feed_message.body == "")
		admin.admincaster_screen = 16
	else
		var/choice = alert(user, "Please confirm Wanted Issue [(input_param==1) ? ("creation.") : ("edit.")]","Network Security Handler","Confirm","Cancel")
		if(choice=="Confirm")
			if(input_param == 1) // If input_param == 1 we're submitting a new wanted issue. At 2 we're just editing an existing one. See the else below
				global.CTeconomy.news_network.submit_wanted_issue(
					admin.admincaster_feed_message.author, admin.admincaster_feed_message.body, admin.admincaster_signature, null, TRUE
				)
				admin.admincaster_screen = 15
			else
				global.CTeconomy.news_network.wanted_issue.author = admin.admincaster_feed_message.author
				global.CTeconomy.news_network.wanted_issue.body = admin.admincaster_feed_message.body
				global.CTeconomy.news_network.wanted_issue.backup_author = admin.admincaster_feed_message.backup_author
				admin.admincaster_screen = 19
			log_admin("[key_name_admin(user)] issued a Station-wide Wanted Notification for [admin.admincaster_feed_message.author]!")

/decl/admin_topic/newscaster/cancel_wanted
	href_key = "ac_cancel_wanted"

/decl/admin_topic/newscaster/cancel_wanted/update(mob/user, datum/admins/admin, list/href_list)
	var/choice = alert(user, "Please confirm Wanted Issue removal","Network Security Handler","Confirm","Cancel")
	if(choice=="Confirm")
		global.CTeconomy.news_network.wanted_issue = null
		for_no_type_check(var/obj/machinery/newscaster/caster, GLOBL.all_newscasters)
			caster.update_icon()
		admin.admincaster_screen=17

/decl/admin_topic/newscaster/censor_channel_author
	href_key = "ac_censor_channel_author"

/decl/admin_topic/newscaster/censor_channel_author/update(mob/user, datum/admins/admin, list/href_list)
	var/datum/feed_channel/FC = locate(href_list["ac_censor_channel_author"])
	if(FC.author != "<B>\[REDACTED\]</B>")
		FC.backup_author = FC.author
		FC.author = "<B>\[REDACTED\]</B>"
	else
		FC.author = FC.backup_author

/decl/admin_topic/newscaster/censor_story_author
	href_key = "ac_censor_channel_story_author"

/decl/admin_topic/newscaster/censor_story_author/update(mob/user, datum/admins/admin, list/href_list)
	var/datum/feed_message/MSG = locate(href_list["ac_censor_channel_story_author"])
	if(MSG.author != "<B>\[REDACTED\]</B>")
		MSG.backup_author = MSG.author
		MSG.author = "<B>\[REDACTED\]</B>"
	else
		MSG.author = MSG.backup_author

/decl/admin_topic/newscaster/censor_story_body
	href_key = "ac_censor_channel_story_body"

/decl/admin_topic/newscaster/censor_story_body/update(mob/user, datum/admins/admin, list/href_list)
	var/datum/feed_message/MSG = locate(href_list["ac_censor_channel_story_body"])
	if(MSG.body != "<B>\[REDACTED\]</B>")
		MSG.backup_body = MSG.body
		MSG.body = "<B>\[REDACTED\]</B>"
	else
		MSG.body = MSG.backup_body

/decl/admin_topic/newscaster/pick_d_notice
	href_key = "ac_pick_d_notice"

/decl/admin_topic/newscaster/pick_d_notice/update(mob/user, datum/admins/admin, list/href_list)
	var/datum/feed_channel/FC = locate(href_list["ac_pick_d_notice"])
	admin.admincaster_feed_channel = FC
	admin.admincaster_screen=13

/decl/admin_topic/newscaster/toggle_d_notice
	href_key = "ac_toggle_d_notice"

/decl/admin_topic/newscaster/toggle_d_notice/update(mob/user, datum/admins/admin, list/href_list)
	var/datum/feed_channel/FC = locate(href_list["ac_toggle_d_notice"])
	FC.censored = !FC.censored

/decl/admin_topic/newscaster/view
	href_key = "ac_view"
	screen = 1

/decl/admin_topic/newscaster/set_screen
	href_key = "ac_setScreen"

/decl/admin_topic/newscaster/set_screen/update(mob/user, datum/admins/admin, list/href_list)
	admin.admincaster_screen = text2num(href_list["ac_setScreen"])
	if (admin.admincaster_screen == 0)
		if(admin.admincaster_feed_channel)
			admin.admincaster_feed_channel = new /datum/feed_channel
		if(admin.admincaster_feed_message)
			admin.admincaster_feed_message = new /datum/feed_message

/decl/admin_topic/newscaster/show_channel
	href_key = "ac_show_channel"

/decl/admin_topic/newscaster/show_channel/update(mob/user, datum/admins/admin, list/href_list)
	var/datum/feed_channel/FC = locate(href_list["ac_show_channel"])
	admin.admincaster_feed_channel = FC
	admin.admincaster_screen = 9

/decl/admin_topic/newscaster/pick_censored_channel
	href_key = "ac_pick_censor_channel"

/decl/admin_topic/newscaster/pick_censored_channel/update(mob/user, datum/admins/admin, list/href_list)
	var/datum/feed_channel/FC = locate(href_list["ac_pick_censor_channel"])
	admin.admincaster_feed_channel = FC
	admin.admincaster_screen = 12

/decl/admin_topic/newscaster/refresh
	href_key = "ac_refresh"

/decl/admin_topic/newscaster/set_signature
	href_key = "ac_set_signature"

/decl/admin_topic/newscaster/set_signature/update(mob/user, datum/admins/admin, list/href_list)
	admin.admincaster_signature = adminscrub(input(user, "Provide your desired signature", "Network Identity Handler", ""))