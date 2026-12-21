//DS-2
/obj/effect/mapping_helpers/airlock/access/any/syndicate/ds2/get_access()
	var/list/access_list = ..()
	access_list += list(ACCESS_CYBERSUN)
	return access_list

//interdyne
/obj/effect/mapping_helpers/airlock/access/any/syndicate/interdyne/get_access()
	var/list/access_list = ..()
	access_list += list(ACCESS_INTERDYNE)
	return access_list
