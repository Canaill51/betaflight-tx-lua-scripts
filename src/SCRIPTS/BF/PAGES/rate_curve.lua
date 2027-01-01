-- Monochrome radios only: the Touch UI draws its own curves on the Rates page.

local template = assert(loadScript(radio.template))()
local calc = assert(loadScript("rate_calc.lua"))()
local x = template.margin
local lineSpacing = template.lineSpacing
local top = radio.yMinLimit
local bottom = LCD_H - 2
local left = math.floor(LCD_W * 0.45)
local right = LCD_W - 2
local steps = 20

-- MSP_RC_TUNING bytes of the three columns of the Rates page, for each axis
local bytes = { [0] = { 1, 3, 2 }, { 13, 4, 14 }, { 12, 5, 11 } }

local labels = {
    { t = "",     x = x,      y = top + lineSpacing * 1.5 },
    { t = "Max",  x = x,      y = top + lineSpacing * 3 },
    { t = "",     x = x + 26, y = top + lineSpacing * 3 },
    { t = "Half", x = x,      y = top + lineSpacing * 4 },
    { t = "",     x = x + 26, y = top + lineSpacing * 4 },
}

local curves

return {
    read     = 111, -- MSP_RC_TUNING
    title    = "Rate Curve",
    minBytes = 23,
    labels   = labels,
    fields   = {
        -- Selects the axis to draw. Byte 100 is not part of the reply, and nothing is written.
        { x = x, y = top, min = 0, max = 2, vals = { 100 }, table = { [0] = "ROLL", "PITCH", "YAW" } },
    },
    postLoad = function(self)
        local v = self.values
        if #v < self.minBytes then
            return
        end
        local rateType = ({ [0] = "BF", "RF", "KISS", "ACTUAL", "QUICK" })[v[23]]
        if not rateType then
            return
        end
        local scales = assert(loadScript("RATETABLES/"..rateType..".lua"))().fields
        labels[1].t = rateType
        curves = { max = 1 }
        for axis = 0, 2 do
            local b = bytes[axis]
            local curve = {}
            for n = 0, steps do
                curve[n] = calc.degS(rateType, n / steps, v[b[1]] / scales[1].scale, v[b[2]] / scales[4].scale,
                    v[b[3]] / scales[7].scale, calc.limit(v, axis + 1))
                curves.max = math.max(curves.max, curve[n])
            end
            curves[axis] = curve
        end
        v[100] = 0
        self.fields[1].value = 0
    end,
    draw = function(self)
        local curve = curves and curves[self.fields[1].value]
        if not curve then
            return
        end
        labels[3].t = math.floor(curve[steps] + 0.5)
        labels[5].t = math.floor(curve[steps / 2] + 0.5)
        lcd.drawLine(left, top, left, bottom, SOLID, FORCE)
        lcd.drawLine(left, bottom, right, bottom, SOLID, FORCE)
        -- One scale for the three axes, so that they can be compared
        local px, py = left, bottom
        for n = 1, steps do
            local cx = left + math.floor((right - left) * n / steps + 0.5)
            local cy = bottom - math.floor((bottom - top) * curve[n] / curves.max + 0.5)
            lcd.drawLine(px, py, cx, cy, SOLID, FORCE)
            px, py = cx, cy
        end
    end,
}
