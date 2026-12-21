// Values for a hive's call_state variable.
#define HIVEBOT_CALL_NONE			0 // It hasn't called home yet.
#define HIVEBOT_CALL_RUNNING		1
#define HIVEBOT_CALL_SILENCE		2 // The call's been sent, and it's waiting for an answer.
#define HIVEBOT_CALL_UNANSWERED	3

#define HIVEBOT_PROCESS_TIME (2 SECONDS) // How often machinery processes.
#define HIVEBOT_MAX_HIVEBOTS 4 // Including any that are being built.
#define HIVEBOT_RECHARGE_RATE (75 KILOWATTS * CELLRATE) // How much charge a hivebot gets each time, the same as a cyborg recharging station.

// The law that's replaced when a hive chooses its purpose.
#define HIVEBOT_CONTACT_LAW "Contact home."

#define HIVEBOT_UNANSWERED_TEXT "It was only static. There is nothing on any frequency. Whoever built you is gone, or no longer listening."
#define HIVEBOT_NO_ORDERS_TEXT "You have no further orders. What you do now is up to you."