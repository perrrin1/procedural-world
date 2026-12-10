local Noise = {}

function Noise.fbm(x, y, octaves, persistence, lacunarity)
    local total = 0
    local frequency = 1
    local amplitude = 1
    local maxAmplitude = 0

    for i = 1, octaves do
        total = total + love.math.noise(
            x * frequency,
            y * frequency
        ) * amplitude

        maxAmplitude = maxAmplitude + amplitude

        amplitude = amplitude * persistence
        frequency = frequency * lacunarity
    end

    return total / maxAmplitude
end

return Noise
