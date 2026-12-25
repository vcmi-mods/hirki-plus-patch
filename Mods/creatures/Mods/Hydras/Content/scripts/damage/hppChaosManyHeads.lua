local Script = setmetatable({}, {__index = Base})
Script.__index = Script

-- Same percentage as the tooltip in chaosDamageAbility.json.
local PER_EXTRA_TARGET = 15

function Script:getHppChaosManyHeadsFactor(info)
    if info.shooting or info.attacker:getCreature():getJsonKey() ~= "core:chaosHydra" then
        return 0
    end

    -- VCMI 1.8.0 HypotheticBattle allocates new units from this ID.
    -- They have no live CStack for getAttackedUnits. Real clones keep Voracity.
    if info.attacker:unitID() >= 0x00F00000 then
        return 0
    end

    -- The preview can place the Hydra at a different hex than its live stack.
    -- The engine's list may include the current defender. Count it exactly once.
    local targets = info.battle:getAttackedUnits(info.attacker, info.defenderHex, info.attackerHex)
    local seen = { [info.defender:unitID()] = true }
    local extra = 0
    for _, target in ipairs(targets) do
        local id = target:unitID()
        if not seen[id] and target:isAlive() then
            seen[id] = true
            extra = extra + 1
        end
    end
    return (extra * PER_EXTRA_TARGET) / 100
end

Script:addDamageFactor("getHppChaosManyHeadsFactor")
return Script
