//Добавление в префы альтернативного имени, которое будет применяться к спаунерам Интердайна и экипажа DS-2.
/datum/preference/name/syndicate
	explanation = "Syndicate name"
	group = "backup_human"
	savefile_key = "syndicate_ghost_name"

/datum/preference/name/syndicate/create_informed_default_value(datum/preferences/preferences)
	var/gender = preferences.read_preference(/datum/preference/choiced/gender)

	return generate_random_name(gender)
