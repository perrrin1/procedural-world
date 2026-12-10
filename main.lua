local Terrain = require("src.world.terrain")

local world
local worldImage
local seed = 2027

local TILE_SIZE = 4
local WORLD_WIDTH = 320
local WORLD_HEIGHT = 170

local SCREEN_WIDTH = 1280
local MAP_HEIGHT = 680

local camera = {
    x = 0,
    y = 0,
    zoom = 1
}

local function generateWorld()
    world = Terrain.generate(
        WORLD_WIDTH,
        WORLD_HEIGHT,
        seed
    )

    local imageData = love.image.newImageData(
        WORLD_WIDTH,
        WORLD_HEIGHT
    )

    for y = 1, WORLD_HEIGHT do
        for x = 1, WORLD_WIDTH do
            local tile = world[y][x]
            local color = Terrain.colors[tile.biome]

            imageData:setPixel(
                x - 1,
                y - 1,
                color[1],
                color[2],
                color[3],
                1
            )
        end
    end

    worldImage = love.graphics.newImage(imageData)
    worldImage:setFilter("nearest", "nearest")
end

local function getHoveredTile()
    local mx, my = love.mouse.getPosition()

    if my >= MAP_HEIGHT then
        return nil
    end

    local scale = TILE_SIZE * camera.zoom

    local x = math.floor(
        (mx - camera.x) / scale
    ) + 1

    local y = math.floor(
        (my - camera.y) / scale
    ) + 1

    if x >= 1 and x <= WORLD_WIDTH
        and y >= 1 and y <= WORLD_HEIGHT then
        return world[y][x], x, y
    end

    return nil
end

function love.load()
    love.window.setTitle("Procedural World | v0.2.0")
    love.window.setMode(1280, 720)
    love.graphics.setBackgroundColor(0.05, 0.07, 0.10)

    generateWorld()
end

function love.draw()
    love.graphics.setScissor(
        0, 0, SCREEN_WIDTH, MAP_HEIGHT
    )

    love.graphics.setColor(1, 1, 1)

    local scale = TILE_SIZE * camera.zoom

    love.graphics.draw(
        worldImage,
        camera.x,
        camera.y,
        0,
        scale,
        scale
    )

    local tile, x, y = getHoveredTile()

    if tile then
        love.graphics.setColor(1, 1, 1, 0.8)

        love.graphics.rectangle(
            "line",
            camera.x + (x - 1) * scale,
            camera.y + (y - 1) * scale,
            scale,
            scale
        )
    end

    love.graphics.setScissor()

    love.graphics.setColor(0.05, 0.07, 0.10)
    love.graphics.rectangle("fill", 0, 680, 1280, 40)

    love.graphics.setColor(1, 1, 1)

    love.graphics.print(
        "Seed: " .. seed ..
        " | Zoom: " .. string.format("%.1fx", camera.zoom),
        12, 684
    )

    love.graphics.print(
        "R: Regenerate | Right mouse: Pan | Scroll: Zoom | H: Reset",
        480, 684
    )

    if tile then
        local info = string.format(
            "Tile: %d, %d | Biome: %s | Elevation: %.2f | Temperature: %.2f | Moisture: %.2f",
            x,
            y,
            tile.biome,
            tile.elevation,
            tile.temperature,
            tile.moisture
        )

        love.graphics.setColor(0.5, 0.8, 0.6)
        love.graphics.print(info, 12, 702)
    end
end

function love.wheelmoved(x, y)
    local mx, my = love.mouse.getPosition()

    if my >= MAP_HEIGHT then
        return
    end

    local oldZoom = camera.zoom

    camera.zoom = math.max(
        0.5,
        math.min(8, camera.zoom * 1.2 ^ y)
    )

    local ratio = camera.zoom / oldZoom

    camera.x = mx - (mx - camera.x) * ratio
    camera.y = my - (my - camera.y) * ratio
end

function love.mousemoved(x, y, dx, dy)
    if love.mouse.isDown(2) then
        camera.x = camera.x + dx
        camera.y = camera.y + dy
    end
end

function love.keypressed(key)
    if key == "r" then
        seed = love.math.random(1, 99999999)
        generateWorld()

    elseif key == "h" then
        camera.x = 0
        camera.y = 0
        camera.zoom = 1

    elseif key == "escape" then
        love.event.quit()
    end
end
