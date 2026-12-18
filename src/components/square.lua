local component = require('components.component')
local square = component()

function square:create()
    -- Setup initial state
    self.counter = 0

    -- Declare dependencies
    self.inputs = {
        'sample_rate',
        'frequency'
    }
end

function square:sample(inputs)
    local t = self.counter / inputs.sample_rate
    local sample = 1

    if (t*inputs.frequency)%1 > 0.5 then
        sample = -1
    end

    self.counter = self.counter + 1

    return sample
end

function square:draw(width, height)
    local padding = math.floor(0.25*math.min(width,height))

    love.graphics.setColor(0,1,0,1)
    love.graphics.rectangle('fill', padding, padding, width-2*padding, height-2*padding)
end

return square
