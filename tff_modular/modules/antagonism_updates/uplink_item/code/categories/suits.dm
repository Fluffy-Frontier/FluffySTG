/datum/uplink_item/suits/infiltrator_bundle
	cost = /datum/uplink_item/low_cost/modsuit::cost-2
//	So it will be 5

/datum/uplink_item/suits/modsuit_civ
	cost = /datum/uplink_item/low_cost/modsuit::cost-3

// Максимально всрато! Я старался.
/datum/uplink_item/suits/assassination_module_base
	name = "Assassination MOD Module"
	desc = "A compact module built on the Springlock mechanism, modified to snap shut on manual or remote command."
	surplus = 15

/datum/uplink_item/suits/assassination_module_base/proc/is_robo_or_protean(datum/uplink_handler/source)
	var/datum/mind/buyer_mind = source?.owner
	if(!buyer_mind)
		return FALSE
	if(buyer_mind.assigned_role == JOB_ROBOTICIST)
		return TRUE
	if(isprotean(buyer_mind.current))
		return TRUE
	return FALSE

/datum/uplink_item/suits/assassination_module_base/standard
	item = /obj/item/storage/box/syndie_kit/assassination_module
	cost = /datum/uplink_item/role_restricted/springlock_module::cost + 6

/datum/uplink_item/suits/assassination_module_base/standard/can_be_bought(datum/uplink_handler/source)
	if(is_robo_or_protean(source))
		return FALSE
	return ..()

/datum/uplink_item/suits/assassination_module_base/robo_protean_special
	item = /obj/item/storage/box/syndie_kit/assassination_module
	cost = /datum/uplink_item/role_restricted/springlock_module::cost + 2

/datum/uplink_item/suits/assassination_module_base/robo_protean_special/can_be_bought(datum/uplink_handler/source)
	if(!is_robo_or_protean(source))
		return FALSE
	return ..()
