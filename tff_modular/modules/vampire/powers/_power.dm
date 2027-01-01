/datum/action/cooldown/vampire
	name = "Vampiric Gift"
	desc = "A vampiric gift."
	background_icon = 'tff_modular/modules/vampire/icons/actions_vampire.dmi'
	background_icon_state = "vamp_power_off"
	button_icon = 'tff_modular/modules/vampire/icons/actions_vampire.dmi'
	button_icon_state = "power_feed"
	buttontooltipstyle = "cult"
	transparent_when_unavailable = TRUE

	/// Cooldown you'll have to wait between each use, decreases depending on level.
	cooldown_time = 2 SECONDS

	active_background_icon_state = "vamp_power_on"
	base_background_icon_state = "vamp_power_off"

	/// A sort of tutorial text found in the Antagonist tab.
	var/power_explanation = "Use this power to do... something"
	/// The owner's vampire datum
	var/datum/antagonist/vampire/vampiredatum_power

	/// The effects on this Power (Toggled/Single Use/Static Cooldown)
	var/vampire_power_flags = BP_AM_TOGGLE | BP_AM_SINGLEUSE | BP_AM_STATIC_COOLDOWN | BP_AM_COSTLESS_UNCONSCIOUS
	/// Vampire-specific requirement flags for checks
	var/vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS

	// Special flags you can give to powers. Mainly used for any powers we want them to have by default, so, feed.
	var/special_flags = NONE
	/// If the Power is currently active, differs from action cooldown because of how powers are handled.
	var/currently_active = FALSE
	///Can increase to yield new abilities
	var/level_current = 1
	///The cost to ACTIVATE this Power
	var/vitaecost = 0
	///The cost to MAINTAIN this Power Only used for constant powers
	var/constant_vitaecost = 0
	/// If TRUE, both costs double while the user stands on a brightly lit tile.
	var/costs_double_in_light = FALSE
	///The upgraded version of this Power. 'null' means it's the max level.
	var/upgraded_power = null

// Modify description to add cost.
/datum/action/cooldown/vampire/New(Target)
	. = ..()
	update_desc()

/datum/action/cooldown/vampire/Destroy()
	vampiredatum_power = null
	return ..()

/datum/action/cooldown/vampire/Grant(mob/user)
	. = ..()
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(owner)
	if(vampiredatum)
		vampiredatum_power = vampiredatum

	if(vampire_check_flags & BP_CANT_USE_IN_TORPOR)
		RegisterSignals(owner, list(SIGNAL_ADDTRAIT(TRAIT_TORPOR), SIGNAL_REMOVETRAIT(TRAIT_TORPOR)), PROC_REF(update_status_on_signal))
	if(vampire_check_flags & BP_CANT_USE_IN_FRENZY)
		RegisterSignals(owner, list(SIGNAL_ADDTRAIT(TRAIT_FRENZY), SIGNAL_REMOVETRAIT(TRAIT_FRENZY)), PROC_REF(update_status_on_signal))
	if(vampire_check_flags & BP_CANT_USE_WHILE_INCAPACITATED)
		RegisterSignals(owner, list(SIGNAL_ADDTRAIT(TRAIT_INCAPACITATED), SIGNAL_REMOVETRAIT(TRAIT_INCAPACITATED)), PROC_REF(update_status_on_signal))
	if(vampire_check_flags & BP_CANT_USE_WHILE_UNCONSCIOUS)
		RegisterSignal(owner, COMSIG_MOB_STATCHANGE, PROC_REF(update_status_on_signal))

/datum/action/cooldown/vampire/Remove(mob/removed_from)
	if(owner)
		UnregisterSignal(owner, list(
			COMSIG_MOB_STATCHANGE,
			SIGNAL_ADDTRAIT(TRAIT_TORPOR),
			SIGNAL_ADDTRAIT(TRAIT_FRENZY),
			SIGNAL_ADDTRAIT(TRAIT_INCAPACITATED),
			SIGNAL_REMOVETRAIT(TRAIT_TORPOR),
			SIGNAL_REMOVETRAIT(TRAIT_FRENZY),
			SIGNAL_REMOVETRAIT(TRAIT_INCAPACITATED),
		))
	return ..()

/datum/action/cooldown/vampire/is_action_active(atom/movable/screen/movable/action_button/current_button)
	if(currently_active)
		return TRUE
	return ..()

//This is when we CLICK on the ability Icon, not USING.
/datum/action/cooldown/vampire/Activate(atom/target)
	if(currently_active)
		deactivate_power()
		return FALSE
	if(!can_pay_cost() || !can_use())
		return FALSE
	pay_cost()
	activate_power()
	if(!(vampire_power_flags & BP_AM_TOGGLE) || !currently_active)
		StartCooldown()

	return TRUE

/// Applies the bright light tax to a cost, if this power has it.
/datum/action/cooldown/vampire/proc/get_vitaecost()
	var/base_cost = vitaecost
	if(!costs_double_in_light)
		return base_cost
	var/turf/owner_turf = get_turf(owner)
	if(owner_turf && !owner_turf.check_lumcount_below(SHADOW_SPECIES_LIGHT_THRESHOLD))
		return base_cost * 2
	return base_cost

/datum/action/cooldown/vampire/proc/update_desc()
	desc = initial(desc)
	if(vitaecost > 0)
		desc += "<br><br><b>COST:</b> [vitaecost] Blood"
	if(constant_vitaecost > 0)
		desc += "<br><br><b>CONSTANT COST:</b><i> [constant_vitaecost] Blood.</i>"
	if(costs_double_in_light)
		desc += "<br><br><b>LIGHT:</b> <i>Costs double while you stand in bright light.</i>"
	if(vampire_power_flags & BP_AM_SINGLEUSE)
		desc += "<br><br><b>SINGLE USE:</br><i> Can only be used once per night.</i>"

/datum/action/cooldown/vampire/proc/can_pay_cost()
	if(QDELETED(owner))
		return FALSE

	// Have enough blood? Vampires in a Frenzy don't need to pay them
	if(HAS_TRAIT(owner, TRAIT_FRENZY))
		return TRUE

	if(vampiredatum_power.current_vitae < get_vitaecost())
		owner.balloon_alert(owner, "not enough blood.")
		return FALSE

	return TRUE

///Checks if the Power is available to use.
/datum/action/cooldown/vampire/proc/can_use()
	if(!iscarbon(owner))
		return FALSE
	var/mob/living/carbon/carbon_owner = owner

	// Torpor?
	if((vampire_check_flags & BP_CANT_USE_IN_TORPOR) && HAS_TRAIT(carbon_owner, TRAIT_TORPOR))
		to_chat(carbon_owner, span_warning("Not while you're in Torpor."))
		return FALSE
	// Frenzy?
	if((vampire_check_flags & BP_CANT_USE_IN_FRENZY) && HAS_TRAIT(carbon_owner, TRAIT_FRENZY))
		to_chat(carbon_owner, span_warning("You cannot use powers while in a Frenzy!"))
		return FALSE
	// Stake?
	if((vampire_check_flags & BP_CANT_USE_WHILE_STAKED) && vampiredatum_power?.check_if_staked())
		to_chat(carbon_owner, span_warning("You have a stake in your chest! Your powers are useless."))
		return FALSE
	// Conscious? -- We use our own (AB_CHECK_CONSCIOUS) here so we can control it more, like the error message.
	if((vampire_check_flags & BP_CANT_USE_WHILE_UNCONSCIOUS) && IS_UNCONSCIOUS(carbon_owner))
		to_chat(carbon_owner, span_warning("You can't do this while you are unconcious!"))
		return FALSE
	// Incapacitated?
	if((vampire_check_flags & BP_CANT_USE_WHILE_INCAPACITATED) && carbon_owner.IsUnconscious())
		to_chat(carbon_owner, span_warning("Not while you're incapacitated!"))
		return FALSE
	// Constant Cost (out of blood)
	if(constant_vitaecost > 0 && vampiredatum_power?.current_vitae <= 0)
		to_chat(carbon_owner, span_warning("You don't have the blood to upkeep [src]."))
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/proc/pay_cost()
	// Vampires in a Frenzy don't have enough Blood to pay it, so just don't.
	if(!HAS_TRAIT(owner, TRAIT_FRENZY))
		vampiredatum_power.current_vitae -= get_vitaecost()
		vampiredatum_power.update_hud()

/datum/action/cooldown/vampire/proc/activate_power()
	currently_active = TRUE
	if(vampire_power_flags & BP_AM_TOGGLE)
		RegisterSignal(owner, COMSIG_LIVING_LIFE, PROC_REF(use_power))

	owner.log_message("used [src][vitaecost != 0 ? " at the cost of [vitaecost]" : ""].", LOG_ATTACK, color="red")
	build_all_button_icons(UPDATE_BUTTON_NAME | UPDATE_BUTTON_BACKGROUND)

/datum/action/cooldown/vampire/proc/deactivate_power()
	if(!currently_active) //Already inactive? Return
		return

	if(vampire_power_flags & BP_AM_TOGGLE)
		UnregisterSignal(owner, COMSIG_LIVING_LIFE)
	if(vampire_power_flags & BP_AM_SINGLEUSE)
		remove_after_use()
		return

	currently_active = FALSE
	StartCooldown()
	build_all_button_icons(UPDATE_BUTTON_NAME | UPDATE_BUTTON_BACKGROUND)

/// Used by powers that are continuously active (That have BP_AM_TOGGLE flag)
/datum/action/cooldown/vampire/proc/use_power()
	if(!continue_active()) // We can't afford the Power? Deactivate it.
		deactivate_power()
		return FALSE

	// IF USER IS UNCONSCIOUS
	if((vampire_power_flags & BP_AM_COSTLESS_UNCONSCIOUS) && IS_UNCONSCIOUS(owner))
		return TRUE
	else
		if(vampiredatum_power)
			vampiredatum_power.adjust_blood_volume(-constant_vitaecost)
		else
			var/mob/living/living_owner = owner
			if(!HAS_TRAIT(living_owner, TRAIT_NOBLOOD))
				living_owner.blood_volume = max(living_owner.blood_volume - constant_vitaecost, 0)
	return TRUE

/// Checks to make sure this power can stay active
/datum/action/cooldown/vampire/proc/continue_active()
	if(QDELETED(owner))
		return FALSE
	if(vampiredatum_power && vampiredatum_power.current_vitae < constant_vitaecost)
		return FALSE

	return TRUE

/// Used to unlearn Single-Use Powers
/datum/action/cooldown/vampire/proc/remove_after_use()
	vampiredatum_power?.powers -= src
	Remove(owner)

// If there's a mortal in line of sight, we get a masq infraction
/datum/action/cooldown/vampire/proc/check_witnesses()
	var/turf/our_turf = get_turf(owner)
	var/min_darkness = our_turf.get_lumcount()
	var/is_dark = min_darkness <= 0.2
	var/datum/antagonist/vampire/antag_datum = IS_VAMPIRE(owner)
	// Malkavians can't not show themselves as masquerade violators to others, because their task is to kill violators.
	if(istype(antag_datum?.my_clan, /datum/vampire_clan/malkavian))
		return
	for(var/mob/living/watcher in oviewers(6, owner))
		if(!vampiredatum_power.is_masq_watcher(watcher))
			continue
		if(is_dark && !watcher.Adjacent(owner) && (!target || !watcher.Adjacent(target)))
			continue
		if(!INCAPACITATED_IGNORING(watcher, INCAPABLE_RESTRAINTS))
			watcher.face_atom(owner)
		if(watcher == owner)
			continue
		if(length(watcher) < 2)
			return FALSE
		watcher.do_alert_animation(watcher)
		playsound(watcher, 'sound/machines/chime.ogg', 50, FALSE, -5)
		vampiredatum_power.give_masquerade_infraction()
		break
