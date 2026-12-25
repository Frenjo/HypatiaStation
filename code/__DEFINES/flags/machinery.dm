/*
 * Machinery Flags
 * These determine which common interactions a given machine supports.
 * Used by /obj/machinery/var/machinery_flags.
 */
#define MACHINERY_FLAG_HAS_PANEL BITFLAG(0) // Has a maintenance panel which is toggled with a screwdriver.
#define MACHINERY_FLAG_CAN_DISMANTLE BITFLAG(1) // Can be dismantled into a machine frame while its maintenance panel is open, see the dismantling_type var.