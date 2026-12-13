local M = {}

-- Contains the code that can play audio from an audio data structure

local samplerate = 44100
local bitcount = 16
local channelcount = 1
local buffercount = 8
local buffersize = 1024

function M:create(sample)
    self.qsource = love.audio.newQueueableSource(samplerate, bitcount, channelcount, buffercount)
    self.buffers = {}

    for i = 1, buffercount do
        local buffer = love.sound.newSoundData(buffersize, samplerate, bitcount, channelcount)
        table.insert(self.buffers, buffer) 
    end

    self.buffer_index = 0
    self.sample = sample
end

function M:update(dt)
    while self.qsource:getFreeBufferCount() > 0 do
        self.buffer_index = self.buffer_index + 1
        local buffer = self.buffers[self.buffer_index]

        local i = 0
        while i < buffersize do
            buffer:setSample(i, self.sample:sample_output())
            i = i + 1
        end

        self.qsource:queue(buffer)
        self.qsource:play()

        self.buffer_index = self.buffer_index % buffercount
    end
end

return M
