local utf8 = require("utf8")
local M = { }

function M:load()
    self.font = love.graphics.newFont("assets/UbuntuMono-R.ttf", 15)
    self.is_typing = false
    self.value = ""
    self.padding = 5
    self.command_entered = function() end
end

function M:draw()
    if not self.is_typing then
        return
    end

    local height = self.font:getHeight()
    local width = self.font:getWidth(':' .. self.value)

    love.graphics.setColor(1,1,1,1) 
    love.graphics.rectangle('fill', 0, love.graphics.getHeight() - height - 2*self.padding, love.graphics.getWidth(), height + 2*self.padding) 
    love.graphics.setColor(0,0,0,1) 
    love.graphics.rectangle('fill', 1, love.graphics.getHeight() - height - 2*self.padding + 1, love.graphics.getWidth()-2, height + 2*self.padding - 2)
    love.graphics.setColor(1,1,1,1) 
    love.graphics.draw(love.graphics.newText(self.font, ":" .. self.value), self.padding, love.graphics.getHeight() - height - self.padding)
end

function M:textinput(t)
    if not self.is_typing and t == ":" then
        self.is_typing = true
        self.value = ""
        return
    end

    if self.is_typing then
        self.value = self.value .. t
    end
end

function M:keypressed(key, scancode, isrepeat)
    if key == "backspace" then
        if #self.value == 0 then
            return
        end

        local offset = utf8.offset(self.value, -1) 

        self.value = string.sub(self.value, 1, offset - 1)
    end

    if key == "escape" then
        self.is_typing = false
        self.value = ""
    end

    if key == "return" then
        self.command_entered(self.value)
        self.is_typing = false
        self.value = ""
    end

    return self.is_typing
end

return M
