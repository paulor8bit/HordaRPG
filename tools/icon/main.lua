-- Gera o ícone do app (pixel art) em vários tamanhos
package.path = "../../game/?.lua;" .. package.path  -- rode a partir de tools/icon
local Art = require("art")
function love.load()
  Art.load()
  local base = love.graphics.newCanvas(48, 48)
  base:setFilter("nearest", "nearest")
  local lg = love.graphics
  lg.setCanvas(base)
  local sky = {{0.07,0.05,0.16},{0.14,0.08,0.26},{0.25,0.12,0.36},{0.45,0.18,0.38},{0.75,0.3,0.32}}
  for y = 0, 47 do
    local f = y / 48 * (#sky - 1); local i = math.floor(f)
    for x = 0, 47 do
      local c = sky[i + 1]
      if sky[i + 2] and (f - i) > 0.5 and (x + y) % 2 == 0 then c = sky[i + 2] end
      lg.setColor(c); lg.points(x + 0.5, y + 0.5)
    end
  end
  lg.setColor(0.96, 0.84, 0.59); lg.circle("fill", 34, 13, 8)
  lg.setColor(0.84, 0.67, 0.44); lg.circle("fill", 36, 15, 3)
  lg.setColor(0.18, 0.12, 0.26); lg.rectangle("fill", 0, 38, 48, 10)
  lg.setColor(1, 1, 1)
  lg.draw(Art.img.portrait, 8, 10, 0, 2, 2)
  lg.setColor(0.83, 0.62, 0.24); lg.rectangle("line", 0.5, 0.5, 47, 47)
  lg.setColor(1, 0.87, 0.4); lg.rectangle("line", 1.5, 1.5, 45, 45)
  lg.setCanvas()
  local id = base:newImageData()
  for _, s in ipairs({{"mdpi", 48}, {"hdpi", 72}, {"xhdpi", 96}, {"xxhdpi", 144}, {"xxxhdpi", 192}}) do
    local out = love.image.newImageData(s[2], s[2])
    out:mapPixel(function(x, y) return id:getPixel(math.floor(x * 48 / s[2]), math.floor(y * 48 / s[2])) end)
    out:encode("png", "icon-" .. s[1] .. ".png")
  end
  love.event.quit()
end
