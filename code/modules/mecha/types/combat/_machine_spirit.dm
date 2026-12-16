// The stages of the machine spirit's conversation with the pilot.
#define MACHINE_SPIRIT_DORMANT 0
#define MACHINE_SPIRIT_LISTENING 1 // Waiting for an answer.
#define MACHINE_SPIRIT_SILENT 2 // It won't speak again.
#define MACHINE_SPIRIT_APPEASED 3

// The message in binary, this is also decoded to show it in plain text.
#define MACHINE_SPIRIT_MESSAGE "0010101100101011001000000101010001101000011010010111001100100000011011010110000101100011011010000110100101101110011001010010000001101001011100110010000001100100011010010111001101100011011010000110000101110010011001110110010101100100001000000110100101101110011101000110111100100000011110010110111101110101011100100010000001100011011000010111001001100101001000000010101100101011000011010000101000101011001010110010000001000110011010010110011101101000011101000010000001110111011010010111010001101000001000000111010001101000011010010111001100100000011011010110000101100011011010000110100101101110011001010010110000100000011000010110111001100100001000000110011101110101011000010111001001100100001000000110100101110100001000000110011001110010011011110110110100100000011101000110100001100101001000000111001101101000011000010110110101100101001000000110111101100110001000000110010001100101011001100110010101100001011101000010000000101011001010110000110100001010001010110010101100100000010100110110010101110010011101100110010100100000011101000110100001101001011100110010000001101101011000010110001101101000011010010110111001100101001011000010000001100001011100110010000001111001011011110111010100100000011101110110111101110101011011000110010000100000011010000110000101110110011001010010000001101001011101000010000001100110011010010110011101101000011101000010000001100110011011110111001000100000011110010110111101110101001000000010101100101011"

/*
 * Machine Spirit
 *
 * An easter egg for pilots of combat exosuits. The words are in config/machine_spirit.txt, without it this does nothing.
 * Its lines are: the phrase which wakes the spirit, the question that it asks, and the answer.
 *
 * This is a reference to the old "SAM" code, which was commented out in _combat.dm for as long as we've had it.
 * Its message had to be decoded from binary to find out what it was, and its password was only stored as an MD5 hash.
 * The phrase that set it off was missing too, so this is our own version with the original message (and a typo fixed).
 */
/obj/mecha/combat
	var/machine_spirit = MACHINE_SPIRIT_DORMANT

/obj/mecha/combat/hear_talk(mob/speaker, text, verbage, speaking, alt_name, italics)
	. = ..()
	if(machine_spirit != MACHINE_SPIRIT_DORMANT || speaker != occupant)
		return
	var/list/words = get_machine_spirit_words()
	if(length(words) && findtext(ckey(html_decode(text)), words[1]))
		wake_machine_spirit(words[2])

/obj/mecha/combat/handle_pilot_topic(mob/user, datum/topic_input/topic)
	. = ..()
	if(topic.has("machine_spirit"))
		answer_machine_spirit(topic.get_str("machine_spirit"))

/obj/mecha/combat/get_system_ui_data()
	. = ..()
	if(machine_spirit == MACHINE_SPIRIT_APPEASED)
		. += list(alist("text" = "Machine spirit appeased", "damaged" = FALSE, "repairable" = FALSE))

// Returns the phrase, question and answer, or an empty list if they aren't set up.
/obj/mecha/combat/proc/get_machine_spirit_words()
	RETURN_TYPE(/list)

	var/static/list/words = null
	if(isnull(words))
		words = list()
		if(fexists("config/machine_spirit.txt"))
			var/list/lines = file2list("config/machine_spirit.txt")
			if(length(lines) >= 3 && ckey(lines[1]) && ckey(lines[3]))
				words = list(ckey(lines[1]), trim(lines[2]), ckey(lines[3]))
	return words

/obj/mecha/combat/proc/wake_machine_spirit(question)
	machine_spirit = MACHINE_SPIRIT_LISTENING
	show_machine_spirit("SGNL RCVD\nTAG ANL :: STTS ACCPTD\nINITSOC{buff:{128,0,NIL};p:'-zxf';stddev;inenc:'bin';outenc:'plain'}\nSOD ->\n[MACHINE_SPIRIT_MESSAGE]\n<- EOD\nSOCFLUSH\n", question)

// The pilot only gets one try at this.
/obj/mecha/combat/proc/answer_machine_spirit(answer)
	if(machine_spirit != MACHINE_SPIRIT_LISTENING)
		return
	machine_spirit = MACHINE_SPIRIT_SILENT

	var/list/words = get_machine_spirit_words()
	answer = ckey(answer)
	if(answer != words[3] && "the[answer]" != words[3])
		CLOSE_BROWSER(occupant, "window=machine_spirit")
		return

	machine_spirit = MACHINE_SPIRIT_APPEASED
	var/message = get_machine_spirit_message()
	show_machine_spirit("[message]\n\nFrom the lies of the Antipath, Circuit preserve us.")
	log_message(replacetext(message, "\n", "<br>"))

/obj/mecha/combat/proc/get_machine_spirit_message()
	. = ""
	for(var/i = 1, i < length(MACHINE_SPIRIT_MESSAGE), i += 8)
		. += ascii2text(text2num(copytext(MACHINE_SPIRIT_MESSAGE, i, i + 8), 2))
	return replacetext(., ascii2text(13), "")

// Types the text out on a terminal, and then asks the question if there is one.
/obj/mecha/combat/proc/show_machine_spirit(text, question = null)
	var/html = {"<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
body, #input {background: #000; color: #0f0; font-family: "Courier", monospace; font-size: 12px;}
#target {word-wrap: break-word; white-space: pre-wrap;}
#form {display: none; margin-top: 8px;}
#input {border: none; outline: none; width: 90%;}
</style>
</head>
<body>
<div id="target"></div>
<form id="form"><div>[html_encode(question)]</div><label for="input">&gt;</label> <input id="input" type="text" maxlength="100" autocomplete="off"></form>
<script>
var text = [json_encode(text)];
var question = [isnull(question) ? "false" : "true"];
var target = document.getElementById("target");
var form = document.getElementById("form");
var input = document.getElementById("input");
var position = 0;
var timer = setInterval(function() {
	position++;
	target.textContent = text.slice(0, position);
	if(position >= text.length) {
		clearInterval(timer);
		if(question) {
			form.style.display = "block";
			input.focus();
		}
	}
	window.scrollTo(0, document.body.scrollHeight);
}, 5);
form.onsubmit = function(event) {
	event.preventDefault();
	window.location.href = "byond://?src=\ref[src];machine_spirit=" + encodeURIComponent(input.value);
};
</script>
</body>
</html>"}
	SHOW_BROWSER(occupant, html, "window=machine_spirit;size=800x600")

#undef MACHINE_SPIRIT_DORMANT
#undef MACHINE_SPIRIT_LISTENING
#undef MACHINE_SPIRIT_SILENT
#undef MACHINE_SPIRIT_APPEASED

#undef MACHINE_SPIRIT_MESSAGE