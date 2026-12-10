local Panel = {
    width = 260,
    seedText = "2027",
    editing = false,
    layer = "biome"
}

local layers = {
    {"Biomes", "biome"},
    {"Elevation", "elevation"},
    {"Temperature", "temperature"},
    {"Moisture", "moisture"}
}

local function button(label, y, active)
    if active then
        love.graphics.setColor(0.20, 0.43, 0.32)
    else
        love.graphics.setColor(0.16, 0.20, 0.26)
    end

    love.graphics.rectangle("fill", 16, y, 228, 32, 5)

    love.graphics.setColor(0.92, 0.95, 0.98)
    love.graphics.printf(label, 16, y + 9, 228, "center")
end

function Panel.draw(tile, seed, zoom)
    love.graphics.setColor(0.08, 0.11, 0.15)
    love.graphics.rectangle("fill", 0, 0, Panel.width, 720)

    love.graphics.setColor(0.52, 0.82, 0.64)
    love.graphics.print("PROCEDURAL WORLD", 16, 20)

    love.graphics.setColor(0.50, 0.58, 0.68)
    love.graphics.print("World Generator / v0.3.0", 16, 42)

    love.graphics.print("WORLD SEED", 16, 80)

    love.graphics.setColor(0.04, 0.06, 0.09)
    love.graphics.rectangle("fill", 16, 100, 228, 34, 5)

    if Panel.editing then
        love.graphics.setColor(0.52, 0.82, 0.64)
        love.graphics.rectangle("line", 16, 100, 228, 34, 5)
    end

    love.graphics.setColor(1, 1, 1)

    local cursor = Panel.editing and "|" or ""
    love.graphics.print(Panel.seedText .. cursor, 26, 110)

    button("Generate world", 146, true)
    button("Random seed", 186, false)

    love.graphics.setColor(0.50, 0.58, 0.68)
    love.graphics.print("MAP LAYERS", 16, 244)

    for i, layer in ipairs(layers) do
        button(
            layer[1],
            264 + (i - 1) * 38,
            Panel.layer == layer[2]
        )
    end

    love.graphics.setColor(0.50, 0.58, 0.68)
    love.graphics.print("TERRAIN INSPECTOR", 16, 440)

    if tile then
        love.graphics.setColor(0.52, 0.82, 0.64)
        love.graphics.print(
            tile.biome:gsub("_", " "),
            16, 468
        )

        love.graphics.setColor(0.92, 0.95, 0.98)

        love.graphics.print(
            string.format("Elevation: %.3f", tile.elevation),
            16, 500
        )

        love.graphics.print(
            string.format("Temperature: %.3f", tile.temperature),
            16, 524
        )

        love.graphics.print(
            string.format("Moisture: %.3f", tile.moisture),
            16, 548
        )
    else
        love.graphics.print("Hover over the map", 16, 468)
    end

    love.graphics.setColor(0.50, 0.58, 0.68)
    love.graphics.print("ENGINE STATUS", 16, 600)

    love.graphics.setColor(0.52, 0.82, 0.64)
    love.graphics.print("FPS: " .. love.timer.getFPS(), 16, 626)
    love.graphics.print("Tiles: 54,400", 16, 648)
    love.graphics.print("Active seed: " .. seed, 16, 670)
    love.graphics.print(string.format("Zoom: %.1fx", zoom), 16, 692)
end

function Panel.click(x, y)
    Panel.editing = false

    if x < 16 or x > 244 then
        return
    end

    if y >= 100 and y <= 134 then
        Panel.editing = true

    elseif y >= 146 and y <= 178 then
        return "generate"

    elseif y >= 186 and y <= 218 then
        return "random"
    end

    for i, layer in ipairs(layers) do
        local top = 264 + (i - 1) * 38

        if y >= top and y <= top + 32 then
            Panel.layer = layer[2]
            return "layer"
        end
    end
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
