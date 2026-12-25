local Base = require("battleEvent/battleEvent")
local Script = setmetatable({}, {__index = Base})
Script.__index = Script

-- Report the resolved hits only. The damage calculator applies the bonus.
local PER_EXTRA_TARGET = 15

function Script:onAfterAttack(server, battle, unit, other, payload)
    if payload.ranged then return end
    local amounts, seen = {}, {}
    for _, target in ipairs(payload.targets or {}) do
        local id = target.unit and target.unit:unitID()
        if not id or not seen[id] then
            if id then seen[id] = true end
            amounts[#amounts + 1] = tostring(target.damage)
        end
    end
    if #amounts < 2 then return end
    server:appendLog(battle, {
        append = {"hpp.hydras.log.voracity"},
        replaceNumbers = {(#amounts - 1) * PER_EXTRA_TARGET},
        steps = {{token = "%s", raw = table.concat(amounts, ", ")}}
    })
end

return Script
