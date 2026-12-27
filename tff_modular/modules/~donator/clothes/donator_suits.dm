// TFF Донаторские костюмы и куртки

/obj/item/clothing/suit/hooded/wintercoat/specialops
	name = "security long jacket"
	desc = "Long jacket developed by \"Armadyne\" for security officers. There is a blue Armadyne logo on the back. Made from materials to retain heat and can be used down to -20 Celsius."

	icon = 'tff_modular/master_files/icons/donator/obj/clothing/suit.dmi'
	icon_state = "mercreapercoat_summer"
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/suit.dmi'
	worn_icon_state = "mercreapercoat_summer"

	supports_variations_flags = CLOTHING_DIGITIGRADE_VARIATION_NO_NEW_ICON
	slot_flags = ITEM_SLOT_OCLOTHING|ITEM_SLOT_NECK

	hoodtype = /obj/item/clothing/head/hooded/winterhood/specialops

/obj/item/clothing/suit/hooded/wintercoat/specialops/winter
	name = "security winter long jacket"
	desc = "Long jacket developed by \"Armadyne\" for security personnel working in harsh, low temperature conditions. There is a blue Armadyne logo on the back. Made from materials to retain heat and can be used down to -40 Celsius."

	icon_state = "mercreapercoat_winter"
	worn_icon_state = "mercreapercoat_winter"

	hoodtype = /obj/item/clothing/head/hooded/winterhood/specialops/winter

/obj/item/clothing/head/hooded/winterhood/specialops
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/head.dmi'
	worn_icon_state = "mercreaperhood_summer"

/obj/item/clothing/head/hooded/winterhood/specialops/winter
	worn_icon_state = "mercreaperhood_winter"

/obj/item/clothing/suit/jacket/leather/futuristic //Fluffs for PhenyaMomota, contributor and maintainer
	name = "futuristic jacket"
	desc = "This jacket is equipped with electronic components, lighting, heating and other additional mechanisms from the hi-tech world. Inside you can find a tag that says it is Charles Ray property."
	icon = 'tff_modular/master_files/icons/donator/obj/clothing/suit.dmi'
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/suit.dmi'
	icon_state = "/obj/item/clothing/suit/jacket/leather/futuristic"
	post_init_icon_state = "fjacket"
	worn_icon_state = "fjacket"
	greyscale_config = /datum/greyscale_config/fjacket
	greyscale_config_worn = /datum/greyscale_config/fjacket/worn
	greyscale_colors = "#ffd900#00b7ff"
	flags_1 = IS_PLAYER_COLORABLE_1

/obj/item/clothing/suit/jacket/leather/futuristic/worn_overlays(mutable_appearance/standing, isinhands, icon_file)
	. = ..()
	if(!isinhands)
		. += emissive_appearance('tff_modular/master_files/icons/donator/mob/clothing/suit.dmi', "fjacket-emissive", src, alpha = src.alpha)

// Elder coat set - Full hunter outfit
/obj/item/clothing/under/eldercoat
	name = "hunter's uniform"
	desc = "Old-fashioned robes with a patterned pattern all over the clothes and a cape hanging from the left shoulder."
	icon = 'tff_modular/master_files/icons/donator/obj/clothing/under.dmi'
	icon_state = "eldercoat"
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/under.dmi'
	resistance_flags = FIRE_PROOF

/obj/item/clothing/shoes/eldercoat
	name = "leather boots"
	desc = "Old-fashioned leather boots in a dark shade"
	icon = 'tff_modular/master_files/icons/donator/obj/clothing/shoes.dmi'
	icon_state = "eldercoat"
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/shoes.dmi'
	resistance_flags = FIRE_PROOF

/obj/item/clothing/gloves/eldercoat
	name = "leather gloves"
	desc = "Elongated leather gloves of an old-fashioned kind."
	icon = 'tff_modular/master_files/icons/donator/obj/clothing/gloves.dmi'
	icon_state = "eldercoat"
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/gloves.dmi'
	resistance_flags = FIRE_PROOF

/obj/item/clothing/head/eldercoat
	name = "three-cornered hat"
	desc = "A pointed leather hat in a dark shade with a protruding feather."
	icon = 'tff_modular/master_files/icons/donator/obj/clothing/head.dmi'
	icon_state = "eldercoat"
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/head.dmi'
	resistance_flags = FIRE_PROOF

/obj/item/clothing/suit/jacket/leather/sailorlongcoat
	name = "sailor's longcoat"
	desc = "An old sailor's cloak. Although it's outdated, its previous owner carefully maintained the cloak's fabric."
	icon = 'tff_modular/master_files/icons/donator/obj/clothing/suit.dmi'
	icon_state = "sailor_coat"
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/suit.dmi'
	worn_icon_state = "sailor_coat"
	resistance_flags = FIRE_PROOF

/obj/item/clothing/suit/hooded/mark45_anomalist
	name = "Mk. 45 Anomalist Armor"
	desc = "Armor made on the basis of Mk. 45. This armor is worn by Catcrin anomalists, those who study the otherworldly world of ghosts, as well as associated with the elimination of various kinds of hostile anomalies. It is also decorated with special light armored fabric, showing the status of the carrier, and also protects it from potential shrapnel. The personal code of the person who wears this armor is written on the outside."
	icon = 'tff_modular/master_files/icons/donator/obj/clothing/suit.dmi'
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/suit.dmi'
	icon_state = "mark45_armor_anomalist"
	worn_icon_state = "mark45_armor_anomalist"
	hoodtype = /obj/item/clothing/head/hooded/mark45_anomalist
	supports_variations_flags = CLOTHING_DIGITIGRADE_VARIATION_NO_NEW_ICON
	body_parts_covered = CHEST
	armor_type = /datum/armor/suit_armor
	resistance_flags = FIRE_PROOF

/obj/item/clothing/suit/hooded/mark45_anomalist/Initialize(mapload)
	. = ..()
	if(islist(GLOB.security_wintercoat_allowed))
		allowed |= GLOB.security_wintercoat_allowed
	var/datum/component/toggle_attached_clothing/hood_comp = GetComponent(/datum/component/toggle_attached_clothing)
	if(hood_comp)
		hood_comp.parent_icon_state_suffix = ""
	RegisterSignal(src, COMSIG_ATOM_UPDATED_ICON, PROC_REF(lock_mark45_state))

/obj/item/clothing/suit/hooded/mark45_anomalist/proc/lock_mark45_state()
	SIGNAL_HANDLER
	if(icon_state != "mark45_armor_anomalist" || worn_icon_state != "mark45_armor_anomalist")
		icon_state = "mark45_armor_anomalist"
		worn_icon_state = "mark45_armor_anomalist"

/obj/item/clothing/head/hooded/mark45_anomalist
	name = "Mk. 45 Anomalist helmet"
	desc = "Helmet of the anomalist of the Catcrin army with additional decoration in the form of light armored fabric on it. It also provides protection from small shrapnel and shows the status of the wearer. The personal code of the person who wears this helmet is written on the outside."
	icon = 'tff_modular/master_files/icons/donator/obj/clothing/head.dmi'
	worn_icon = 'tff_modular/master_files/icons/donator/mob/clothing/head.dmi'
	icon_state = "mark45_helmet_anomalist"
	worn_icon_state = "mark45_helmet_anomalist"
	clothing_flags = SNUG_FIT | STACKABLE_HELMET_EXEMPT
	flags_cover = HEADCOVERSEYES|EARS_COVERED
	flags_inv = HIDEHAIR
	armor_type = /datum/armor/head_helmet
	resistance_flags = FIRE_PROOF

