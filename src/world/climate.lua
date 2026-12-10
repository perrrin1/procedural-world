local Noise = require("src.core.noise")

local Climate = {}

local function clamp(value)
    return math.max(0, math.min(1, value))
end

function Climate.calculate(x, y, height, elevation, offsets)
    local latitude = math.abs(
        ((y - 1) / math.max(1, height - 1)) * 2 - 1
    )

    local baseTemperature = 1 - latitude

    local temperatureNoise = Noise.fbm(
        x * 0.008 + offsets.tempX,
        y * 0.008 + offsets.tempY,
        4, 0.5, 2.0
    )

    local temperature = clamp(
        baseTemperature * 0.65
        + temperatureNoise * 0.35
        - math.max(0, elevation - 0.45) * 0.7
    )

    local moisture = Noise.fbm(
        x * 0.015 + offsets.moistureX,
        y * 0.015 + offsets.moistureY,
        5, 0.5, 2.0
    )

    return temperature, moisture
end

return Climate
