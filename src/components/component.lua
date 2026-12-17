local mt = {}

-- Sample rate actually comes from a component as of now
mt.sample_rate = 44100
mt.__index = mt

-- This is so that components can be instantiated
function mt:new()
    local o = {}
    setmetatable(o, self)
    return o
end

function mt:draw(width, height) end

-- Create a new component
local function component() 
    local o = {}
    o.__index = o
    setmetatable(o, mt)
    return o
end


return component
