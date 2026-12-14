hardcore_mode = {
    players_died = {}
}
local modname = core.get_current_modname()
local modpath = core.get_modpath(modname)
local S = core.get_translator(modname)

dofile(modpath .. "/api.lua")
local death_reason = loadfile(modpath .. "/reason.lua")(S)

local function kick(ip)
    local reason = hardcore_mode.died(ip)
    if not reason then return nil end

    -- backwards compitability
    local message = reason.message or reason.type
    local kicked = "\n\n" .. S("@1 died in hardcore mode!", S("You")) .. "\n\n\n" .. message .. "\n\n\n"
    if core.is_singleplayer() then
        kicked = kicked .. S("You can only delete this world.")
    else
        kicked = kicked .. S("You have been banned forever.")
    end

    if reason.lang and reason.lang ~= "" then
        kicked = core.get_translated_string(reason.lang, kicked)
    end
    return kicked
end

-- this is required because of the mods overwriting hearts textures/hudbars. not good!
if core.get_modpath("hudbars") or core.get_modpath("vl_hudbars") then
    core.register_on_mods_loaded(function()
        local file = io.open(core.get_modpath("hardcore_mode") .. "/textures/heart_mcl.png", "rb")
        local heart = file:read("*all")
        file:close()

        file = io.open(core.get_modpath("hardcore_mode") .. "/textures/heart_mcl_absorb.png", "rb")
        local absorb_heart = file:read("*all")
        file:close()

        file = io.open(core.get_modpath("hardcore_mode") .. "/textures/heart_mcl_poison.png", "rb")
        local poison_heart = file:read("*all")
        file:close()

        core.dynamic_add_media({
            filename = "heart.png",
            filedata = heart
        }, nil)

        core.dynamic_add_media({
            filename = "hudbars_icon_health.png",
            filedata = heart
        }, nil)

        core.dynamic_add_media({
            filename = "mcl_potions_icon_absorb.png",
            filedata = absorb_heart
        }, nil)

        core.dynamic_add_media({
            filename = "hbhunger_icon_health_poison.png",
            filedata = poison_heart
        }, nil)
    end)
end

core.register_on_prejoinplayer(function(_, ip)
    local kicked = kick(ip)
    if kicked then return kicked end
end)

core.register_on_dieplayer(function(player, reason)
    local name = player:get_player_name()
    local ip = core.get_player_ip(name)
    local info = core.get_player_information(name)
    local message = death_reason(name, reason)

    hardcore_mode.add(ip, {
        type = reason.type,
        message = message,
        lang = info and info.lang_code
    })

    local kicked = kick(ip)
    if kicked then
        core.kick_player(name, kicked)
    end
    if not core.is_singleplayer() then
        core.chat_send_all(S("@1 died in hardcore mode!", name))
        if not core.get_modpath("mcl_core") then
            core.chat_send_all(message)
        end
    end
end)