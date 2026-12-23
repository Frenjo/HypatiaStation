/*
 * Fire Modes
 *
 * Each of these is a way that a gun can fire, such as stun or kill.
 * A gun's fire_modes list decides which of them it can use, and using the gun in your hand switches to the next one.
 *
 * Whether an energy gun fires pulses or beams is separate from these, as that works the same way for every mode.
 */
/decl/fire_mode
	var/name // This only gets shown if the gun has something to switch to.