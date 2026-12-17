local component = require('components.component')
local sine = component()

function sine:create()
    -- Setup initial state
    self.counter = 0

    -- Declare dependencies
    self.inputs = {
        'sample_rate',
        'frequency'
    }
end

function sine:sample(inputs)
    local t = self.counter / inputs.sample_rate
    local sample = math.sin(inputs.frequency * 2 * math.pi * t)

    self.counter = self.counter + 1

    return sample
end

function sine:draw(width, height)
    local r = 10
    love.graphics.setColor(0,0,1,1)
    love.graphics.arc('line', 'open', width/2-r, height/2, r, math.pi, 2*math.pi)
    love.graphics.arc('line', 'open', width/2+r, height/2, r, 0, math.pi)
end

return sine
