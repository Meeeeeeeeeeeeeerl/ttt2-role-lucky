local L = LANG.GetLanguageTableReference("en")

-- GENERAL ROLE LANGUAGE STRINGS

L[LUCKY.name] = "Lucky"
L["info_popup_" .. LUCKY.name] = "You are Lucky! You'll gain brief invincibility instead of dying"
L["target_" .. LUCKY.name] = "Lucky"
L["ttt2_desc_" .. LUCKY.name] = "The Lucky is a lucky innocent that defies death once per round."
L["body_found_" .. LUCKY.abbr] = "They were a Lucky!"
L["search_role_" .. LUCKY.abbr] = "This person was a Lucky!"
L["announce_lucky_moment"] = "Someone got lucky!"

L["label_lucky_invincibility_seconds"] = "Invincibility duration in seconds."
L["label_lucky_speed_boost_during_invincibility"] = "Speed boost in % during invincibility."
L["label_lucky_damage_during_invincibility"] = "Lucky is able to deal damage while invincible."
L["label_lucky_play_sound"] = "Play sound when someone gets lucky"
L["label_lucky_announce_lucky_moment"] = "Announce that someone got lucky."
L["label_lucky_hide_role"] = "Show role as Innocent in the player HUD."