// The ends of a pipe or disposal fitting, relative to the direction that it's facing.
#define PIPE_END_FRONT BITFLAG(0)
#define PIPE_END_BACK BITFLAG(1)
#define PIPE_END_CLOCKWISE BITFLAG(2)
#define PIPE_END_ANTICLOCKWISE BITFLAG(3)

// Which directions a pipe fitting can face.
#define PIPE_ROTATE_ANY 0 // Any of the four cardinal directions.
#define PIPE_ROTATE_TWO_WAY 1 // Only north or east, as it's the same from both sides.
#define PIPE_ROTATE_ONE_WAY 2 // Only south, as it's the same from every side.
#define PIPE_ROTATE_DIAGONAL 3 // Only diagonals, which are the two directions that a bent pipe connects to.