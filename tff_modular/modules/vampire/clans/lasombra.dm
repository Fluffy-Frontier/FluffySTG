/datum/vampire_clan/lasombra
	name = CLAN_LASOMBRA
	description = "Keepers of shadow and ruthless pragmatists, the Lasombra despise weakness and revere mastery above all else.\n\n\
		They seek out stations where nullspace runs thin, reaching through the veil to steal its living dark and shape it to their will. For all their vanity, no mirror will ever return their face, however warm they pretend to be.\n\n\
		Where other Kindred scheme from the throne room, the Lasombra rule from the dark behind it."
	join_icon_state = "lasombra"
	joinable_clan = TRUE
	default_humanity = 7
	join_description = "Proud, vain shadow-thieves who reach into nullspace and pay in blood for the darkness they pull out. No mirror holds their face, however alive they pretend to be."

/datum/vampire_clan/lasombra/New(datum/antagonist/vampire/owner_datum)
	. = ..()
	vampiredatum.owned_disciplines += new /datum/discipline/dominate(vampiredatum)
	vampiredatum.owned_disciplines += new /datum/discipline/obtenebration(vampiredatum)
	vampiredatum.owned_disciplines += new /datum/discipline/potence(vampiredatum)
	vampiredatum.owned_disciplines += new /datum/discipline/presence(vampiredatum)

// the regular vampire one gets stripped by blush of life, this one doesn't
/datum/vampire_clan/lasombra/apply_effects(mob/living/body)
	ADD_TRAIT(body, TRAIT_NO_MIRROR_REFLECTION, REF(src))

/datum/vampire_clan/lasombra/remove_effects(mob/living/body)
	REMOVE_TRAIT(body, TRAIT_NO_MIRROR_REFLECTION, REF(src))
