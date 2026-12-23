/*
 * Ballistic Gun Fire Modes
 */
// Automatic guns
/decl/fire_mode/ballistic/single
	name = "single shots"

/decl/fire_mode/ballistic/burst
	name = "bursts of three"
	burst = 3
	burst_spread = 5

// Double-barrelled shotguns
/decl/fire_mode/ballistic/one_barrel
	name = "one barrel"

/decl/fire_mode/ballistic/both_barrels
	name = "both barrels"
	burst = 2
	burst_delay = 0
	burst_spread = 5