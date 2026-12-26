-- name: Luz Dinamica
-- id: luz_dinamica
-- version: 1.0.0
-- permissions: commands

local lastX, lastY, lastZ = nil, nil, nil

-- Itens que emitem luz e seus respectivos níveis (1 a 15)
local lightItems = {
    ["minecraft:torch"] = 14,
    ["minecraft:soul_torch"] = 10,
    ["minecraft:redstone_torch"] = 7,
    ["minecraft:lantern"] = 15,
    ["minecraft:soul_lantern"] = 10,
    ["minecraft:glowstone"] = 15,
    ["minecraft:glowstone_dust"] = 10,
    ["minecraft:sea_lantern"] = 15,
    ["minecraft:shroomlight"] = 15,
    ["minecraft:jack_o_lantern"] = 15,
    ["minecraft:lava_bucket"] = 15,
    ["minecraft:blaze_rod"] = 12,
    ["minecraft:campfire"] = 15,
    ["minecraft:soul_campfire"] = 10,
    ["minecraft:glow_berries"] = 10
}

local function removeOldLight()
    if lastX ~= nil then
        -- Só remove se o bloco antigo ainda for o bloco de luz invisível
        if world.block(lastX, lastY, lastZ) == "minecraft:light" then
            commands.run(string.format("setblock %d %d %d minecraft:air", lastX, lastY, lastZ))
        end
        lastX, lastY, lastZ = nil, nil, nil
    end
end

local function getHeldLightLevel()
    local main = player.heldItem()
    local off = player.offhandItem()
    local lvl = 0

    if main and main.id and lightItems[main.id] then
        lvl = math.max(lvl, lightItems[main.id])
    end
    if off and off.id and lightItems[off.id] then
        lvl = math.max(lvl, lightItems[off.id])
    end

    return lvl
end

on("tick", function()
    if not world.exists() or not player.exists() then
        lastX, lastY, lastZ = nil, nil, nil
        return
    end

    local lightLevel = getHeldLightLevel()

    if lightLevel > 0 then
        local px, py, pz = player.blockPos()
        -- Posiciona a luz na altura da cabeça/tronco (py + 1)
        local targetY = py + 1

        if px ~= lastX or targetY ~= lastY or pz ~= lastZ then
            removeOldLight()

            -- Só coloca a luz se o espaço estiver vazio (ar)
            if world.block(px, targetY, pz) == "minecraft:air" then
                commands.run(string.format("setblock %d %d %d minecraft:light[level=%d]", px, targetY, pz, lightLevel))
                lastX, lastY, lastZ = px, targetY, pz
            end
        end
    else
        removeOldLight()
    end
end)
