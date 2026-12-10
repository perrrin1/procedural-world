local Noise = require("src.core.noise")
local Climate = require("src.world.climate")
local Biomes = require("src.world.biomes")

local Terrain = {}

Terrain.colors = Biomes.colors

local function clamp(value)
    return math.max(0, math.min(1, value))
end

function Terrain.generate(width, height, seed, settings)
    settings = settings or {}

    local map = {}
    local random = love.math.newRandomGenerator(seed)

    local scale = settings.scale or 0.009
    local octaves = settings.octaves or 6
    local seaLevel = settings.seaLevel or 0.42
    local temperatureBias = settings.temperature or 0
    local moistureBias = settings.moisture or 0

    local offsets = {
        elevationX = random:random(0, 1000),
        elevationY = random:random(0, 1000),
        tempX = random:random(0, 1000),
        tempY = random:random(0, 1000),
        moistureX = random:random(0, 1000),
        moistureY = random:random(0, 1000)
    }

    for y = 1, height do
        map[y] = {}

        for x = 1, width do
            local elevation = Noise.fbm(
                x * scale + offsets.elevationX,
                y * scale + offsets.elevationY,
                octaves, 0.5, 2.0
            )

            local temperature, moisture =
                Climate.calculate(
                    x, y, height,
                    elevation, offsets
                )

            temperature = clamp(
                temperature + temperatureBias
            )

            moisture = clamp(
                moisture + moistureBias
            )

            local biome = Biomes.classify(
                elevation,
                temperature,
                moisture,
                seaLevel
            )

            map[y][x] = {
                elevation = elevation,
                temperature = temperature,
                moisture = moisture,
                biome = biome
            }
        end
    end

    return map
end

return Terrain
