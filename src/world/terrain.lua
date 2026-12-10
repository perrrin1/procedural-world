local Terrain = {}

Terrain.colors = {
    deep_ocean = {0.07, 0.19, 0.35},
    ocean      = {0.12, 0.35, 0.55},
    beach      = {0.85, 0.78, 0.52},
    grassland  = {0.45, 0.65, 0.32},
    forest     = {0.16, 0.38, 0.22},
    mountain   = {0.50, 0.52, 0.54},
    snow       = {0.92, 0.95, 0.98}
}

function Terrain.getBiome(height)
    if height < 0.30 then
        return "deep_ocean"
    elseif height < 0.42 then
        return "ocean"
    elseif height < 0.46 then
        return "beach"
    elseif height < 0.60 then
        return "grassland"
    elseif height < 0.72 then
        return "forest"
    elseif height < 0.83 then
        return "mountain"
    else
        return "snow"
    end
end

function Terrain.generate(width, height, seed)
    local map = {}
    local scale = 0.025

    local random = love.math.newRandomGenerator(seed)
    local offsetX = random:random(0, 10000)
    local offsetY = random:random(0, 10000)

    for y = 1, height do
        map[y] = {}

        for x = 1, width do
            local elevation = love.math.noise(
                x * scale + offsetX,
                y * scale + offsetY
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
