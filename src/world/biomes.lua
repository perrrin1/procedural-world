local Biomes = {}

Biomes.colors = {
    deep_ocean      = {0.06, 0.16, 0.30},
    ocean           = {0.12, 0.32, 0.52},
    beach           = {0.85, 0.78, 0.52},

    desert          = {0.87, 0.72, 0.42},
    savanna         = {0.68, 0.69, 0.30},
    tropical_forest = {0.08, 0.35, 0.19},

    grassland       = {0.45, 0.65, 0.32},
    steppe          = {0.65, 0.63, 0.40},
    forest          = {0.16, 0.38, 0.22},

    tundra          = {0.64, 0.72, 0.68},
    taiga           = {0.26, 0.43, 0.39},
    snow            = {0.92, 0.95, 0.98},
    mountain        = {0.50, 0.52, 0.54}
}

function Biomes.classify(elevation, temperature, moisture, seaLevel)
    seaLevel = seaLevel or 0.42

    -- Dynamic ocean and coastline
    if elevation < seaLevel - 0.12 then
        return "deep_ocean"
    elseif elevation < seaLevel then
        return "ocean"
    elseif elevation < seaLevel + 0.03 then
        return "beach"
    end

    -- Mountain regions
    if elevation > 0.78 then
        if temperature < 0.40 then
            return "snow"
        end

        return "mountain"
    end

    -- Cold climates
    if temperature < 0.15 then
        return "snow"
    elseif temperature < 0.30 then
        if moisture < 0.42 then
            return "tundra"
        end

        return "taiga"
    end

    -- Temperate climates
    if temperature < 0.60 then
        if moisture < 0.35 then
            return "steppe"
        elseif moisture < 0.55 then
            return "grassland"
        end

        return "forest"
    end

    -- Tropical climates
    if moisture < 0.35 then
        return "desert"
    elseif moisture < 0.55 then
        return "savanna"
    end

    return "tropical_forest"
end

return Biomes
