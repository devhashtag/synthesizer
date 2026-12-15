local constants = {
    border_width = 1,
    bar_height = 10
}


local M = {
    positions = {},
    sizes = {},
    drag = nil,
    focus = nil,
    resize = nil,
    connection_visibility = nil,
    connection_mode = 'focus'
}

function M:use_graph(graph)
    self.graph = graph

    self:initialize_window_state()
end

function M:clear_window_state()
    for k, v in pairs(self.positions) do
        self.positions[k] = nil
    end
end

function M:initialize_window_state()
    self:clear_window_state()

    for comp, _ in pairs(self.graph.components) do
        self.positions[comp] = {x=0, y=0}
        self.sizes[comp] = {w=50, h=50}
    end

    self.connection_visibility = self.graph.components
end

function M:draw_component(comp)
    local comp_x = self.positions[comp].x + constants.border_width
    local comp_y = self.positions[comp].y + constants.border_width + constants.bar_height

    -- draw border
    love.graphics.setColor(1,1,1,1)
    love.graphics.rectangle('fill', self.positions[comp].x,
                                    self.positions[comp].y,
                                    self.sizes[comp].w + 2*constants.border_width,
                                    self.sizes[comp].h + 2*constants.border_width + constants.bar_height)
    love.graphics.setColor(0,0,0,1)
    love.graphics.rectangle('fill', comp_x,
                                    comp_y,
                                    self.sizes[comp].w,
                                    self.sizes[comp].h)
    
    -- draw inner window
    --love.graphics.translate(comp_x, comp_y)

    

    --love.graphics.translate(-comp_x, -comp_y)
end

function M:draw()
    self:draw_connections()

    for comp, _ in pairs(self.graph.components) do
        if comp ~= self.focus then
            self:draw_component(comp)
        end
    end
    
    if self.focus then
        self:draw_component(self.focus)
    end
end

-- Draws the connections between the components
function M:draw_connections() 
    if self.connection_mode == "none" then
        return 
    end

    local to_draw = nil

    if self.connection_mode == "all" then
        to_draw = self.graph.components 
    end

    if self.connection_mode == "focus" and self.focus ~= nil then
        to_draw = {[self.focus] = self.focus}
    end

    if to_draw == nil then
        return
    end

    love.graphics.setColor(1,1,1,1)
    for _, conn in ipairs(self.graph.connections) do
        print('hello')
        -- If the connection has a source or target in the to_draw table
        if to_draw[conn[1]] or to_draw[conn[2]] then
            local pos_a = self.positions[conn[1]]
            local size_a = self.sizes[conn[1]]
            local pos_b = self.positions[conn[2]]
            local size_b = self.sizes[conn[2]]

            local center_a_x = pos_a.x + size_a.w / 2 + constants.border_width
            local center_a_y = pos_a.y + size_a.h / 2 + constants.border_width + constants.bar_height
            local center_b_x = pos_b.x + size_b.w / 2 + constants.border_width
            local center_b_y = pos_b.y + size_b.h / 2 + constants.border_width + constants.bar_height

            love.graphics.line(center_a_x, center_a_y, center_b_x, center_b_y)
        end
    end
end

-- Returns the top-most component that contains x, y,
-- or nil if no such component exists
function M:intersect_component(x, y)
    for comp, _ in pairs(self.graph.components) do

        if x < self.positions[comp].x or y < self.positions[comp].y then
            goto continue
        end


        if x <= (self.positions[comp].x + self.sizes[comp].w + 2*constants.border_width) and
           y <= (self.positions[comp].y + self.sizes[comp].h + 2*constants.border_width + constants.bar_height) then
            return comp
        end

        ::continue::
    end
end

function M:mousepressed(x, y, button, istouch, presses)
    local comp = self:intersect_component(x, y)
    if comp == nil then
        return
    end

    self.focus = comp

    if button == 1 then
        self.drag = comp
    end

    if button == 2 then
        self.resize = comp
    end
end

function M:mousereleased(x, y, button, istouch, presses)
    if button == 1 then
        self.drag = nil
    elseif button == 2 then
        self.resize = nil
    end
end

function M:mousemoved(x, y, dx, dy, istouch)
    if self.drag then
        local pos = self.positions[self.drag]
        pos.x = pos.x + dx
        pos.y = pos.y + dy
    end

    if self.resize then
        local size = self.sizes[self.resize]

        size.w = math.max(0, size.w + dx)
        size.h = math.max(0, size.h + dy)
    end
end

return M

-- TODO: process changes to graph components in the window state
