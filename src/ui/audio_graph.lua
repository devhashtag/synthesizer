local cmd_line = require('ui.cmdline')
local Constant = require('components.constant')
local Sine = require('components.sine')
local Square = require('components.square')
local Triangle = require('components.triangle')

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

function M:create_environment()
    local env = {print=print}

    function env.add_sine(freq)
        freq = freq or 440

        local sin = Sine:new()
        local f = Constant:new()
        local sample_rate = Constant:new()

        sin:create()
        f:create()
        sample_rate:create()

        f.value = freq
        sample_rate.value = 44100

        self.graph:add_component(sin)
        self.graph:add_component(f)
        self.graph:add_component(sample_rate)
        self.graph:add_connection(f, sin, 'frequency')
        self.graph:add_connection(sample_rate, sin, 'sample_rate')

        for _, comp in  ipairs({f, sample_rate, sin}) do
            self.positions[comp] = {x=0, y=0}
            self.sizes[comp] = {w=50, h=50}
        end
    end

    function env.add_square(freq)
        freq = freq or 440

        local sq = Square:new()
        local f = Constant:new()
        local sample_rate = Constant:new()

        sq:create()
        f:create()
        sample_rate:create()

        f.value = freq
        sample_rate.value = 44100

        self.graph:add_component(sq)
        self.graph:add_component(f)
        self.graph:add_component(sample_rate)
        self.graph:add_connection(f, sq, 'frequency')
        self.graph:add_connection(sample_rate, sq, 'sample_rate')

        for _, comp in  ipairs({f, sample_rate, sq}) do
            self.positions[comp] = {x=0, y=0}
            self.sizes[comp] = {w=50, h=50}
        end
    end

    function env.add_triangle(freq)
        freq = freq or 440

        local tr = Triangle:new()
        local f = Constant:new()
        local sample_rate = Constant:new()

        tr:create()
        f:create()
        sample_rate:create()

        f.value = freq
        sample_rate.value = 44100

        self.graph:add_component(tr)
        self.graph:add_component(f)
        self.graph:add_component(sample_rate)
        self.graph:add_connection(f, tr, 'frequency')
        self.graph:add_connection(sample_rate, tr, 'sample_rate')

        for _, comp in  ipairs({f, sample_rate, tr}) do
            self.positions[comp] = {x=0, y=0}
            self.sizes[comp] = {w=50, h=50}
        end
    end

    function env.set_output()
        if self.focus == nil then
            return
        end

        self.graph:set_output(self.focus)
    end

    return env
end


function M:on_command(command) 
    local ok, err = load(command, 'command', 't', self:create_environment()) 
    if ok == nil then
        print('Error occurred during command loading: ' .. err)
        return
    end
    
    local ok, err = pcall(ok)

    if ok then
        print('Command executed without errors')
    else
        print('Error during command execution: ' .. err)
    end
end

function M:load()
    cmd_line:load()
    cmd_line.command_entered = function(cmd) M:on_command(cmd) end
end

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
    love.graphics.translate(comp_x, comp_y)

    comp:draw(self.sizes[comp].w, self.sizes[comp].h) 

    love.graphics.translate(-comp_x, -comp_y)
end

function M:draw()
    -- Draw connections
    self:draw_connections()

    -- Draw compnents
    for comp, _ in pairs(self.graph.components) do
        if comp ~= self.focus then
            self:draw_component(comp)
        end
    end
    
    -- Draw focus
    if self.focus then
        self:draw_component(self.focus)
    end
    
    -- Draw commandline
    cmd_line:draw()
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
    local intersect = nil

    for comp, _ in pairs(self.graph.components) do

        if x < self.positions[comp].x or y < self.positions[comp].y then
            goto continue
        end


        if x <= (self.positions[comp].x + self.sizes[comp].w + 2*constants.border_width) and
           y <= (self.positions[comp].y + self.sizes[comp].h + 2*constants.border_width + constants.bar_height) then
            intersect = comp
        end

        ::continue::
    end

    return intersect
end

function M:textinput(t)
    cmd_line:textinput(t)
end

function M:keypressed(key, scancode, isrepeat)
    if cmd_line:keypressed(key, scancode, isrepeat) then
        return true
    end

    if key == 'm' then
        local step = {
            focus= "all",
            all="none",
            none="focus"
        }

        self.connection_mode = step[self.connection_mode]

        return true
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
