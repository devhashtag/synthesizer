local window = require('ui.window')

local component = window:new()

function component:create(graph) 
    -- The audio graph state
    self.graph = graph
    
    -- The positions and sizes of each component
    self.component_state = {}
end

function component:update(dt)
    for _, comp in pairs(self.graph.components) do
    end
end

function component:draw()
    -- 
end

function component:resize(w, h) end

return component
