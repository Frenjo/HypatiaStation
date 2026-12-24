/*
 * Fire Modes
 *
 * Each of these is a way that a gun can fire, such as stun or kill.
 * A gun's fire_modes list decides which of them it can use.
 * Energy guns switch to the next one when used in hand. Ballistic guns do it with alt-click, as using them in hand unloads them.
 *
 * Whether an energy gun fires pulses or beams is separate from these, as that works the same way for every mode.
 */
/decl/fire_mode
	var/name // This only gets shown if the gun has something to switch to.
	var/icon_suffix // Added to the gun's mode_icon_prefix, for guns which look different in each mode.

	var/burst = 1 // How many shots are fired at once.
	var/burst_delay = 0.2 SECONDS // The time between each shot in a burst.
	var/burst_spread = 0 // How much less accurate each shot in a burst is than the one before it, in degrees either way.
	var/shot_spread = 0 // How far off target every shot can be, in degrees either way. This is added to the one above.

	var/fire_delay = null // How long it takes before the gun can be fired again. If null, the gun keeps its own.