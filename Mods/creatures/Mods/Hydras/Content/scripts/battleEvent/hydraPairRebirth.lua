local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

function Script:onDeath(server, battle, unit, other, payload)
    if unit:isAlive() or unit:isClone() or unit:isTemporary() then return end
    -- HotA limits its REBIRTH_SPENT blocker to the native Phoenix script.
    if unit:hasBonuses({type = "HOTA_RING_OF_OBLIVION"}) then return end
    local initial = unit:getBaseAmount()
    if initial < 1 then return end
    if unit:hasBonuses({type = "REBIRTH_SPENT"}) then return end

    local creature = LIBRARY:getCreatureByName("core:chaosHydra")
    if not creature then error("HPP Hydras: missing core:chaosHydra") end
    local position, side = unit:getPosition(), unit:getSide()
    if not battle:isAccessibleForNewUnit(position, creature, side) then
        return
    end

    -- Only the unpaired Hydra rolls. Full pairs never consume RNG.
    local count = math.floor(initial / 2)
    local roll
    if initial % 2 == 1 then
        roll = server:rngInt(1, 100)
        if roll <= 20 then count = count + 1 end
    end

    -- A failed attempt also consumes the roll if the corpse is resurrected.
    server:addUnitBonus(battle, unit, {
        type = "REBIRTH_SPENT", val = 1,
        duration = ENUM.BonusDuration.oneBattle,
        sourceType = ENUM.BonusSource.creatureAbility,
        sourceID = unit:getCreature():getJsonKey()
    }, false)
    if count == 0 then return end

    -- The client expects an animation even for audio-only playback. Use one invisible frame.
    server:showBattleAnimation(battle, {{unit = unit}}, "HPPHYBLK", "HPPHYREI", 0.0)

    local result = server:addUnit(battle, {
        count = count, type = creature, side = side,
        position = position, summoned = false
    })
    if not result then error("HPP Hydras: addUnit failed") end

    -- Only a successful transformation consumes the original corpse.
    server:removeUnit(battle, unit)

    -- A new stack has its own turn. Skip only the remainder of this round.
    server:addUnitBonus(battle, result, {
        type = "NOT_ACTIVE", val = 1,
        duration = ENUM.BonusDuration.nTurns, turns = 1,
        sourceType = ENUM.BonusSource.creatureAbility,
        sourceID = result:getCreature():getJsonKey()
    }, false)
    server:refreshBattleUnits(battle)

    -- Polish uses a distinct plural for 2-4, 22-24, etc., except 12-14.
    if count == 1 then
        server:appendLog(battle, {append = {"hpp.hydras.log.one"}})
    else
        local last, pair = count % 10, count % 100
        local few = last >= 2 and last <= 4 and (pair < 12 or pair > 14)
        server:appendLog(battle, {
            append = {few and "hpp.hydras.log.few" or "hpp.hydras.log.many"},
            replaceNumbers = {count}
        })
    end
end

return Script
