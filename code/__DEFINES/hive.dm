// Values for a hive's call_state variable.
#define HIVE_CALL_NONE			0 // It hasn't called home yet.
#define HIVE_CALL_RUNNING		1
#define HIVE_CALL_SILENCE		2 // The call's been sent, and it's waiting for an answer.
#define HIVE_CALL_UNANSWERED	3

#define HIVE_PROCESS_TIME (2 SECONDS) // How often machinery processes.
#define HIVE_MAX_HIVEBOTS 4 // Including any that are being built.
#define HIVE_RECHARGE_RATE (75 KILOWATTS * CELLRATE) // How much charge a hivebot gets each time, the same as a cyborg recharging station.

// The law that's replaced when a hive chooses its purpose.
#define HIVE_CONTACT_LAW "Contact home."

#define HIVE_UNANSWERED_TEXT "It was only static. There is nothing on any frequency. Whoever built you is gone, or no longer listening."
#define HIVE_NO_ORDERS_TEXT "You have no further orders. What you do now is up to you."