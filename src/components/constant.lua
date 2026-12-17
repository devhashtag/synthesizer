local Text = require('ui.elements.text')
local component = require('components.component')
local constant = component()

function constant:create() 
    self.value = 0
end

function constant:sample(inputs)
    return self.value
end

function constant:draw(width, height)
    local text = Text:new()  
    
    text.x = 2
    text.y = 2
    text.text = 'C ' .. tostring(self.value)
    text:draw()
end

return constant
