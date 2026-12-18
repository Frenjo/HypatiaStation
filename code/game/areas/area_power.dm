/*
 * Power-related /area procs
 */
// Returns TRUE if the area has power to the provided channel.
/area/proc/powered(channel)
	if(!requires_power)
		return TRUE
	if(always_unpowered)
		return FALSE

	if(isnotnull(power_channels[channel]))
		return power_channels[channel]

	return FALSE

// Called when power status changes.
/area/proc/power_change()
	for_no_type_check(var/obj/machinery/M, machines_list) // For each machine in the area.
		M.power_change()			// reverify power status (to update icons etc.)
	if(fire_alarm || evac_alarm || party_alarm || destruct_alarm)
		updateicon()

// Returns the current usage on the provided channel.
// Machines don't constantly use power while their channel is off.
/area/proc/usage(channel)
	if(channel == TOTAL)
		return usage(EQUIP) + usage(LIGHT) + usage(ENVIRON)

	. = power_used_oneoff[channel]
	if(powered(channel))
		. += power_used[channel]

// Clears the one-off usage on all channels, the constant usage always stays.
/area/proc/clear_usage()
	for(var/channel in power_used_oneoff)
		power_used_oneoff[channel] = 0

// Adds the provided amount of one-off usage to the provided channel.
/area/proc/use_power(amount, channel)
	if(isnotnull(power_used_oneoff[channel]))
		power_used_oneoff[channel] += amount

// Changes the constant usage on the provided channel by the provided amount, which can be negative.
/area/proc/power_use_change(amount, channel)
	if(isnotnull(power_used[channel]))
		power_used[channel] += amount

/*
 * retally_power()
 *
 * Recounts the constant usage from scratch using every machine in the area.
 * This is only for testing and recovery, it should never find anything wrong.
 * Returns the total amount that the old usage was wrong by.
 */
/area/proc/retally_power()
	var/alist/old_power_used = power_used
	power_used = alist(EQUIP = 0, LIGHT = 0, ENVIRON = 0)
	for_no_type_check(var/obj/machinery/M, machines_list)
		power_use_change(M.get_power_usage(), M.power_channel)

	. = 0
	for(var/channel in power_used)
		. += abs(power_used[channel] - old_power_used[channel])