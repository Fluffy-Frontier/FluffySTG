/**
 * # Status effect
 *
 * This is the status effect given to Vampires in a Frenzy
 * This deals with everything entering/exiting Frenzy is meant to deal with.
 */
/atom/movable/screen/alert/status_effect/frenzy
	name = "Frenzy"
	desc = "You are in a Frenzy! You are entirely Feral and, depending on your Clan, fighting for your life!"
	icon = 'tff_modular/modules/vampire/icons/actions_vampire.dmi'
	icon_state = "frenzy_alert"
	alerttooltipstyle = "cult"

/datum/status_effect/frenzy
	id = "frenzy"
	status_type = STATUS_EFFECT_UNIQUE
	duration = STATUS_EFFECT_PERMANENT
	tick_interval = 1 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/frenzy

	/// The stored vampire antag datum
	var/datum/antagonist/vampire/vampiredatum

	/// Traits given by frenzy.
	var/static/list/frenzy_traits = list(
		TRAIT_DISCOORDINATED_TOOL_USER,
		TRAIT_FRENZY,
		TRAIT_PUSHIMMUNE,
		TRAIT_STRONG_GRABBER,
		TRAIT_STUNIMMUNE,
		TRAIT_BATON_RESISTANCE,
		TRAIT_IGNORESLOWDOWN,
	)

/datum/status_effect/frenzy/Destroy()
	. = ..()
	vampiredatum = null

/datum/status_effect/frenzy/on_apply()
	var/mob/living/carbon/carbon_owner = owner
	if(!iscarbon(carbon_owner))
		return FALSE
	vampiredatum = IS_VAMPIRE(carbon_owner)

	ASSERT(!isnull(vampiredatum), "Frenzy status effect applied to a non-vampire!")

	if(vampiredatum.current_vitae >= FRENZY_THRESHOLD_EXIT)
		return FALSE

	// Basic stuff
	carbon_owner.add_movespeed_modifier(/datum/movespeed_modifier/frenzy_speed)
	carbon_owner.add_client_colour(/datum/client_colour/frenzy, CLIENT_COLOR_SOURCE_VAMPIRE)
	carbon_owner.uncuff()
	carbon_owner.pulledby?.stop_pulling()
	carbon_owner.adjust_stamina_loss(-200)
	carbon_owner.SetAllImmobility(0)
	carbon_owner.set_resting(FALSE, silent = TRUE, instant = TRUE)

	// Alert them
	vampiredatum.disable_all_powers(forced = TRUE)
	vampiredatum.adjust_humanity(-2)
	to_chat(carbon_owner, span_userdanger("<font size='10'>BLOOD! YOU NEED BLOOD NOW!</font>"))
	to_chat(carbon_owner, span_announce("* Vampire Tip: While in Frenzy, you instantly aggressively grab, have stun immunity, and cannot use any powers outside of Feed and Trespass (If you have it)."))
	carbon_owner.balloon_alert(carbon_owner, "you enter a frenzy!")
	carbon_owner.playsound_local(null, 'tff_modular/modules/vampire/sound/rage_increase.ogg', 100, FALSE, pressure_affected = FALSE)

	// Stamina modifier
	if (ishuman(carbon_owner))
		var/mob/living/carbon/human/human_owner = carbon_owner
		MODIFY_PHYSIOLOGY(human_owner, STAMINA, 0.4)

	// Traits
	carbon_owner.add_traits(frenzy_traits, TRAIT_STATUS_EFFECT(id))

	return TRUE

/datum/status_effect/frenzy/on_remove()
	var/mob/living/carbon/carbon_owner = owner
	if(!iscarbon(carbon_owner))
		return

	COOLDOWN_START(vampiredatum, frenzy_cooldown, 30 SECONDS)

	// Basic stuff
	carbon_owner.remove_movespeed_modifier(/datum/movespeed_modifier/frenzy_speed)
	carbon_owner.remove_client_colour(CLIENT_COLOR_SOURCE_VAMPIRE)

	// Alert them
	carbon_owner.balloon_alert(carbon_owner, "you come back to your senses.")
	carbon_owner.playsound_local(null, 'tff_modular/modules/vampire/sound/rage_decrease.ogg', 100, FALSE, pressure_affected = FALSE)

	// Stamina modifier
	if (ishuman(carbon_owner))
		var/mob/living/carbon/human/human_owner = carbon_owner
		MODIFY_PHYSIOLOGY(human_owner, STAMINA, 1 / 0.4)

	// Traits
	carbon_owner.remove_traits(frenzy_traits, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/frenzy/tick()
	var/mob/living/carbon/carbon_owner = owner
	if(vampiredatum.current_vitae >= FRENZY_THRESHOLD_EXIT)
		qdel(src)
		return
	if(carbon_owner.stat == DEAD || HAS_TRAIT(carbon_owner, TRAIT_TORPOR))
		return FALSE
	else
		carbon_owner.adjust_fire_loss(0.75 + (vampiredatum.vampire_level * 0.05))
		carbon_owner.set_jitter_if_lower(10 SECONDS)

		carbon_owner.uncuff()

/datum/status_effect/frenzy/get_examine_text()
	return span_danger("[owner.p_They()] seem[owner.p_s()]... inhumane, and feral!")

/datum/movespeed_modifier/frenzy_speed
	blacklisted_movetypes = FLYING | FLOATING
	multiplicative_slowdown = -0.2 // Might seem very low but at this point we are already slow as balls from hunger

/atom/movable/screen/alert/status_effect/masquerade/MouseEntered(location,control,params)
	desc = initial(desc)
	return ..()
