local List = require('util.list')
local Constant = require('components.constant')
local Sine = require('components.sine')

local sine = Sine:new()
local sample_rate = Constant:new()
local freq = Constant:new()

-- Holds the list of connections between components.
-- Each connection is a table { source, target, name}
local connections = {}

local function connect(source, target, name)
    table.insert(connections, {source, target, name})
end

sine:create()
freq:create()
sample_rate:create()

sample_rate.value = 44100
freq.value = 440

connect(freq, sine, 'frequency')
connect(sample_rate, sine, 'sample_rate')
