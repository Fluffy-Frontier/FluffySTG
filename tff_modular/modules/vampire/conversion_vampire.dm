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
/datum/antagonist/vampire/proc/can_make_vassal(mob/living/carbon/human/conversion_target)
	var/mob/living/living_vampire = owner.current

	if(is_species(conversion_target, BLOODSUCKER_RESTRICTED_SPECIES))
		return FALSE
	if(conversion_target.blood_volume > BLOOD_VOLUME_BAD)
		return FALSE

	if(issilicon(conversion_target))
		return FALSE

	if(IS_FLEDGLING(living_vampire))
		return FALSE

	if(!my_clan)
		return FALSE

#ifndef VAMPIRE_TESTING
	if(!conversion_target.ckey)
		return FALSE
#endif

	if(!iscarbon(conversion_target) || !conversion_target.mind || HAS_MIND_TRAIT(conversion_target, TRAIT_UNCONVERTABLE) || is_blacklisted_antag(conversion_target))
		return FALSE

	if(IS_FLEDGLING(conversion_target))
		return FALSE

	if(IS_DEAD_OR_FAKING(conversion_target))
		return FALSE
	return TRUE

/datum/antagonist/vampire/proc/make_vassal(mob/living/conversion_target)
	// Set the master, then give the datum.
	var/datum/antagonist/vampire/fledgling/vassaldatum = new(conversion_target.mind)
	conversion_target.mind.add_antag_datum(vassaldatum)
	vassaldatum.master = src
	var/datum/vampire_clan/forced_clan = my_clan.type
	vassaldatum.my_clan = new forced_clan(vassaldatum)
	vassaldatum.my_clan.on_apply()
	if(vassaldatum.my_clan.antag_hud_icon) // regenerate their HUD if this clan has different icon
		add_team_hud(conversion_target)
	SEND_SIGNAL(conversion_target, COMSIG_VAMPIRE_CLAN_CHOSEN, vassaldatum, vassaldatum.my_clan)
	message_admins("[ADMIN_LOOKUPFLW(conversion_target)] has become a fledgling-vassal, and is enslaved to [ADMIN_LOOKUPFLW(owner.current)].")
	log_admin("[key_name(conversion_target)] has become a fledgling-vassal, and is enslaved to [key_name(owner.current)].")

	return TRUE
