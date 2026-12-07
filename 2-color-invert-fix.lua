-- KOReader user patch: in night mode, show highlights as BLACK text with the highlight color as the background.

local Blitbuffer = require("ffi/blitbuffer")
local ReaderView = require("apps/reader/modules/readerview")
local Screen = require("device").screen

local ReaderView_drawHighlightRect = ReaderView.drawHighlightRect

ReaderView.drawHighlightRect = function(self, bb, _x, _y, rect, drawer, color, draw_note_mark)
    if Screen.night_mode and drawer == "lighten" and color and not Blitbuffer.isColor8(color) then
        local c = color:getColorRGB32()
        local hr, hg, hb = 255 - c.r, 255 - c.g, 255 - c.b -- inverted highlight color

        local x0 = math.max(0, math.floor(_x + rect.x))
        local y0 = math.max(0, math.floor(_y + rect.y))
        local x1 = math.min(bb:getWidth(), math.ceil(_x + rect.x + rect.w)) - 1
        local y1 = math.min(bb:getHeight(), math.ceil(_y + rect.y + rect.h)) - 1

        for py = y0, y1 do
            for px = x0, x1 do
                local lum = bb:getPixel(px, py):getColor8().a -- 0 = black text, 255 = white page
                local t = 1 - lum / 255                       -- 1 = text, 0 = background
                bb:setPixel(px, py, Blitbuffer.ColorRGB32(
                    math.floor(hr + (255 - hr) * t + 0.5),
                    math.floor(hg + (255 - hg) * t + 0.5),
                    math.floor(hb + (255 - hb) * t + 0.5),
                    0xFF))
            end
        end

        return ReaderView_drawHighlightRect(self, bb, _x, _y, rect, "none", color, draw_note_mark)
    end

    return ReaderView_drawHighlightRect(self, bb, _x, _y, rect, drawer, color, draw_note_mark)
end
