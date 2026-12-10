local Terrain = require("src.world.terrain")
local Panel = require("src.ui.panel")

local world
local images = {}
local seed = 2027

local WORLD_WIDTH = 320
local WORLD_HEIGHT = 170

local SCREEN_WIDTH = 1280
local MAP_HEIGHT = 680

local MAP_X = Panel.width
local MAP_WIDTH = SCREEN_WIDTH - MAP_X

local TILE_SIZE = math.min(
    MAP_WIDTH / WORLD_WIDTH,
    MAP_HEIGHT / WORLD_HEIGHT
)

local camera = {
    x = 0,
    y = 0,
    zoom = 1
}

local dragging = false

-- Camera management

local function resetCamera()
    camera.zoom = 1

    camera.x = MAP_X +
        (MAP_WIDTH - WORLD_WIDTH * TILE_SIZE) / 2

    camera.y =
        (MAP_HEIGHT - WORLD_HEIGHT * TILE_SIZE) / 2
end

-- Map layer colors

local function getColor(tile, layer)
    if layer == "elevation" then
        local value = tile.elevation

        return value, value, value

    elseif layer == "temperature" then
        local value = tile.temperature

        return value, 0.25, 1 - value

    elseif layer == "moisture" then
        local value = tile.moisture

        return
            0.75 * (1 - value),
            0.25 + value * 0.40,
            0.20 + value * 0.80
    end

    local color = Terrain.colors[tile.biome]

    return color[1], color[2], color[3]
end

-- Cached map rendering

local function getImage(layer)
    if images[layer] then
        return images[layer]
    end

    local data = love.image.newImageData(
        WORLD_WIDTH,
        WORLD_HEIGHT
    )

    for y = 1, WORLD_HEIGHT do
        for x = 1, WORLD_WIDTH do
            local tile = world[y][x]

            local r, g, b = getColor(tile, layer)

            data:setPixel(
                x - 1,
                y - 1,
                r, g, b, 1
            )
        end
    end

    local image = love.graphics.newImage(data)

    image:setFilter("nearest", "nearest")

    images[layer] = image

    return image
end

-- Procedural world generation

local function generateWorld()
    world = Terrain.generate(
        WORLD_WIDTH,
        WORLD_HEIGHT,
        seed,
        Panel.settings
    )

    images = {}

    getImage(Panel.layer)

    Panel.seedText = tostring(seed)

    resetCamera()
end

-- Interface actions

local function handleAction(action)
    if action == "generate" then
        seed = tonumber(Panel.seedText) or seed

        generateWorld()

    elseif action == "random" then
        seed = love.math.random(1, 99999999)

        generateWorld()

    elseif action == "layer" then
        getImage(Panel.layer)
    end
end

-- Terrain inspection

local function getHoveredTile()
    local mx, my = love.mouse.getPosition()

    if mx < MAP_X or mx >= SCREEN_WIDTH
        or my < 0 or my >= MAP_HEIGHT then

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

-- Application initialization

function love.load()
    love.window.setTitle(
        "Procedural World | v0.4.0"
    )

    love.window.setMode(
        SCREEN_WIDTH,
        720
    )

    love.graphics.setBackgroundColor(
        0.05, 0.07, 0.10
    )

    generateWorld()
end

-- Application rendering

function love.draw()
    love.graphics.setScissor(
        MAP_X,
        0,
        MAP_WIDTH,
        MAP_HEIGHT
    )

    love.graphics.setColor(1, 1, 1)

    local scale = TILE_SIZE * camera.zoom

    love.graphics.draw(
        getImage(Panel.layer),
        camera.x,
        camera.y,
        0,
        scale,
        scale
    )

    local tile, x, y = getHoveredTile()

    if tile then
        love.graphics.setColor(
            1, 1, 1, 0.8
        )

        love.graphics.rectangle(
            "line",
            camera.x + (x - 1) * scale,
            camera.y + (y - 1) * scale,
            scale,
            scale
        )
    end

    love.graphics.setScissor()

    -- Side panel

    Panel.draw(
        tile,
        seed,
        camera.zoom
    )

    -- Bottom status bar

    love.graphics.setColor(
        0.08, 0.11, 0.15
    )

    love.graphics.rectangle(
        "fill",
        MAP_X,
        680,
        MAP_WIDTH,
        40
    )

    love.graphics.setColor(
        0.85, 0.90, 0.95
    )

    love.graphics.print(
        "R: Random | H: Reset | Scroll: Zoom | Right mouse: Pan",
        MAP_X + 12,
        693
    )
end

-- Mouse input

function love.mousepressed(x, y, button)
    if button == 1 then
        if x < MAP_X then
            handleAction(
                Panel.click(x, y)
            )
        else
            Panel.editing = false
        end

    elseif button == 2 then
        dragging =
            x >= MAP_X and y < MAP_HEIGHT
    end
end

function love.mousereleased(x, y, button)
    if button == 1 then
        Panel.release()

    elseif button == 2 then
        dragging = false
    end
end

function love.mousemoved(x, y, dx, dy)
    Panel.drag(x)

    if dragging then
        camera.x = camera.x + dx
        camera.y = camera.y + dy
    end
end

-- Mouse wheel zoom

function love.wheelmoved(x, y)
    local mx, my = love.mouse.getPosition()

    if mx < MAP_X or my >= MAP_HEIGHT then
        return
    end

    local oldZoom = camera.zoom

    camera.zoom = math.max(
        0.5,
        math.min(
            8,
            camera.zoom * 1.2 ^ y
        )
    )

    local ratio = camera.zoom / oldZoom

    camera.x =
        mx - (mx - camera.x) * ratio

    camera.y =
        my - (my - camera.y) * ratio
end

-- Text input

function love.textinput(text)
    Panel.textinput(text)
end

-- Keyboard input

function love.keypressed(key)
    local consumed, action =
        Panel.keypressed(key)

    if consumed then
        handleAction(action)
        return
    end

    if key == "r" then
        handleAction("random")

    elseif key == "h" then
        resetCamera()

    elseif key == "escape" then
        love.event.quit()
    end
end
