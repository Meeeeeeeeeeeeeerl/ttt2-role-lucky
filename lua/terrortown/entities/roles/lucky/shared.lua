if SERVER then
    AddCSLuaFile()
	resource.AddFile("materials/vgui/ttt/dynamic/roles/icon_lucky.vmt")
	util.PrecacheSound("ttt2/bonk.wav")
end

function ROLE:PreInitialize()
    self.color = Color(95, 186, 65)
    self.abbr  = "lucky"

    self.defaultTeam = TEAM_INNOCENT
	self.surviveBonus               = 0
	self.scoreKillsMultiplier       = 1
	self.scoreTeamKillsMultiplier   = -8
	self.unknownTeam                = true
	self.passive = true

    	self.conVarData = {
		pct = 0.17,
		maximum = 1,
		minPlayers = 6,
		credits = 1,
		togglable = true,
		random = 30,
	}
end

function ROLE:Initialize()
	roles.SetBaseRole(self, ROLE_INNOCENT)
end

local lucky_activated = {}
local used_luck = {}
local timer_prefix = "LUCKY_TIMER_"

local function index_of(array, value)
    for i, v in ipairs(array) do
        if v == value then
            return i
        end
    end
    return nil
end

local function has_value (tab, val)
    for _, value in ipairs(tab) do
        if value == val then
            return true
        end
    end
    return false
end

hook.Add("TTTPlayerSpeedModifier", "LuckySpeedboost", function(player, _, _, speedMultiplierModifier)
	if not IsValid(player) then return end
	if has_value(lucky_activated, player) then
		speedMultiplierModifier[1] = speedMultiplierModifier[1] * ((100 + GetConVar("ttt2_lucky_speed_boost_during_invincibility"):GetInt()) / 100)
	end
end)

if SERVER then
	hook.Add("EntityTakeDamage", "LuckyInvincibility", function(target, dmginfo)
		if not IsValid(target) or not target:IsPlayer() or target:GetSubRole() ~= ROLE_LUCKY or has_value(used_luck, target) then return end

		local isActivated = has_value(lucky_activated, target)
		local incomingDamage = dmginfo:GetDamage()

		-- If invincibility is already active, block all damage
		if isActivated then
			dmginfo:SetDamage(0)
			return
		end

		-- Check for lethal damage to trigger lucky effect
		if incomingDamage < target:Health() then return end

		-- Activate lucky invincibility
		target:SetHealth(1)
		dmginfo:SetDamage(0)

		table.insert(lucky_activated, target)

		-- Notifications
		if GetConVar("ttt2_lucky_play_sound"):GetBool() then
			target:EmitSound("ttt2/bonk.wav")
		end
		if GetConVar("ttt2_lucky_announce_lucky_moment"):GetBool() then
			LANG.MsgAll("announce_lucky_moment", nil, MSG_MSTACK_PLAIN)
		end

		-- One timer per player
		local timerID = timer_prefix .. target:SteamID64()

		timer.Remove(timerID)
		timer.Create(timerID, GetConVar("ttt2_lucky_invincibility_seconds"):GetInt(), 1, function()
			if not IsValid(target) then return end

			local idx = index_of(lucky_activated, target)
			if idx then
				table.remove(lucky_activated, idx)
			end

			table.insert(used_luck, target)
		end)
	end)

		-- Change how the role is displayed
	hook.Add("TTT2SpecialRoleSyncing", "TTT2LuckyDisplayRole", function(player, table)
		if GetConVar("ttt2_lucky_hide_role"):GetBool() and not has_value(lucky_activated, player) and not has_value(used_luck, player) then
			for lucky in pairs(table) do
				if lucky:GetSubRole() == ROLE_LUCKY and player == lucky then
					-- Display the Lucky as Innocent to themselves
					table[lucky] = {ROLE_INNOCENT, TEAM_INNOCENT}
				end
			end
		end
	end)

	hook.Add("EntityTakeDamage", "LuckyNoDamageDealingWhileInvincible", function(target, dmginfo)
		if GetConVar("ttt2_lucky_damage_during_invincibility"):GetBool() or not IsValid(target) or not target:IsPlayer() or not has_value(lucky_activated, dmginfo:GetAttacker()) then return end
		dmginfo:SetDamage(0)
	end)

	hook.Add("TTTBeginRound", "LuckyCleanupRoundStart", function()
		lucky_activated = {}
		used_luck = {}
	end)

	hook.Add("PlayerDisconnected", "LuckyDisconnect", function(player)
        if not IsValid(player) then return end
        timer.Remove(timer_prefix .. player:SteamID64())
    end)
end

if CLIENT then
	function ROLE:AddToSettingsMenu(parent)
		local form = vgui.CreateTTT2Form(parent, "header_roles_additional")

		form:MakeSlider({
			serverConvar = "ttt2_lucky_invincibility_seconds",
			label = "label_lucky_invincibility_seconds",
			min = 0,
			max = 10,
			decimal = 0
		})

		form:MakeSlider({
			serverConvar = "ttt2_lucky_speed_boost_during_invincibility",
			label = "label_lucky_speed_boost_during_invincibility",
			min = 0,
			max = 100,
			decimal = 0
		})

		form:MakeCheckBox({
			serverConvar = "ttt2_lucky_damage_during_invincibility",
			label = "label_lucky_damage_during_invincibility"
		})

		form:MakeCheckBox({
			serverConvar = "ttt2_lucky_play_sound",
			label = "label_lucky_play_sound"
		})

		form:MakeCheckBox({
			serverConvar = "ttt2_lucky_announce_lucky_moment",
			label = "label_lucky_announce_lucky_moment"
		})

		form:MakeCheckBox({
			serverConvar = "ttt2_lucky_hide_role",
			label = "label_lucky_hide_role"
		})
	end
end