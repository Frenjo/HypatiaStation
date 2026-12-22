/*
 * Floating
 *
 * Makes something gently bob up and down until it's told to stop, for things which hover.
 * This uses pixel_z, so it can play alongside anything which moves the atom with pixel_x and pixel_y.
 * Any other animations need ANIMATION_PARALLEL, or they'll stop this one.
 */
/atom/movable/proc/start_floating_animation()
	animate(src, pixel_z = initial(pixel_z) + 2, time = 2 SECONDS, loop = -1)
	animate(pixel_z = initial(pixel_z), time = 2 SECONDS)

/atom/movable/proc/stop_floating_animation(settle_time = 2 SECONDS)
	animate(src, pixel_z = initial(pixel_z), time = settle_time)