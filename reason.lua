local S = ...

local simple = {
    fall = function(n) return S("@1 fell from a high place", n) end,
    drown = function(n) return S("@1 drowned", n) end,
    lava = function(n) return S("@1 tried to swim in lava", n) end,
    in_fire = function(n) return S("@1 went up in flames", n) end,
    on_fire = function(n) return S("@1 burned to death", n) end,
    hot_floor = function(n) return S("@1 discovered the floor was lava", n) end,
    in_wall = function(n) return S("@1 suffocated in a wall", n) end,
    starve = function(n) return S("@1 starved to death", n) end,
    cactus = function(n) return S("@1 was pricked to death", n) end,
    sweet_berry = function(n) return S("@1 was poked to death by a berry bush", n) end,
    lightning_bolt = function(n) return S("@1 was struck by lightning", n) end,
    explosion = function(n) return S("@1 blew up", n) end,
    magic = function(n) return S("@1 was killed by magic", n) end,
    wither = function(n) return S("@1 withered away", n) end,
    anvil = function(n) return S("@1 was squashed by an anvil", n) end,
    falling_node = function(n) return S("@1 was squashed by a falling block", n) end,
    out_of_world = function(n) return S("@1 fell out of the world", n) end,
    ["__builtin:kill_command"] = function(n) return S("@1 was killed by a command", n) end,
}

local function object_name(object)
    if not object then return nil end
    if object:is_player() then
        return object:get_player_name()
    end

    local ent = object:get_luaentity()
    if not ent then return nil end
    if ent.nametag and ent.nametag ~= "" then return ent.nametag end
    if ent.description and ent.description ~= "" then return ent.description end

    -- turning "mobs_mc:cave_spider" into "Cave Spider"
    local short = ent.name:match(":(.+)$") or ent.name
    return (short:gsub("_", " "):gsub("(%a)(%w*)", function(a, b)
        return a:upper() .. b
    end))
end

local function death_reason(player_name, reason)
    -- VoxeLibre and Mineclonia placing da reasons in _mcl_reason
    local mcl = reason._mcl_reason
    local kind = mcl and mcl.type or reason.custom_type or reason.type
    local source
    if mcl then
        source = mcl.source or mcl.direct
    else
        source = reason.object
    end

    local killer = object_name(source)
    if killer then
        if kind == "arrow" then
            return S("@1 was shot by @2", player_name, killer)
        elseif kind == "explosion" then
            return S("@1 was blown up by @2", player_name, killer)
        end
        return S("@1 was killed by @2", player_name, killer)
    end

    if kind == "node_damage" or kind == "drown" then
        local node = reason.node
        if node and core.get_item_group(node, "lava") > 0 then
            return simple.lava(player_name)
        elseif kind == "node_damage" and node then
            return S("@1 was killed by @2", player_name,
                ItemStack(node):get_short_description())
        end
    end

    if simple[kind] then
        return simple[kind](player_name)
    end
    return S("@1 died", player_name)
end

return death_reason