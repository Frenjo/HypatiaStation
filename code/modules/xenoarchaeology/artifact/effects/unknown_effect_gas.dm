// Releases a gas, a lot at once when touched or a little at a time from its aura.
/datum/artifact_effect/gas
	var/gas_type = null

/datum/artifact_effect/gas/New()
	..()
	effect = pick(EFFECT_TOUCH, EFFECT_AURA)
	effect_type = pick(6, 7)

/datum/artifact_effect/gas/DoEffectTouch(mob/user)
	release_gas(rand(2, 15))

/datum/artifact_effect/gas/DoEffectAura()
	release_gas(pick(0, 0, 0.1, rand()))

/datum/artifact_effect/gas/proc/release_gas(amount)
	var/turf/holder_loc = holder?.loc
	if(istype(holder_loc))
		holder_loc.assume_gas(gas_type, amount)

/datum/artifact_effect/gas/co2
	effecttype = "gasco2"
	gas_type = /decl/xgm_gas/carbon_dioxide

/datum/artifact_effect/gas/nitro
	effecttype = "gasnitro"
	gas_type = /decl/xgm_gas/nitrogen

/datum/artifact_effect/gas/oxy
	effecttype = "gasoxy"
	gas_type = /decl/xgm_gas/oxygen

/datum/artifact_effect/gas/plasma
	effecttype = "gasplasma"
	gas_type = /decl/xgm_gas/plasma

/datum/artifact_effect/gas/sleeping
	effecttype = "gassleeping"
	gas_type = /decl/xgm_gas/nitrous_oxide