local component = require('components.component')
local constant = component()

function constant:create() 
    self.value = 0
end

function constant:sample(inputs)
    return self.value
end

return constant
