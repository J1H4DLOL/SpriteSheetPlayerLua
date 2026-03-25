local player = {}

function player.new(config)
    local self = {}

    -- CONFIG
    self.image = config.image -- getcustomasset("sheet.png")
    self.frameWidth = config.frameWidth
    self.frameHeight = config.frameHeight
    self.columns = config.columns
    self.rows = config.rows
    self.totalFrames = config.totalFrames
    self.fps = config.fps or 24
    self.looped = config.looped ~= false

    -- STATE
    self.currentFrame = 0
    self.playing = false

    -- UI
    local img = Instance.new("ImageLabel")
    img.Size = config.size or UDim2.fromScale(1,1)
    img.BackgroundTransparency = 1
    img.Image = self.image
    img.Parent = config.parent

    self.img = img

    -- INTERNAL UPDATE
    function self:updateFrame()
        local frame = self.currentFrame

        local x = (frame % self.columns) * self.frameWidth
        local y = math.floor(frame / self.columns) * self.frameHeight

        self.img.ImageRectOffset = Vector2.new(x, y)
        self.img.ImageRectSize = Vector2.new(self.frameWidth, self.frameHeight)

        print("[GIF PLAYER] Showing frame:", frame + 1, "/", self.totalFrames)
    end

    -- PLAY
    function self:play()
        if self.playing then
            print("[GIF PLAYER] Already playing!")
            return
        end

        self.playing = true
        print("[GIF PLAYER] Started playing!")

        task.spawn(function()
            while self.playing do
                self:updateFrame()

                self.currentFrame += 1

                if self.currentFrame >= self.totalFrames then
                    if self.looped then
                        self.currentFrame = 0
                        print("[GIF PLAYER] Looping back to start")
                    else
                        self.playing = false
                        print("[GIF PLAYER] Stopped at last frame")
                        break
                    end
                end

                task.wait(1 / self.fps)
            end
        end)
    end

    -- STOP
    function self:stop()
        if not self.playing then
            print("[GIF PLAYER] Already stopped!")
            return
        end
        self.playing = false
        print("[GIF PLAYER] Playback stopped")
    end

    -- RESET
    function self:reset()
        self.currentFrame = 0
        self:updateFrame()
        print("[GIF PLAYER] Reset to first frame")
    end

    return self
end

return player
