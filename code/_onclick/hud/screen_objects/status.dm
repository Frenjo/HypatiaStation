/*
 * Status Indicators
 *
 * These show how the owner and their surroundings are doing.
 */
/atom/movable/screen/status/health
	name = "health"
	icon_state = "health0"
	screen_loc = UI_HEALTH
	updates_when_dead = TRUE

/atom/movable/screen/status/health/update_status(mob/living/owner)
	if(owner.stat == DEAD)
		icon_state = "health7"
		return
	switch(owner.health / owner.maxHealth * 100) // As a percentage, because not everything has 100 health.
		if(100 to INFINITY)
			icon_state = "health0"
		if(80 to 100)
			icon_state = "health1"
		if(60 to 80)
			icon_state = "health2"
		if(40 to 60)
			icon_state = "health3"
		if(20 to 40)
			icon_state = "health4"
		if(0 to 20)
			icon_state = "health5"
		else
			icon_state = "health6"

// Humans go by how much pain they're in instead.
/atom/movable/screen/status/health/human/update_status(mob/living/carbon/human/owner)
	if(owner.stat == DEAD)
		icon_state = "health7"
		return
	if(owner.analgesic)
		icon_state = "health_health_numb"
		return
	switch(owner.hal_screwyhud)
		if(1)
			icon_state = "health6"
			return
		if(2)
			icon_state = "health7"
			return

	var/temp_shock = owner.traumatic_shock
	if(isnotnull(owner.species) && HAS_SPECIES_FLAGS(owner.species, SPECIES_FLAG_NO_PAIN) && !HAS_SPECIES_FLAGS(owner.species, SPECIES_FLAG_IS_SYNTHETIC))
		temp_shock = 0
	switch(100 - temp_shock)
		if(100 to INFINITY)
			icon_state = "health0"
		if(80 to 100)
			icon_state = "health1"
		if(60 to 80)
			icon_state = "health2"
		if(40 to 60)
			icon_state = "health3"
		if(20 to 40)
			icon_state = "health4"
		if(0 to 20)
			icon_state = "health5"
		else
			icon_state = "health6"

/atom/movable/screen/status/health/robot/update_status(mob/living/silicon/owner)
	if(owner.stat == DEAD)
		icon_state = "health7"
		return
	icon_state = owner.get_health_icon_state()

// This is empty once they've collapsed.
/atom/movable/screen/status/stamina
	name = "stamina"
	icon = 'icons/hud/stamina.dmi'
	icon_state = "stamina_full"
	screen_loc = UI_STAMINA
	updates_when_dead = TRUE

/atom/movable/screen/status/stamina/update_status(mob/living/owner)
	if(owner.stat == DEAD)
		icon_state = "stamina_dead"
		return
	var/stamina_loss = owner.get_stamina_loss()
	if(stamina_loss >= STAMINA_LOSS_COLLAPSE)
		icon_state = "stamina_crit"
	else if(stamina_loss > 0)
		icon_state = "stamina_[ceil(stamina_loss / (STAMINA_LOSS_COLLAPSE / 5))]"
	else
		icon_state = "stamina_full"

/atom/movable/screen/status/oxygen
	name = "oxygen"
	icon_state = "oxy0"
	screen_loc = UI_OXYGEN

/atom/movable/screen/status/oxygen/update_status(mob/living/carbon/owner)
	icon_state = (owner.hal_screwyhud == 3 || owner.oxygen_alert) ? "oxy1" : "oxy0"

/atom/movable/screen/status/toxin
	name = "toxin"
	icon_state = "tox0"
	screen_loc = UI_TOXIN

/atom/movable/screen/status/toxin/update_status(mob/living/carbon/owner)
	icon_state = (owner.hal_screwyhud == 4 || owner.toxins_alert) ? "tox1" : "tox0"

/atom/movable/screen/status/fire
	name = "fire"
	icon_state = "fire0"
	screen_loc = UI_FIRE

/atom/movable/screen/status/fire/update_status(mob/living/carbon/owner)
	icon_state = "fire[owner.fire_alert]" // This is 0 if there's no alert, 1 for cold and 2 for heat.

/atom/movable/screen/status/pressure
	name = "pressure"
	icon_state = "pressure0"
	screen_loc = UI_PRESSURE

/atom/movable/screen/status/pressure/update_status(mob/living/carbon/owner)
	icon_state = "pressure[owner.pressure_alert]"

/atom/movable/screen/status/body_temperature
	name = "body temperature"
	icon_state = "temp1"
	screen_loc = UI_TEMP
	updates_when_dead = TRUE

/atom/movable/screen/status/body_temperature/update_status(mob/living/owner)
	switch(owner.bodytemperature) //310.055 optimal body temp
		if(345 to INFINITY)
			icon_state = "temp4"
		if(335 to 345)
			icon_state = "temp3"
		if(327 to 335)
			icon_state = "temp2"
		if(316 to 327)
			icon_state = "temp1"
		if(300 to 316)
			icon_state = "temp0"
		if(295 to 300)
			icon_state = "temp-1"
		if(280 to 295)
			icon_state = "temp-2"
		if(260 to 280)
			icon_state = "temp-3"
		else
			icon_state = "temp-4"

// Humans go by what their species can handle instead.
/atom/movable/screen/status/body_temperature/human
	updates_when_dead = FALSE

/atom/movable/screen/status/body_temperature/human/update_status(mob/living/carbon/human/owner)
	var/decl/species/species = owner.species
	var/temp_step
	if(owner.bodytemperature >= species.body_temperature)
		temp_step = (species.heat_level_1 - species.body_temperature) / 4

		if(owner.bodytemperature >= species.heat_level_1)
			icon_state = "temp4"
		else if(owner.bodytemperature >= species.body_temperature + temp_step * 3)
			icon_state = "temp3"
		else if(owner.bodytemperature >= species.body_temperature + temp_step * 2)
			icon_state = "temp2"
		else if(owner.bodytemperature >= species.body_temperature + temp_step * 1)
			icon_state = "temp1"
		else
			icon_state = "temp0"

	else if(owner.bodytemperature < species.body_temperature)
		temp_step = (species.body_temperature - species.cold_level_1) / 4

		if(owner.bodytemperature <= species.cold_level_1)
			icon_state = "temp-4"
		else if(owner.bodytemperature <= species.body_temperature - temp_step * 3)
			icon_state = "temp-3"
		else if(owner.bodytemperature <= species.body_temperature - temp_step * 2)
			icon_state = "temp-2"
		else if(owner.bodytemperature <= species.body_temperature - temp_step * 1)
			icon_state = "temp-1"
		else
			icon_state = "temp0"

/atom/movable/screen/status/body_temperature/robot
	icon_state = "temp0"

/atom/movable/screen/status/body_temperature/robot/update_status(mob/living/owner)
	switch(owner.bodytemperature) //310.055 optimal body temp
		if(335 to INFINITY)
			icon_state = "temp2"
		if(320 to 335)
			icon_state = "temp1"
		if(300 to 320)
			icon_state = "temp0"
		if(260 to 300)
			icon_state = "temp-1"
		else
			icon_state = "temp-2"

/atom/movable/screen/status/nutrition
	name = "nutrition"
	icon_state = "nutrition0"
	screen_loc = UI_NUTRITION

/atom/movable/screen/status/nutrition/update_status(mob/living/carbon/owner)
	switch(owner.nutrition)
		if(450 to INFINITY)
			icon_state = "nutrition0"
		if(350 to 450)
			icon_state = "nutrition1"
		if(250 to 350)
			icon_state = "nutrition2"
		if(150 to 250)
			icon_state = "nutrition3"
		else
			icon_state = "nutrition4"

/atom/movable/screen/status/charge
	name = "charge"
	icon = 'icons/hud/robot/robot.dmi'
	icon_state = "charge-empty"
	screen_loc = UI_NUTRITION

/atom/movable/screen/status/charge/update_status(mob/living/carbon/human/owner)
	var/obj/item/organ/internal/battery/battery = owner.get_working_organ(/decl/organ_function/power)
	icon_state = isnull(battery?.cell) ? "charge-empty" : get_charge_icon_state(battery.get_charge_fraction())

// Returns the icon state for a charge meter that's this full, from 0 to 1.
/proc/get_charge_icon_state(fraction)
	if(fraction <= 0)
		return "charge0"
	switch(fraction)
		if(0.75 to INFINITY)
			return "charge4"
		if(0.5 to 0.75)
			return "charge3"
		if(0.25 to 0.5)
			return "charge2"
		else
			return "charge1"

/atom/movable/screen/status/blob_health
	name = "blob health"
	icon_state = "block"
	screen_loc = UI_HEALTH

/atom/movable/screen/status/blob_power
	name = "blob power"
	icon_state = "block"
	screen_loc = UI_BLOB_POWER