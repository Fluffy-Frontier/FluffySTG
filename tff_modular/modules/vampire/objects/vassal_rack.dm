/obj/structure/vampire/ritualrack
	name = "ritual rack"
	desc = "If this wasn't meant for creepy rituals, then someone has some fairly horrifying hobbies."
	icon = 'tff_modular/modules/vampire/icons/vamp_obj.dmi'
	icon_state = "vassalrack"
	anchored = FALSE
	density = TRUE
	can_buckle = TRUE
	buckle_lying = 180
	ghost_desc = "This is a ritual rack, which allows vampires to perform rituals."
	vampire_desc = "This is a ritual rack, which allows vampires to perform rituals. This costs blood to do.\n\
		Simply right-click and choose ritual to choose."
	curator_desc = "This is the ritual rack, which monsters use to perform empowering rituals. \n\
		Their rituals take time, allowing us to disrupt them."
	var/list/vampire_rituals = list(
		"New Discipline",
	)
/obj/structure/vampire/ritualrack/examine(mob/user)
	. = ..()
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(user)
	if(vampiredatum)
		if(!IS_FLEDGLING(user))
			. += span_info("You are capable of performing rituals.")
		else
			. += span_warning("You cannot perform rituals!")

/obj/structure/vampire/ritualrack/atom_deconstruct(disassembled = TRUE)
	. = ..()
	new /obj/item/stack/sheet/iron(src.loc, 4)
	new /obj/item/stack/rods(loc, 4)
	qdel(src)

/obj/structure/vampire/ritualrack/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(!.)
		return FALSE
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(user)
	if(vampiredatum && !IS_FLEDGLING(user))
		if(vampiredatum.vampire_level_unspent < 1)
			to_chat(user, span_awe("You must have unspent level point to perform rituals!"))
			return FALSE
		var/choice = tgui_input_list(user, "What ritual do you wish to perform?", "Rituals", vampire_rituals)
		if(!choice)
			return FALSE
		if(choice == "New Discipline")
			perform_empower(user)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/structure/vampire/ritualrack/proc/perform_empower(mob/user)
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(user)
	var/list/disciplines_to_learn = list(
		/datum/discipline/celerity::name = /datum/discipline/celerity,
		/datum/discipline/auspex::name = /datum/discipline/auspex,
		/datum/discipline/dominate::name = /datum/discipline/dominate,
		/datum/discipline/presence::name = /datum/discipline/presence,
		/datum/discipline/potence::name = /datum/discipline/potence,
		/datum/discipline/obfuscate::name = /datum/discipline/obfuscate,
		/datum/discipline/fortitude::name = /datum/discipline/fortitude,
		/datum/discipline/dementation::name = /datum/discipline/dementation,
		/datum/discipline/thaumaturgy::name = /datum/discipline/thaumaturgy,
		/datum/discipline/obtenebration::name = /datum/discipline/obtenebration
	)
	var/choice = tgui_input_list(user, "What discipline do you wish to learn?", "Empower", disciplines_to_learn)
	if(!choice)
		return FALSE
	var/datum/discipline/new_discipline = disciplines_to_learn[choice]
	if(locate(new_discipline.type) in (vampiredatum.owned_disciplines))
		return FALSE
	if(!do_after(user, 7 SECONDS, src))
		return FALSE
	if(vampiredatum.vampire_level_unspent < 1)
		return FALSE
	vampiredatum.rank_down()
	vampiredatum.owned_disciplines += new new_discipline(vampiredatum)
	new_discipline.apply_discipline_quirks(vampiredatum)
	to_chat(user, span_awe("You have learned new discipline..."))
