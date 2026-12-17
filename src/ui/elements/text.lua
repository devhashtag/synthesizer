local Object = require('oop.object')

local font = love.graphics.newFont(10)
local Text = Object:new()

function Text:draw()
    self.width = nil
    self.padding = 1
    local height = font:getHeight()
    local width = font:getWidth(self.text)

    love.graphics.setColor(1,0,0,1)
    love.graphics.rectangle('line', self.x, self.y, width + 2 * self.padding, height + 2 * self.padding)
    love.graphics.setColor(1,0,0,1)
    love.graphics.draw(love.graphics.newText(font, self.text),
                       self.x + self.padding,
                       self.y + self.padding)
end

return Text
