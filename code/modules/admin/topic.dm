/datum/admins/Topic(href, href_list)
	..()

	if(usr.client != src.owner || !check_rights(0))
		log_admin("[key_name(usr)] tried to use the admin panel without authorisation.")
		message_admins("[usr.key] has attempted to override the admin panel!")
		return

	var/list/topics = get_admin_topics()
	for(var/key in href_list)
		if(!href_list[key])
			continue
		var/decl/admin_topic/topic = topics[key]
		if(isnull(topic))
			continue
		topic.handle(usr, src, href_list)
		return

// Returns a list of every admin topic, indexed by href key.
/proc/get_admin_topics()
	var/static/list/topics = null
	if(isnull(topics))
		topics = list()
		for_no_type_check(var/decl/admin_topic/topic, GET_DECL_SUBTYPE_INSTANCES(/decl/admin_topic))
			if(isnotnull(topic.href_key))
				topics[topic.href_key] = topic
	return topics