/*
 * Layered Types
 *
 * Pipes, devices and meters on layers 2 and 4, for use on maps.
 * These already look like they're on their layer, so ones that share a tile appear side by side in the map editor.
 * Supply pipes usually go on layer 2 and scrubbers pipes on layer 4.
 *
 * Every icon file has a picture for each layer that's only used on maps, as update_icon() replaces it when the round starts.
 */
#define LAYERED_TYPES(PATH, ICON_STATE) \
##PATH/layer2 { \
	icon_state = ICON_STATE + "_map-2"; \
	pipe_layer = 2; \
} \
##PATH/layer4 { \
	icon_state = ICON_STATE + "_map-4"; \
	pipe_layer = 4; \
}

// The same as above, but for every colour of a pipe.
#define LAYERED_PIPE_TYPES(PATH, ICON_STATE) \
LAYERED_TYPES(##PATH, ICON_STATE) \
LAYERED_TYPES(##PATH/supply, ICON_STATE) \
LAYERED_TYPES(##PATH/scrubbers, ICON_STATE) \
LAYERED_TYPES(##PATH/yellow, ICON_STATE) \
LAYERED_TYPES(##PATH/cyan, ICON_STATE) \
LAYERED_TYPES(##PATH/green, ICON_STATE) \
LAYERED_TYPES(##PATH/purple, ICON_STATE)

// Straight and bent pipes
LAYERED_PIPE_TYPES(/obj/machinery/atmospherics/pipe/simple/visible, "intact")
LAYERED_PIPE_TYPES(/obj/machinery/atmospherics/pipe/simple/hidden, "intact-f")

// Manifolds
LAYERED_PIPE_TYPES(/obj/machinery/atmospherics/pipe/manifold/visible, "manifold")
LAYERED_PIPE_TYPES(/obj/machinery/atmospherics/pipe/manifold/hidden, "manifold-f")

// Four-way manifolds
LAYERED_PIPE_TYPES(/obj/machinery/atmospherics/pipe/manifold4w/visible, "manifold4w")
LAYERED_PIPE_TYPES(/obj/machinery/atmospherics/pipe/manifold4w/hidden, "manifold4w-f")

// Pipe caps
LAYERED_TYPES(/obj/machinery/atmospherics/pipe/cap/visible, "cap")
LAYERED_TYPES(/obj/machinery/atmospherics/pipe/cap/hidden, "cap-f")

// Pumps
LAYERED_TYPES(/obj/machinery/atmospherics/binary/pump, "intact_off")
LAYERED_TYPES(/obj/machinery/atmospherics/binary/pump/on, "intact_on")
LAYERED_TYPES(/obj/machinery/atmospherics/binary/pump/highcap, "intact_off")
LAYERED_TYPES(/obj/machinery/atmospherics/binary/pump/volume, "intact_off")
LAYERED_TYPES(/obj/machinery/atmospherics/binary/pump/volume/on, "intact_on")
LAYERED_TYPES(/obj/machinery/atmospherics/binary/pump/passive_gate, "intact_off")

// Valves
LAYERED_TYPES(/obj/machinery/atmospherics/binary/valve, "valve0")
LAYERED_TYPES(/obj/machinery/atmospherics/binary/valve/open, "valve1")
LAYERED_TYPES(/obj/machinery/atmospherics/binary/valve/digital, "valve0")

// Filters, mixers and T-valves
LAYERED_TYPES(/obj/machinery/atmospherics/trinary/filter, "intact_off")
LAYERED_TYPES(/obj/machinery/atmospherics/trinary/mixer, "intact_off")
LAYERED_TYPES(/obj/machinery/atmospherics/trinary/tvalve, "tvalve0")
LAYERED_TYPES(/obj/machinery/atmospherics/trinary/tvalve/digital, "tvalve0")
LAYERED_TYPES(/obj/machinery/atmospherics/trinary/tvalve/mirrored, "tvalvem0")
LAYERED_TYPES(/obj/machinery/atmospherics/trinary/tvalve/mirrored/digital, "tvalvem0")

// Connectors, heat exchangers and injectors
LAYERED_TYPES(/obj/machinery/atmospherics/unary/portables_connector, "intact")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/heat_exchanger, "intact")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/outlet_injector, "off")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/outlet_injector/on, "on")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/outlet_injector/acid_proof, "off")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/outlet_injector/acid_proof/on, "on")

// Vents
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_pump, "off")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_pump/on, "out")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_pump/siphon, "off")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_pump/siphon/on, "in")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_pump/high_volume, "off")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_pump/high_volume/on, "out")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_pump/high_volume/siphon, "off")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_pump/high_volume/siphon/on, "in")

// Scrubbers
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_scrubber, "off")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_scrubber/on, "on")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_scrubber/siphon, "off")
LAYERED_TYPES(/obj/machinery/atmospherics/unary/vent_scrubber/siphon/on, "in")

#undef LAYERED_PIPE_TYPES
#undef LAYERED_TYPES

/*
 * Meters
 *
 * These have to be on the same layer as the pipe that they read.
 * They're moved both ways on the map as they don't know which way it goes until the round starts.
 */
/obj/machinery/meter/layer2
	pixel_x = -PIPE_LAYER_OFFSET
	pixel_y = -PIPE_LAYER_OFFSET
	pipe_layer = 2

/obj/machinery/meter/layer4
	pixel_x = PIPE_LAYER_OFFSET
	pixel_y = PIPE_LAYER_OFFSET
	pipe_layer = 4