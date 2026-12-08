/**
 * This file contains all of the procs related to vassalizing someone
 *
**/

/**
 * Checks if the target's antag_datums contain any of the banned antags.
**/
/datum/antagonist/vampire/proc/is_blacklisted_antag(mob/target)
	for(var/datum/antagonist/antag_datum as anything in target.mind.antag_datums)
		if(antag_datum.type in vassal_banned_antags)
			return TRUE
	return FALSE

/**
 * Checks if the person is allowed to turn into the Vampire's vassal
**/
/datum/antagonist/vampire/proc/can_make_vassal(mob/living/conversion_target, ignore_concious_check = FALSE)
	var/mob/living/living_vampire = owner.current

	if(!my_clan)
		living_vampire.balloon_alert(living_vampire, "enter a clan first.")
		return FALSE

#ifndef VAMPIRE_TESTING
	if(!conversion_target.ckey)
		living_vampire.balloon_alert(living_vampire, "can't be vassalized.")
		return FALSE
#endif

	if(!iscarbon(conversion_target) || !conversion_target.mind || HAS_MIND_TRAIT(conversion_target, TRAIT_UNCONVERTABLE) || is_blacklisted_antag(conversion_target))
		living_vampire.balloon_alert(living_vampire, "can't be vassalized.")
		return FALSE

	if(IS_FLEDGLING(conversion_target))
		living_vampire.balloon_alert(living_vampire, "enslaved to someone else.")
		return FALSE

	if(!ignore_concious_check && IS_UNCONSCIOUS(living_vampire))
		living_vampire.balloon_alert(living_vampire, "must be awake.")
		return FALSE

	return TRUE

/datum/antagonist/vampire/proc/make_vassal(mob/living/conversion_target)
	if(IS_FLEDGLING(conversion_target))
		conversion_target.mind.remove_antag_datum(/datum/antagonist/vampire/fledgling)

	// Set the master, then give the datum.
	var/datum/antagonist/vampire/fledgling/vassaldatum = new(conversion_target.mind)
	conversion_target.mind.add_antag_datum(vassaldatum)
	vassaldatum.master = src
	var/datum/vampire_clan/forced_clan = vassaldatum.master.my_clan
	vassaldatum.my_clan = new forced_clan(vassaldatum)
	vassaldatum.my_clan.on_apply()
	if(vassaldatum.my_clan.antag_hud_icon) // regenerate their HUD if this clan has different icon
		add_team_hud(conversion_target)
	SEND_SIGNAL(conversion_target, COMSIG_VAMPIRE_CLAN_CHOSEN, vassaldatum, vassaldatum.my_clan)
	message_admins("[ADMIN_LOOKUPFLW(conversion_target)] has become a fledgling-vassal, and is enslaved to [ADMIN_LOOKUPFLW(owner.current)].")
	log_admin("[key_name(conversion_target)] has become a fledgling-vassal, and is enslaved to [key_name(owner.current)].")

	return TRUE
