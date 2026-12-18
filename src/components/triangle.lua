local component = require('components.component')
local triangle = component()

function triangle:create()
    -- Setup initial state
    self.counter = 0

    -- Declare dependencies
    self.inputs = {
        'sample_rate',
        'frequency'
    }
end

function triangle:sample(inputs)
    local t = self.counter / inputs.sample_rate
    local phase = t*inputs.frequency%1
    self.counter = self.counter + 1

    if phase < 0.25 then
        return phase / 0.25
    end

    if phase < 0.75 then
        return 1 - (phase-0.25) / 0.25
    end

    if phase < 1 then
        return -1 + (phase-0.75) / 0.25
    end
end

function triangle:draw(width, height)
    local padding = math.floor(0.25*math.min(width,height))

    if padding > 10 then
        padding = 10
    end

    love.graphics.setColor(1,0,1,1)
    love.graphics.rectangle('fill', padding, padding, width-2*padding, height-2*padding)
end

return triangle
