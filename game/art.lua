-- Toda a arte do jogo é pixel art gerada por código (sprites ASCII + cenário procedural)
local Art = {}

local function rgb(r, g, b) return {r / 255, g / 255, b / 255, 1} end

Art.PAL = {
  k = rgb(22, 16, 30),    -- contorno
  w = rgb(242, 240, 230), W = rgb(190, 196, 214),
  g = rgb(176, 180, 196), G = rgb(102, 104, 124), h = rgb(64, 64, 84),
  d = rgb(48, 46, 62),    -- pelo escuro do gato
  s = rgb(244, 196, 156), S = rgb(198, 138, 108),
  r = rgb(214, 52, 52),   R = rgb(128, 24, 42),
  o = rgb(244, 140, 40),  y = rgb(252, 222, 84), Y = rgb(196, 140, 40),
  b = rgb(72, 122, 222),  B = rgb(38, 58, 132),
  c = rgb(140, 212, 244), C = rgb(70, 150, 200),
  n = rgb(92, 184, 72),   N = rgb(40, 108, 52),
  l = rgb(150, 204, 84),  L = rgb(84, 140, 60), x = rgb(50, 90, 44),
  p = rgb(156, 82, 206),  P = rgb(84, 40, 124),
  m = rgb(146, 94, 52),   M = rgb(92, 56, 36),
  e = rgb(232, 226, 200), E = rgb(166, 156, 134),
  v = rgb(240, 130, 180), t = rgb(60, 150, 110),
  u = rgb(255, 60, 40),   -- olhos brilhantes
}

-- ===================== SPRITES =====================
local S = {}

S.hero = {
"..k.....k.......",
".kdk...kdk......",
".kddkkkddk......",
"kdddddddddk.....",
"kddykddykdk.....",
"kdddwwwdddk.....",
".kdwwvwwdk...c..",
"rrkkkkkkk....c..",
"rRkBbbbbBk...c..",
"rRkbbybbbbk..c..",
"rRkbbybbkwk.kYk.",
"rRkbbybbkwwkkYk.",
".rkBBBBBkkk..k..",
"..kMk.kMk.......",
"..kMk.kMk.......",
"..kk...kk.......",
}
S.hero2 = {
"..k.....k.......",
".kdk...kdk......",
".kddkkkddk......",
"kdddddddddk.....",
"kddykddykdk.....",
"kdddwwwdddk.....",
".kdwwvwwdk...c..",
"rrkkkkkkk....c..",
"rRkBbbbbBk...c..",
"rRkbbybbbbk..c..",
"rRkbbybbkwk.kYk.",
"rRkbbybbkwwkkYk.",
".rkBBBBBkkk..k..",
"..kMk.kMk.......",
".kMk...kMk......",
".kk.....kk......",
}
S.angel = {
"......yyyyy.....",
".....y.....y....",
"......yyyyy.....",
"cc.....k...k....",
"cwc...kwk.kwk...",
"cwwc.kwwwkwwwk..",
".cwwckwwwwwwwk..",
".cwwkwckwwckwk..",
"..cwkwwwwvwwwk..",
"...ckkwwwwwwk...",
"....kwwwwwwwwk.k",
"...kwwwWwwwwwkwk",
"...kwwwwwwwwwwk.",
"....kwk..kwk....",
"....kk....kk....",
}
S.soldier = {
"....kkkk......",
"...kgggGk.....",
"...kgkkkk.....",
"...kgsSsk.....",
"..kkkggkk.....",
".kbBkgggGk..c.",
"kbbbBkgggk..c.",
"kbybBkggsk..c.",
"kbybBkgggk.kYk",
"kbbbBkgggk..k.",
".kbBkGGGGk....",
"..kk.kGkGk....",
".....kGkGk....",
"....kkk.kkk...",
}
S.knight = {
"....kkkkk.....",
"...krgggGk....",
"..krkgggggk...",
"..kk.gkkkkk...",
"....kgggggk...",
".kkkkkgggGk.c.",
"kbbbbkgggggkc.",
"kbyybkgYgggkc.",
"kbyybkgYggkYYk",
"kbbbbkgggggkk.",
".kbbkgGGGGGk..",
"..kk.kGGkGGk..",
"....kGGk.kGGk.",
"....kkk...kkk.",
}
S.archer = {
"....kkk.......",
"...kNnnk......",
"..kNnnnnk.....",
"..kNssyyk..k..",
"..kNsksk..kmk.",
"...ksssk...km.",
"..kNnnnk....m.",
".kNnnnnnkkkkmg",
".ksNnnnkssk.m.",
"..kNnnnk....m.",
"..kNNNNk...km.",
"...kmkmk..kmk.",
"...kmkmk...k..",
"..kkk.kkk.....",
}
S.golem = {
"......kkkkk.......",
".....kgggggk......",
"....kgGcgGcGk.....",
"....kggggggGk.....",
".....kGgGgGk......",
"..kkkkgggggkkkk...",
".kggGkgyyygkGggk..",
".kgGGkgyoygkGGgk..",
".kgGkkgyyygkkGgk..",
".kgGk.kgggk.kGgk..",
".kggk.kGGGk.kggk..",
"..kk.kgGkGgk.kk...",
".....kgGkGgk......",
"....kggk.kggk.....",
"....kkkk.kkkk.....",
}
S.goblin = {
"k..kkkk..k....",
"kk.kllllk.kk..",
".klllllllllk..",
"..kllukluk....",
"..kllllllk..g.",
"...klwlwk..kgk",
"....kkkk...m..",
"...kRRRRk.km..",
"..klRRRRlkm...",
"...kRRRRk.m...",
"...kMMMMk.....",
"...klk.klk....",
"...kk...kk....",
}
S.goblin2 = {
"k..kkkk..k....",
"kk.kllllk.kk..",
".klllllllllk..",
"..kllukluk....",
"..kllllllk..g.",
"...klwlwk..kgk",
"....kkkk...m..",
"...kRRRRk.km..",
"..klRRRRlkm...",
"...kRRRRk.m...",
"...kMMMMk.....",
"..klk..klk....",
"..kk....kk....",
}
S.skeleton = {
"...kkkk.....",
"..keeeek....",
"..keukuk....",
"..keeeek....",
"...kekek....",
"..k.kek.....",
".keeeeeek.g.",
"k.kekek.kgk.",
".k.kek.k.m..",
"...keeek.m..",
"...kekek....",
"...ke.ek....",
"...ke.ek....",
"..kk..kk....",
}
S.skeleton2 = {
"...kkkk.....",
"..keeeek....",
"..keukuk....",
"..keeeek....",
"...kekek....",
"..k.kek.....",
".keeeeeek.g.",
"k.kekek.kgk.",
".k.kek.k.m..",
"...keeek.m..",
"...kekek....",
"..ke...ek...",
"..ke...ek...",
".kk.....kk..",
}
S.bat = {
"k................k",
"kPk....k.k.....kPk",
"kPPk...kpk....kPPk",
".kPPk.kpppk..kPPk.",
".kPpPkpupupkkPpPk.",
"..kPppppppppppPk..",
"...kPpppwpwppPk...",
"....kkPpppppkk....",
"......kPpppk......",
".......kPPk.......",
"........kk........",
}
S.bat2 = {
"..................",
"..........k.k.....",
"......k...kpk.....",
"..kkkkk..kpppk.kkk",
".kPPPPPkkpupupkPPk",
"kPpppppppppppppPPk",
"kPkkPppppwpwppkkPk",
"k...kkPpppppkk..kk",
"......kPpppk......",
".......kPPk.......",
"........kk........",
}
S.imp = {
"..k.....k.....",
".kYk...kYk....",
"..kRkkkRk.....",
"..krrrrrrk....",
".krruruurk....",
".krrrrrrrk..k.",
"..krwwwrk..kok",
"...kkkkk...kok",
"..krRRRrk.kRk.",
".krrRRRrrkRk..",
"..krRRRrkk....",
"...kRkkRk.....",
"..kRk..kRk....",
"..kk....kk....",
}
S.orc = {
"......kkkkk.......",
".....kLlllLk......",
"....kllllllLk.....",
"...kkllulullk.....",
"..klklllllllk..kk.",
"...kllwkkwllk.kggk",
"....kkLLLLkk..kgGk",
"..kkMMMMMMMMkk.mk.",
".kllkMMRRMMkllkmk.",
".kllkMRRRRMkllkmk.",
".kllkMMRRMMkllkm..",
"..kk.kMMMMk.kk.m..",
".....kxxxxk.......",
".....kxkkxk.......",
"....kMMk.kMMk.....",
"....kkkk.kkkk.....",
}
S.crown = {
"k.k.k.k",
"kykykyk",
"kyyuyyk",
"kkkkkkk",
}

-- quadro de retrato (cabeça do gato do jogador)
S.portrait = {
"...k.......k....",
"..kdk.....kdk...",
"..kddk...kddk...",
"..kdddkkkdddk...",
".kddddddddddk...",
"kdddddddddddddk.",
"kddnykddddnykdk.",
"kddnkkddddnkkdk.",
"kddddddwddddddk.",
"kdddddwwwddddk..",
".kddwwwvwwwddk..",
"..kdwwwwwwwdk...",
"...kkwwwwwkk....",
".....kkkkk......",
}

local function makeImage(rows, pal)
  pal = pal or Art.PAL
  local w = 0
  for _, r in ipairs(rows) do w = math.max(w, #r) end
  local id = love.image.newImageData(w, #rows)
  for y, r in ipairs(rows) do
    for x = 1, #r do
      local c = pal[r:sub(x, x)]
      if c then id:setPixel(x - 1, y - 1, c[1], c[2], c[3], c[4] or 1) end
    end
  end
  local img = love.graphics.newImage(id)
  img:setFilter("nearest", "nearest")
  return img
end
Art.makeImage = makeImage

-- ===================== Utilidades de ImageData =====================
local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end
local function mix(a, b, t) return {a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t} end
local BAYER = {{0, 8, 2, 10}, {12, 4, 14, 6}, {3, 11, 1, 9}, {15, 7, 13, 5}}
local function dither(x, y, t) -- true se deve usar a cor seguinte
  return t * 16 > BAYER[y % 4 + 1][x % 4 + 1] + 0.5
end

local function newCanvasData(w, h)
  local id = love.image.newImageData(w, h)
  local P = {}
  function P.set(x, y, c, a)
    x, y = math.floor(x), math.floor(y)
    if x < 0 or y < 0 or x >= w or y >= h then return end
    if a and a < 1 then
      local r, g, b = id:getPixel(x, y)
      id:setPixel(x, y, r + (c[1] - r) * a, g + (c[2] - g) * a, b + (c[3] - b) * a, 1)
    else
      id:setPixel(x, y, c[1], c[2], c[3], 1)
    end
  end
  function P.rect(x, y, rw, rh, c, a)
    for j = y, y + rh - 1 do for i = x, x + rw - 1 do P.set(i, j, c, a) end end
  end
  function P.circle(cx, cy, r, c, a)
    for j = -r, r do for i = -r, r do
      if i * i + j * j <= r * r then P.set(cx + i, cy + j, c, a) end
    end end
  end
  function P.get(x, y) return {id:getPixel(clamp(x, 0, w - 1), clamp(y, 0, h - 1))} end
  return id, P
end

-- paleta do cenário
local C = {
  sky = {rgb(18, 12, 40), rgb(34, 20, 66), rgb(62, 30, 92), rgb(104, 42, 108), rgb(160, 58, 96), rgb(206, 90, 80), rgb(232, 130, 90)},
  moon = rgb(244, 214, 150), moonD = rgb(214, 170, 112), moonL = rgb(255, 238, 190),
  cloud = rgb(70, 34, 88), cloudL = rgb(120, 56, 110),
  mountF = rgb(58, 34, 84), mountN = rgb(42, 26, 64),
  castle = rgb(30, 20, 46), castleL = rgb(48, 34, 70), window = rgb(255, 150, 60),
  stone = rgb(92, 88, 120), stoneL = rgb(128, 124, 156), stoneD = rgb(58, 54, 82), stoneK = rgb(34, 30, 52),
  ground = {rgb(70, 52, 74), rgb(84, 62, 80), rgb(98, 74, 84), rgb(112, 86, 88)},
  groundD = rgb(52, 38, 60), path = rgb(128, 100, 98),
  grass = rgb(54, 92, 64), grassL = rgb(84, 128, 78), grassD = rgb(36, 60, 52),
  rock = rgb(90, 80, 104), rockL = rgb(124, 112, 136), rockD = rgb(54, 46, 68),
}
Art.C = C

-- cenário gerado em meia resolução (desenhado em 2x para pixels "gordos")
function Art.background(W, H, horizon)
  local id, P = newCanvasData(W, H)
  local rnd = love.math.newRandomGenerator(1337)
  -- céu em faixas com dithering
  for y = 0, horizon do
    local t = y / horizon
    local f = t * (#C.sky - 1)
    local i = math.floor(f)
    local fr = f - i
    for x = 0, W - 1 do
      local c = C.sky[i + 1]
      if fr > 0 and C.sky[i + 2] and dither(x, y, fr) then c = C.sky[i + 2] end
      P.set(x, y, c)
    end
  end
  -- estrelas
  for _ = 1, W / 4 do
    local x, y = rnd:random(0, W - 1), rnd:random(0, math.floor(horizon * 0.5))
    P.set(x, y, rgb(230, 220, 255), rnd:random() * 0.7 + 0.3)
  end
  -- lua
  local mx, my, mr = math.floor(W * 0.58), 30, 19
  for j = -mr - 6, mr + 6 do for i = -mr - 6, mr + 6 do
    local d = math.sqrt(i * i + j * j)
    if d <= mr then
      local c = C.moon
      if (i + j) > mr * 0.9 then c = C.moonD elseif (i + j) < -mr * 0.8 then c = C.moonL end
      P.set(mx + i, my + j, c)
    elseif d <= mr + 6 then
      local a = (1 - (d - mr) / 6) * 0.4
      if dither(mx + i, my + j, a * 2) then P.set(mx + i, my + j, C.moonD, 0.4) end
    end
  end end
  for _ = 1, 7 do -- crateras
    local a, r = rnd:random() * 6.28, rnd:random() * mr * 0.7
    P.circle(mx + math.cos(a) * r, my + math.sin(a) * r, rnd:random(1, 3), C.moonD, 0.6)
  end
  -- nuvens
  for _ = 1, 6 do
    local cy = rnd:random(12, horizon - 28)
    local cx = rnd:random(-20, W)
    local len = rnd:random(30, 80)
    for i = 0, len do
      local th = math.floor(1 + 2 * math.sin(i / len * math.pi))
      for j = 0, th do
        P.set(cx + i, cy + j - th / 2, (j == 0) and C.cloudL or C.cloud, 0.85)
      end
    end
  end
  -- montanhas distantes
  for x = 0, W - 1 do
    local h1 = horizon - 14 - love.math.noise(x * 0.024, 3.3) * 26
    for y = math.floor(h1), horizon do P.set(x, y, C.mountF) end
  end
  -- castelo sombrio
  local cx0 = math.floor(W * 0.42)
  local function tower(x, w, top, spire)
    P.rect(x, top, w, horizon - top, C.castle)
    P.rect(x, top, 1, horizon - top, C.castleL)
    for i = 0, w - 1, 2 do P.rect(x + i, top - 2, 1, 2, C.castle) end
    if spire then
      for j = 0, spire do
        local hw = math.floor((w / 2) * (1 - j / spire))
        P.rect(x + w / 2 - hw - 1, top - 2 - j, hw * 2 + 2, 1, C.castle)
      end
    end
    for wy = top + 4, horizon - 8, 7 do
      if rnd:random() < 0.6 then P.rect(x + math.floor(w / 2), wy, 1, 2, C.window) end
    end
  end
  P.rect(cx0, horizon - 26, 86, 26, C.castle)
  for i = 0, 84, 2 do P.rect(cx0 + i, horizon - 28, 1, 2, C.castle) end
  tower(cx0 - 5, 9, horizon - 45, 11)
  tower(cx0 + 15, 7, horizon - 39, 7)
  tower(cx0 + 31, 12, horizon - 59, 17)
  tower(cx0 + 50, 7, horizon - 42, 9)
  tower(cx0 + 64, 10, horizon - 50, 13)
  tower(cx0 + 80, 6, horizon - 35, 6)
  for i = 0, 7 do P.rect(cx0 + 6 + i * 10, horizon - 20 + (i % 2) * 4, 1, 2, C.window) end
  -- ponte em arcos
  local bx = cx0 - 30
  P.rect(bx, horizon - 13, 30, 3, C.castleL)
  for i = 0, 2 do
    for j = 0, 10 do for a = -4, 4 do
      if a * a + (j - 10) ^ 2 > 16 then P.set(bx + 5 + i * 10 + a, horizon - 10 + j, C.castle) end
    end end
  end
  -- montanhas próximas
  for x = 0, W - 1 do
    local h2 = horizon - 3 - love.math.noise(x * 0.04, 9.1) * 12
    for y = math.floor(h2), horizon do P.set(x, y, C.mountN) end
  end
  -- chão
  for y = horizon, H - 1 do
    local t = (y - horizon) / (H - horizon)
    for x = 0, W - 1 do
      local n = love.math.noise(x * 0.1, y * 0.18) * 0.6 + love.math.noise(x * 0.4, y * 0.6) * 0.4
      local f = clamp(t * 2.2 + (n - 0.5) * 1.1, 0, 0.999) * (#C.ground - 1)
      local i = math.floor(f)
      local c = C.ground[i + 1]
      if C.ground[i + 2] and dither(x, y, f - i) then c = C.ground[i + 2] end
      local pc = math.abs((y - horizon) - (H - horizon) * 0.45 - math.sin(x * 0.02) * 6)
      if pc < 7 and n > 0.35 and dither(x, y, 0.5 - pc / 15) then c = C.path end
      P.set(x, y, c)
    end
  end
  P.rect(0, horizon, W, 1, C.groundD)
  -- ruínas (colunas e arco)
  local function column(x, base, h, broken)
    for j = 0, h do
      local y = base - j
      for i = 0, 5 do
        local c = C.stone
        if i < 1 then c = C.stoneL elseif i > 4 then c = C.stoneD end
        if (j % 4 == 0) then c = C.stoneD end
        if broken and j > h - 3 and (i * 7 + j * 3) % 5 < (j - h + 4) then c = nil end
        if c then P.set(x + i, y, c) end
      end
      P.set(x - 1, y, C.stoneK); P.set(x + 6, y, C.stoneK)
    end
    P.rect(x - 2, base - 1, 10, 2, C.stoneD)
    if not broken then P.rect(x - 2, base - h - 2, 10, 2, C.stoneL) end
  end
  column(7, horizon + 9, 46, true)
  column(23, horizon + 8, 35, false)
  column(46, horizon + 7, 35, false)
  for a = 0, 180, 2 do
    local ang = math.rad(a)
    for r = 11, 14 do
      local x = 37.5 + math.cos(ang) * r
      local y = horizon + 8 - 36 - math.sin(ang) * r * 0.9
      P.set(x, y, (r == 11 or r == 14) and C.stoneK or ((a % 20 < 3) and C.stoneD or C.stone))
    end
  end
  column(65, horizon + 3, 20, true)
  column(W - 30, horizon + 2, 28, true)
  -- pedras, ossos e grama
  local function rock(x, y, r)
    for j = -r, math.floor(r / 2) do for i = -r - 1, r + 1 do
      if (i * i) / ((r + 1) * (r + 1)) + (j * j) / (r * r) <= 1 then
        local c = C.rock
        if j < -r * 0.4 then c = C.rockL elseif j > 0 then c = C.rockD end
        P.set(x + i, y + j, c)
      end
    end end
  end
  local function tuft(x, y)
    for i = -2, 2 do
      local hh = rnd:random(1, 3)
      for j = 0, hh do P.set(x + i * (rnd:random() < 0.5 and 1 or 1), y - j, (j == hh) and C.grassL or C.grass) end
    end
    P.set(x, y + 1, C.grassD)
  end
  local function bone(x, y)
    P.rect(x, y, 4, 1, rgb(220, 214, 190)); P.set(x - 1, y - 1, rgb(220, 214, 190)); P.set(x + 4, y + 1, rgb(220, 214, 190))
  end
  local function skull(x, y)
    P.rect(x, y, 3, 2, rgb(220, 214, 190)); P.set(x, y, C.stoneK); P.set(x + 2, y, C.stoneK); P.rect(x, y + 2, 3, 1, rgb(160, 150, 130))
  end
  for _ = 1, W / 9 do tuft(rnd:random(0, W), rnd:random(horizon + 2, H - 2)) end
  for _ = 1, W / 20 do rock(rnd:random(0, W), rnd:random(horizon + 4, H - 1), rnd:random(1, 3)) end
  for _ = 1, W / 40 do bone(rnd:random(0, W), rnd:random(horizon + 6, H - 10)) end
  for _ = 1, W / 70 do skull(rnd:random(0, W), rnd:random(horizon + 6, H - 10)) end
  for x = 0, W - 1, 17 do rock(x + rnd:random(-3, 3), H - 2, rnd:random(4, 7)) end
  -- vinheta com dithering
  for y = 0, H - 1 do for x = 0, W - 1 do
    local dx, dy = (x / W - 0.5) * 2, (y / H - 0.45) * 2
    local v = (dx * dx * 0.5 + dy * dy * 0.4) - 0.35
    if v > 0 and dither(x, y, math.min(v * 1.2, 0.8)) then
      local r, g, b = id:getPixel(x, y)
      id:setPixel(x, y, r * 0.8, g * 0.78, b * 0.85, 1)
    end
  end end
  local img = love.graphics.newImage(id)
  img:setFilter("nearest", "nearest")
  return img
end


-- brilho (luz dinâmica) em pixels, com dithering
function Art.glow(r)
  local s = r * 2
  local id = love.image.newImageData(s, s)
  for y = 0, s - 1 do for x = 0, s - 1 do
    local d = math.sqrt((x - r + 0.5) ^ 2 + (y - r + 0.5) ^ 2) / r
    if d < 1 then
      local a = (1 - d) ^ 1.6
      local q = math.floor(a * 4) / 4
      if dither(x, y, (a * 4) % 1) then q = q + 0.25 end
      id:setPixel(x, y, 1, 1, 1, math.min(q, 1))
    end
  end end
  local img = love.graphics.newImage(id)
  img:setFilter("nearest", "nearest")
  return img
end

function Art.shadow()
  local id = love.image.newImageData(14, 5)
  for y = 0, 4 do for x = 0, 13 do
    if ((x - 6.5) / 7) ^ 2 + ((y - 2) / 2.5) ^ 2 <= 1 then id:setPixel(x, y, 0, 0, 0, 0.45) end
  end end
  local img = love.graphics.newImage(id)
  img:setFilter("nearest", "nearest")
  return img
end

function Art.load()
  local imgs = {}
  for k, v in pairs(S) do imgs[k] = makeImage(v) end
  Art.img = imgs
  Art.glowImg = Art.glow(32)
  Art.shadowImg = Art.shadow()
  return imgs
end

return Art
