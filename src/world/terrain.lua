local Noise = require("src.core.noise")

local Terrain = {}

Terrain.colors = {
    deep_ocean = {0.06, 0.16, 0.30},
    ocean      = {0.12, 0.32, 0.52},
    beach      = {0.85, 0.78, 0.52},
    grassland  = {0.45, 0.65, 0.32},
    forest     = {0.16, 0.38, 0.22},
    mountain   = {0.50, 0.52, 0.54},
    snow       = {0.92, 0.95, 0.98}
}

function Terrain.getBiome(elevation)
    if elevation < 0.30 then
        return "deep_ocean"
    elseif elevation < 0.42 then
        return "ocean"
    elseif elevation < 0.45 then
        return "beach"
    elseif elevation < 0.58 then
        return "grassland"
    elseif elevation < 0.69 then
        return "forest"
    elseif elevation < 0.78 then
        return "mountain"
    else
        return "snow"
    end
end

function Terrain.generate(width, height, seed)
    local map = {}
    local random = love.math.newRandomGenerator(seed)

    local offsetX = random:random(0, 1000)
    local offsetY = random:random(0, 1000)

    local scale = 0.009

    for y = 1, height do
        map[y] = {}

        for x = 1, width do
            local elevation = Noise.fbm(
                x * scale + offsetX,
                y * scale + offsetY,
                6,
                0.5,
                2.0
            )

            map[y][x] = {
                elevation = elevation,
                biome = Terrain.getBiome(elevation)
            }
        end
    end

    return map
end

return Terrain
