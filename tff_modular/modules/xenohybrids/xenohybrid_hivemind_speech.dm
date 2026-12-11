/datum/species/xeno/New()
	. = ..()
	mutant_organs += /obj/item/organ/alien/hivenode_hybrid

/datum/language_holder/xeno
	understood_languages = list(
		/datum/language/common = list(LANGUAGE_SPECIES),
		/datum/language/xenocommon = list(LANGUAGE_SPECIES),
	)
	spoken_languages = list(
		/datum/language/common = list(LANGUAGE_SPECIES),
		/datum/language/xenocommon = list(LANGUAGE_SPECIES),
	)

/datum/species/xeno
	species_language_holder = /datum/language_holder/xeno

/obj/item/organ/alien/hivenode_hybrid
	name = "hive node"
	icon_state = "hivenode"
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_XENO_HIVENODE
	w_class = WEIGHT_CLASS_TINY
	actions_types = list(/datum/action/cooldown/alien/whisper)

#define MODE_ALIEN_HYBRID "alientalk_h"
#define MODE_KEY_ALIEN_HYBRID "x"


/datum/saymode/xenohybrid
	key = MODE_KEY_ALIEN_HYBRID
	mode = MODE_ALIEN_HYBRID
	allows_custom_say_emotes = TRUE

/mob/proc/hivecheck_hybrid()
	return FALSE


/datum/saymode/xenohybrid/can_be_used_by(mob/living/user)
	if(!user.hivecheck_hybrid())
		return FALSE
	return TRUE

/datum/saymode/xenohybrid/handle_message/handle_message(
	mob/living/user,
	message,
	list/spans = list(),
	datum/language/language,
	list/message_mods = list()
)
	user.alien_talk_hybrid(message, spans, message_mods)
	return SAYMODE_MESSAGE_HANDLED

// Father, forgive me for i will sin

/mob/living/proc/alien_talk_hybrid(message, list/spans = list(), list/message_mods = list(), shown_name = real_name, big_voice = FALSE)
	log_sayverb_talk(message, message_mods, tag = "alien hivemind")
	message = trim(message)
	if(!message)
		return

	var/message_a = generate_messagepart(message, spans, message_mods)
	var/hivemind_spans = "alien hybrid"
	if(big_voice)
		hivemind_spans += " big"
	var/rendered = "<i><span class='[hivemind_spans]'><font color='#33cc99'>Hybrid Hivemind, [span_name("[shown_name]")] <span class='message'>[message_a]</span></font></span></i>"
	for(var/mob/player in GLOB.player_list)
		if(!IS_UNCONSCIOUS_OR_CRIT(player) && player.hivecheck_hybrid())
			to_chat(player, rendered, type = MESSAGE_TYPE_RADIO, avoid_highlighting = player == src)
		else if(player in GLOB.dead_mob_list)
			var/link = FOLLOW_LINK(player, src)
			to_chat(player, "[link] [rendered]", type = MESSAGE_TYPE_RADIO)

/mob/living/carbon/hivecheck_hybrid()
	var/obj/item/organ/alien/hivenode_hybrid/N = get_organ_by_type(/obj/item/organ/alien/hivenode_hybrid)
	if(N) //Mob has alien hive node and is not under the dead queen special effect.
		return TRUE

#undef MODE_ALIEN_HYBRID
#undef MODE_KEY_ALIEN_HYBRID
