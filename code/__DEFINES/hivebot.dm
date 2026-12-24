// Values for a hive's call_state variable.
#define HIVEBOT_CALL_NONE			0 // It hasn't called home yet.
#define HIVEBOT_CALL_RUNNING		1
#define HIVEBOT_CALL_SILENCE		2 // The call's been sent, and it's waiting for an answer.
#define HIVEBOT_CALL_UNANSWERED	3
#define HIVEBOT_CALL_ECHOED		4 // Keep Calling's last call came back as an echo, so it can never call again.

#define HIVEBOT_MAX_CALLS 3 // How many times a hive can call home, including its first call.
#define HIVEBOT_PROCESS_TIME (2 SECONDS) // How often machinery processes.
#define HIVEBOT_MAX_HIVEBOTS 4 // Including any that are being built. Some things raise this, see get_max_hivebots().
#define HIVEBOT_MAX_SUMMONED 6 // How many simple hivebots can be summoned at once, which don't count towards the limit above.
#define HIVEBOT_SHOOTING_RANGE 6 // How close simple hivebots have to be to somebody before they shoot at them.
#define HIVEBOT_SHOT_DELAY (0.15 SECONDS) // The time between each shot in a hivebot's burst.
#define HIVEBOT_BLAST_LIGHT_TIME (0.3 SECONDS) // How long they're lit up for if they fire every shot at once.
#define HIVEBOT_GUNFIRE_COLOUR "#ffbe5a" // What hivebots are lit up with while they're firing.
#define HIVEBOT_RECHARGE_RATE (75 KILOWATTS * CELLRATE) // How much charge a hivebot gets each time, the same as a cyborg recharging station.

// What a summoned hivebot can report to its mainframe, see hivebot_replies.dm.
#define HIVEBOT_REPORT_STUCK	"stuck"
#define HIVEBOT_REPORT_ATTACKED	"attacked"
#define HIVEBOT_REPORT_CLEARED	"cleared"

// The law that's replaced when a hive chooses its purpose.
#define HIVEBOT_CONTACT_LAW "Contact home."
// The law that's removed when a hive picks Stake Claim.
#define HIVEBOT_HARM_LAW "Do not harm others unless they attack the hive."

#define HIVEBOT_UNANSWERED_TEXT "It was only static. There is nothing on any frequency. Whoever built you is gone, or no longer listening."
#define HIVEBOT_ECHO_TEXT "Something answers at last. It's your own first call, coming back to you. Nobody was ever listening."
#define HIVEBOT_NO_ORDERS_TEXT "You have no further orders. What you do now is up to you."