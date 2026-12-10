local Terrain = require("src.world.terrain")

local world
local seed = 2027

local TILE_SIZE = 4
local WORLD_WIDTH = 320
local WORLD_HEIGHT = 170

function love.load()
    love.window.setTitle("Procedural World | v0.1.0")
    love.window.setMode(1280, 720)
    love.graphics.setBackgroundColor(0.05, 0.07, 0.10)

    world = Terrain.generate(
        WORLD_WIDTH,
        WORLD_HEIGHT,
        seed
    )
end

function love.draw()
    for y = 1, WORLD_HEIGHT do
        for x = 1, WORLD_WIDTH do
            local tile = world[y][x]
            local color = Terrain.colors[tile.biome]

            love.graphics.setColor(color)

            love.graphics.rectangle(
                "fill",
                (x - 1) * TILE_SIZE,
                (y - 1) * TILE_SIZE,
                TILE_SIZE,
                TILE_SIZE
            )
        end
    end

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Seed: " .. seed, 15, 690)
    love.graphics.print("R - Generate new world", 200, 690)
end

function love.keypressed(key)
    if key == "r" then
        seed = love.math.random(1, 99999999)

        world = Terrain.generate(
            WORLD_WIDTH,
            WORLD_HEIGHT,
            seed
        )
    elseif key == "escape" then
        love.event.quit()
    end
end
