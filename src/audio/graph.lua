local List = require('util.list')

local M = {
    components={},
    connections={},
    output=nil
}

function M:add_component(component)
    self.components[component] = component
end

function M:remove_component(component)
    self.components[component] = nil
end

function M:add_connection(source, target, name)
    table.insert(self.connections, {source, target, name})
end

function M:remove_connection(source, target, name)
    for k, v in ipairs(self.connections) do
        if v[1] == source and v[2] == target and v[3] == name then
            table.remove(k)
            return true
        end
    end

    return false
end

function M:set_output(component)
    self.output = component
end

function M:sample_component(component)
    local inputs = List.filter(self.connections, function(connection)
        return connection[2] == component
    end)

    local input = {}

    for conn in inputs do
        local source = conn[1]
        local name = conn[3]

        input[name] = self:sample_component(source)
    end

    return component:sample(input)
end

function M:sample_output()
    if self.output == nil then
        return 0
    else
        return self:sample_component(self.output)
    end
end

return M
