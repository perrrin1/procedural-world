local function defaults()
    return {
        seaLevel = 0.42,
        temperature = 0,
        moisture = 0,
        scale = 0.009,
        octaves = 6
    }
end

local Panel = {
    width = 260,
    seedText = "2027",
    editing = false,
    layer = "biome",
    settings = defaults(),
    dragging = nil
}

local sliders = {
    {
        name = "Ocean Level",
        key = "seaLevel",
        min = 0.20, max = 0.70, step = 0.01
    },
    {
        name = "Temperature Bias",
        key = "temperature",
        min = -0.25, max = 0.25, step = 0.01
    },
    {
        name = "Moisture Bias",
        key = "moisture",
        min = -0.25, max = 0.25, step = 0.01
    },
    {
        name = "Terrain Scale",
        key = "scale",
        min = 0.004, max = 0.020, step = 0.001
    },
    {
        name = "Noise Octaves",
        key = "octaves",
        min = 1, max = 8, step = 1
    }
}

local layers = {
    {"Biomes", "biome"},
    {"Elevation", "elevation"},
    {"Temperature", "temperature"},
    {"Moisture", "moisture"}
}

local function text(value, x, y)
    love.graphics.setColor(0.92, 0.95, 0.98)
    love.graphics.print(value, x, y)
end

local function heading(value, y)
    love.graphics.setColor(0.50, 0.58, 0.68)
    love.graphics.print(value, 16, y)
end

local function button(label, x, y, width, active)
    if active then
        love.graphics.setColor(0.20, 0.43, 0.32)
    else
        love.graphics.setColor(0.16, 0.20, 0.26)
    end

    love.graphics.rectangle(
        "fill", x, y, width, 30, 5
    )

    love.graphics.setColor(0.92, 0.95, 0.98)
    love.graphics.printf(
        label, x, y + 8, width, "center"
    )
end

local function sliderValue(slider)
    local value = Panel.settings[slider.key]

    if slider.key == "octaves" then
        return string.format("%d", value)
    elseif slider.key == "scale" then
        return string.format("%.3f", value)
    end

    return string.format("%.0f%%", value * 100)
end

local function drawSlider(slider, y)
    local value = Panel.settings[slider.key]

    local ratio =
        (value - slider.min) /
        (slider.max - slider.min)

    text(slider.name, 16, y)

    love.graphics.setColor(0.52, 0.82, 0.64)
    love.graphics.printf(
        sliderValue(slider),
        150, y, 94, "right"
    )

    love.graphics.setColor(0.20, 0.25, 0.31)
    love.graphics.rectangle(
        "fill", 16, y + 22, 228, 5, 3
    )

    love.graphics.setColor(0.35, 0.68, 0.48)
    love.graphics.rectangle(
        "fill", 16, y + 22, 228 * ratio, 5, 3
    )

    love.graphics.setColor(0.70, 0.92, 0.78)
    love.graphics.circle(
        "fill", 16 + 228 * ratio, y + 24.5, 5
    )
end

local function setSlider(index, x)
    local slider = sliders[index]

    local ratio = math.max(
        0, math.min(1, (x - 16) / 228)
    )

    local value = slider.min +
        ratio * (slider.max - slider.min)

    value = slider.min + math.floor(
        (value - slider.min) / slider.step + 0.5
    ) * slider.step

    Panel.settings[slider.key] = math.max(
        slider.min, math.min(slider.max, value)
    )
end

function Panel.draw(tile, seed, zoom)
    love.graphics.setColor(0.08, 0.11, 0.15)
    love.graphics.rectangle("fill", 0, 0, 260, 720)

    love.graphics.setColor(0.52, 0.82, 0.64)
    love.graphics.print("PROCEDURAL WORLD", 16, 14)

    heading("WORLD SEED", 44)

    love.graphics.setColor(0.04, 0.06, 0.09)
    love.graphics.rectangle("fill", 16, 64, 228, 32, 5)

    if Panel.editing then
        love.graphics.setColor(0.52, 0.82, 0.64)
        love.graphics.rectangle(
            "line", 16, 64, 228, 32, 5
        )
    end

    local cursor = Panel.editing and "|" or ""
    text(Panel.seedText .. cursor, 26, 72)

    button("Generate", 16, 108, 142, true)
    button("Random", 166, 108, 78, false)

    heading("WORLD CONFIGURATION", 152)

    for i, slider in ipairs(sliders) do
        drawSlider(slider, 174 + (i - 1) * 38)
    end

    button("Reset defaults", 16, 366, 228, false)

    heading("MAP LAYERS", 410)

    for i, layer in ipairs(layers) do
        local x = 16 + ((i - 1) % 2) * 116
        local y = 432 + math.floor((i - 1) / 2) * 34

        button(
            layer[1], x, y, 112,
            Panel.layer == layer[2]
        )
    end

    heading("TERRAIN INSPECTOR", 512)

    if tile then
        love.graphics.setColor(0.52, 0.82, 0.64)
        love.graphics.print(
            tile.biome:gsub("_", " "), 16, 536
        )

        text(string.format(
            "Elevation: %.3f", tile.elevation
        ), 16, 558)

        text(string.format(
            "Temperature: %.3f", tile.temperature
        ), 16, 580)

        text(string.format(
            "Moisture: %.3f", tile.moisture
        ), 16, 602)
    else
        text("Hover over the map", 16, 536)
    end

    heading("ENGINE STATUS", 634)

    text("FPS: " .. love.timer.getFPS(), 16, 656)
    text("Active seed: " .. seed, 16, 678)
    text(string.format("Zoom: %.1fx", zoom), 16, 700)
end

function Panel.click(x, y)
    Panel.editing = false

    if x < 16 or x > 244 then
        return
    end

    if y >= 64 and y <= 96 then
        Panel.editing = true

    elseif y >= 108 and y <= 138 then
        if x <= 158 then
            return "generate"
        elseif x >= 166 then
            return "random"
        end
    end

    for i = 1, #sliders do
        local top = 174 + (i - 1) * 38

        if y >= top + 12 and y <= top + 34 then
            Panel.dragging = i
            setSlider(i, x)
            return
        end
    end

    if y >= 366 and y <= 396 then
        Panel.settings = defaults()
        return
    end

    for i, layer in ipairs(layers) do
        local bx = 16 + ((i - 1) % 2) * 116
        local by = 432 + math.floor((i - 1) / 2) * 34

        if x >= bx and x <= bx + 112
            and y >= by and y <= by + 30 then

            Panel.layer = layer[2]
            return "layer"
        end
    end
end

function Panel.drag(x)
    if Panel.dragging then
        setSlider(Panel.dragging, x)
    end
end

function Panel.release()
    Panel.dragging = nil
end

function Panel.textinput(text)
    if Panel.editing then
        local digits = text:gsub("%D", "")

        Panel.seedText =
            (Panel.seedText .. digits):sub(1, 8)
    end
end

function Panel.keypressed(key)
    if not Panel.editing then
        return false
    end

    if key == "backspace" then
        Panel.seedText = Panel.seedText:sub(1, -2)

    elseif key == "return" or key == "kpenter" then
        Panel.editing = false
        return true, "generate"

    elseif key == "escape" then
        Panel.editing = false
    end

    return true
end

return Panel
