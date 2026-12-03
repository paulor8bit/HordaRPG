-- HORDA RPG — batalha roguelike de cartas contra hordas (LÖVE 11.5)
local Font = require("font")
local Art = require("art")
local D = require("data")
local Sfx = require("sfx")

local H = 360
local W = 640
local HORIZON = 150
local GTOP, GBOT = 178, 262
local CW, CH = 76, 92
local MAX_ALLIES = 16

local canvas, scale, ox, oy
local font, bgImg, flashShader
local cardArt, icons = {}, {}
local G
local TEST = os.getenv("HORDA_TEST")

local floor, min, max, sqrt, random = math.floor, math.min, math.max, math.sqrt, love.math.random
local function clamp(v, a, b) return v < a and a or (v > b and b or v) end
local function dist(a, b, c, d) local dx, dy = c - a, d - b; return sqrt(dx * dx + dy * dy) end
local function rnd(a, b) return a + random() * (b - a) end

local COL = {
  white = {1, 1, 1}, yellow = {1, 0.87, 0.33}, red = {0.95, 0.25, 0.25}, green = {0.4, 0.9, 0.4},
  cyan = {0.55, 0.85, 1}, gray = {0.65, 0.65, 0.75}, dark = {0.12, 0.09, 0.12}, orange = {1, 0.6, 0.2},
  ink = {0.16, 0.11, 0.12}, purple = {0.75, 0.5, 1},
}

-- ============================================================
-- Texto
-- ============================================================
local function txt(s, x, y, col, align, w, sc, outline)
  sc = sc or 1
  local lg = love.graphics
  if outline ~= false then
    lg.setColor(0.05, 0.03, 0.08, 1)
    if outline == "full" then
      for _, o in ipairs({{-1, 0}, {1, 0}, {0, -1}, {0, 1}, {1, 1}}) do
        if align then lg.printf(s, x + o[1] * sc, y + o[2] * sc, w / sc, align, 0, sc, sc)
        else lg.print(s, x + o[1] * sc, y + o[2] * sc, 0, sc, sc) end
      end
    else
      if align then lg.printf(s, x + sc, y + sc, w / sc, align, 0, sc, sc)
      else lg.print(s, x + sc, y + sc, 0, sc, sc) end
    end
  end
  local c = col or COL.white
  lg.setColor(c[1], c[2], c[3], c[4] or 1)
  if align then lg.printf(s, x, y, w / sc, align, 0, sc, sc) else lg.print(s, x, y, 0, sc, sc) end
end

-- ============================================================
-- Ícones e arte das cartas
-- ============================================================
local ICONS = {
  gem = {"...k...", "..kck..", ".kcwck.", "kcccbbk", ".kbbBk.", "..kBk..", "...k..."},
  gemOff = {"...k...", "..khk..", ".khGhk.", "khhhhhk", ".khhhk.", "..khk..", "...k..."},
  gear = {"....kk....", ".k.kggk.k.", "kgkggggkgk", ".kggkkggk.", "kggk..kggk",
    "kggk..kggk", ".kggkkggk.", "kgkggggkgk", ".k.kggk.k.", "....kk...."},
  nova = {".....k......", "..k..c..k...", "...kcwck....", ".k.cwwwc.k..", "kccwwywwcck.",
    ".k.cwwwc.k..", "...kcwck....", "..k..c..k...", ".....k......"},
  fury = {"........kk", ".......kgk", "......kgk.", ".....kgk..", "k...kgk...", "kk.kgk....",
    ".kkgk.....", "..kYk.....", ".kYkk.....", "kYk.kk....", "kk........"},
  sword = {"..........kk", ".........kwk", "........kwgk", ".......kwgk.", "......kwgk..",
    ".....kwgk...", "kk..kwgk....", "kYkkwgk.....", ".kYYgk......", "..kYYk......", ".kYkkYk.....", "kMk..kk.....", "kk.........."},
  totem = {"..kkkk..", ".kpppPk.", ".kpcpck.", ".kppppk.", "..kPPk..", ".kmyymk.",
    ".kmyymk.", ".kmmmmk.", "..kMMk..", ".kMMMMk.", "kkkkkkkk"},
  banner = {"k.........", "kkkkkkkkk.", "krrrrrrrk.", "kryyyyrk..", "krryyrrk..", "krrryrrrk.",
    "krrrrrrk..", "krrrrrrrk.", "kkkkkkkk..", "k.........", "k.........", "k.........", "kk........"},
  brazier = {"k.......k", "kMMMMMMMk", ".kMYMYMk.", "..kMMMk..", "...kmk...", "...kmk...", "..kmmmk..", ".kkkkkkk."},
}

local function bands(x, y, w, h, colors)
  local lg = love.graphics
  local n = #colors
  for j = 0, h - 1 do
    local f = j / h * (n - 1)
    local i = floor(f)
    local c = colors[i + 1]
    for k = 0, w - 1, 1 do
      local cc = c
      if colors[i + 2] and ((k + j) % 2 == 0) and (f - i) > 0.5 then cc = colors[i + 2] end
      lg.setColor(cc)
      lg.points(x + k + 0.5, y + j + 0.5)
    end
  end
end

local function hex(s) return {tonumber(s:sub(1, 2), 16) / 255, tonumber(s:sub(3, 4), 16) / 255, tonumber(s:sub(5, 6), 16) / 255} end

local function makeCardArt(card)
  local w, h = CW - 8, 30
  local cv = love.graphics.newCanvas(w, h)
  cv:setFilter("nearest", "nearest")
  local lg = love.graphics
  lg.setCanvas(cv)
  lg.clear(0, 0, 0, 1)
  local id = card.id
  local function sprite(name, x, y, s)
    local img = Art.img[name]
    lg.setColor(1, 1, 1)
    lg.draw(img, floor(x - img:getWidth() * s / 2), floor(y - img:getHeight() * s), 0, s, s)
  end
  local function rays(cx, cy, col, n)
    lg.setColor(col)
    for i = 0, n - 1 do
      local a = i / n * math.pi * 2
      lg.line(cx, cy, cx + math.cos(a) * 60, cy + math.sin(a) * 60)
    end
  end
  lg.setLineStyle("rough")
  if card.unit then
    bands(0, 0, w, h - 8, {hex("6a8cd8"), hex("8fb0e8"), hex("c4d6f0")})
    bands(0, h - 8, w, 8, {hex("5aa050"), hex("3e7a40")})
    lg.setColor(hex("f8f8ff")); lg.rectangle("fill", 8, 4, 12, 3); lg.rectangle("fill", 44, 7, 14, 3)
    local s = (id == "golem") and 1.8 or 2
    if id == "anjo" then
      bands(0, 0, w, h, {hex("f8e8b0"), hex("e8c8f0"), hex("b8c8f0")})
      rays(w / 2, 10, {1, 1, 0.9, 0.5}, 16)
    end
    sprite(card.unit.img, w / 2, h - 1, s)
  elseif id == "raio" then
    bands(0, 0, w, h, {hex("ff9a30"), hex("ffd060"), hex("ffb040"), hex("d86020")})
    rays(w / 2, h / 2, {1, 1, 0.8, 0.8}, 24)
    lg.setColor(1, 1, 0.85); lg.circle("fill", w / 2, h / 2, 9)
    lg.setColor(1, 1, 1); lg.circle("fill", w / 2, h / 2, 5)
  elseif id == "fogo" then
    bands(0, 0, w, h, {hex("2a0e2a"), hex("5a1a30"), hex("8a2a20")})
    for i = 0, 14 do
      lg.setColor(1, 0.4 + i * 0.03, 0.1, 0.8)
      lg.circle("fill", 14 + i * 2.2, 22 - i * 0.9, 2 + i * 0.4)
    end
    lg.setColor(1, 0.85, 0.3); lg.circle("fill", 46, 9, 7)
    lg.setColor(1, 1, 0.8); lg.circle("fill", 47, 8, 3)
  elseif id == "exercito" then
    bands(0, 0, w, h - 8, {hex("8090b8"), hex("a8b4d0")})
    bands(0, h - 8, w, 8, {hex("6a7a5a"), hex("50603e")})
    for i = 0, 4 do sprite("soldier", 8 + i * 13, h - 1 - (i % 2) * 3, 1) end
  elseif id == "tempestade" then
    bands(0, 0, w, h, {hex("10183a"), hex("283a6a"), hex("3a4a7a")})
    lg.setColor(hex("4a4a6a")); lg.rectangle("fill", 0, 0, w, 6); lg.circle("fill", 12, 5, 6); lg.circle("fill", 40, 4, 7)
    lg.setColor(1, 1, 0.6)
    lg.line(30, 6, 26, 14, 33, 15, 27, 29)
    lg.line(50, 6, 47, 12, 52, 13, 48, 22)
  elseif id == "cura" then
    bands(0, 0, w, h, {hex("e8fff0"), hex("90e0a0"), hex("40a060")})
    rays(w / 2, h / 2, {1, 1, 1, 0.6}, 12)
    lg.setColor(1, 1, 1); lg.rectangle("fill", w / 2 - 3, 6, 6, 18); lg.rectangle("fill", w / 2 - 9, 12, 18, 6)
    lg.setColor(0.3, 0.8, 0.4); lg.rectangle("fill", w / 2 - 2, 7, 4, 16); lg.rectangle("fill", w / 2 - 8, 13, 16, 4)
  elseif id == "planicie" then
    bands(0, 0, w, 16, {hex("5a98e0"), hex("9cc8f0")})
    lg.setColor(1, 1, 1); lg.rectangle("fill", 10, 4, 14, 3); lg.rectangle("fill", 14, 2, 6, 2); lg.rectangle("fill", 44, 6, 12, 2)
    lg.setColor(hex("6aa858")); lg.rectangle("fill", 0, 14, w, 16)
    lg.setColor(hex("4a8840")); lg.ellipse("fill", 16, 17, 24, 5); lg.ellipse("fill", 52, 16, 20, 4)
    lg.setColor(hex("c8c060")); lg.rectangle("fill", 0, 22, w, 2); lg.setColor(hex("8ab858")); lg.rectangle("fill", 0, 26, w, 4)
  elseif id == "montanha" then
    bands(0, 0, w, h, {hex("e88a50"), hex("f0b070"), hex("f0d090")})
    lg.setColor(hex("6a5a78")); lg.polygon("fill", 0, 30, 22, 6, 44, 30); lg.polygon("fill", 26, 30, 48, 4, 68, 30)
    lg.setColor(hex("f0f0ff")); lg.polygon("fill", 18, 11, 22, 6, 26, 11); lg.polygon("fill", 44, 9, 48, 4, 52, 9)
    lg.setColor(hex("4a3e58")); lg.rectangle("fill", 0, 27, w, 3)
  else
    bands(0, 0, w, h, {hex("2a1a40"), hex("4a2a60"), hex("2a1a40")})
    rays(w / 2, h / 2, {0.8, 0.6, 1, 0.35}, 14)
    local ic = (id == "espada") and icons.sword or (id == "totem") and icons.totem or icons.banner
    lg.setColor(1, 1, 1)
    lg.draw(ic, floor(w / 2 - ic:getWidth()), floor(h / 2 - ic:getHeight()), 0, 2, 2)
  end
  lg.setCanvas()
  return cv
end

-- ============================================================
-- Layout
-- ============================================================
local function resize()
  local sw, sh = love.graphics.getDimensions()
  scale = sh / H
  W = floor(sw / scale)
  if W < 580 then W = 580; scale = sw / W end
  if W > 960 then W = 960; scale = min(sw / W, sh / H) end
  ox = floor((sw - W * scale) / 2)
  oy = floor((sh - H * scale) / 2)
  canvas = love.graphics.newCanvas(W, H)
  canvas:setFilter("nearest", "nearest")
  bgImg = Art.background(math.ceil(W / 2), H / 2, HORIZON / 2)
end

local function cardRect(i)
  local total = 5 * CW + 4 * 5
  local x0 = floor(W / 2 - total / 2) + 6
  local x = x0 + (i - 1) * (CW + 5)
  local y = H - CH - 2
  if G and G.selected == i then y = y - 14 end
  return x, y, CW, CH
end
local function abilRect(i) return 6 + (i - 1) * 38, H - 52, 34, 34 end
local function gearRect() return W - 34, 4, 30, 30 end
local function inRect(px, py, x, y, w, h) return px >= x and py >= y and px < x + w and py < y + h end

-- ============================================================
-- Estado do jogo
-- ============================================================
local function shuffle(t)
  for i = #t, 2, -1 do local j = random(i); t[i], t[j] = t[j], t[i] end
end

local function floatText(x, y, s, col, big)
  table.insert(G.texts, {x = x, y = y, s = s, col = col or COL.white, life = big and 1.6 or 0.9, max = big and 1.6 or 0.9, big = big})
end

local function burst(x, y, n, col, spd, life, grav, size)
  for _ = 1, n do
    local a = rnd(0, math.pi * 2)
    local s = rnd(spd * 0.3, spd)
    table.insert(G.parts, {x = x, y = y, vx = math.cos(a) * s, vy = math.sin(a) * s - spd * 0.3,
      life = rnd(life * 0.5, life), max = life, col = col, grav = grav or 120, size = size or 1})
  end
end

local function drawCard()
  if #G.deck == 0 then
    if #G.discard == 0 then return nil end
    G.deck, G.discard = G.discard, {}
    shuffle(G.deck)
    floatText(W - 40, H - 70, "EMBARALHOU!", COL.cyan)
  end
  return D.cards[table.remove(G.deck)]
end

local function newUnit(side, def, x, y)
  return {side = side, x = x, y = y, hp = def.hp, maxhp = def.hp, atk = def.atk or def.dmg, spd = def.spd,
    img = def.img, img2 = def.img2, scale = def.scale or 1, fly = def.fly, ranged = def.ranged,
    lifelink = def.lifelink, reach = def.reach or 10, cd = rnd(0, 0.6), anim = rnd(0, 2), flash = 0,
    boss = def.boss, name = def.name, crown = def.crown, tint = def.tint, kbx = 0, kby = 0, moving = false,
    token = def.token, ox = rnd(30, 110), oy = rnd(-40, 40)}
end

local startWave

local function newGame()
  G = {
    hero = {side = "hero", x = 90, y = 222, hp = 20, maxhp = 20, dmg = 2, shotT = 0.5, flash = 0, anim = 0,
      scale = 1, img = "hero", img2 = "hero2", fury = 0, moving = false},
    allies = {}, enemies = {}, projs = {}, parts = {}, fx = {}, texts = {}, timers = {},
    mana = 3, maxMana = 3, manaT = 0, manaRate = 2.6,
    deck = {}, discard = {}, hand = {}, selected = nil,
    wave = 0, kills = 0, state = "battle", shake = 0, time = 0, allyBuff = 0, artifacts = {},
    abil = {{name = "NOVA", icon = "nova", cd = 0, max = 9}, {name = "FÚRIA", icon = "fury", cd = 0, max = 16}},
    paused = false, moveTouch = nil, braziers = {{34, 188}, {124, 180}}, bannerT = 0, banner = "", bannerCol = COL.yellow, overT = 0,
  }
  for _, id in ipairs(D.startDeck) do G.deck[#G.deck + 1] = id end
  shuffle(G.deck)
  for i = 1, 5 do G.hand[i] = {card = drawCard(), cd = 0} end
  startWave(1)
end

local function banner(s, col, t)
  G.banner, G.bannerCol, G.bannerT = s, col or COL.yellow, t or 2.2
end

startWave = function(w)
  G.wave = w
  G.spawnList = D.waveSpec(w)
  G.spawnTotal = #G.spawnList
  G.spawnT = 2.0
  G.bossDef = D.bosses[(w - 1) % #D.bosses + 1]
  G.bossAt = floor(#G.spawnList * 0.45)
  G.bossSpawned = false
  G.state = "battle"
  banner("ONDA " .. w, COL.yellow, 2.2)
  Sfx.play("wave")
end

local function remaining()
  return #G.spawnList + #G.enemies + (G.bossSpawned and 0 or 1)
end

-- ============================================================
-- Combate
-- ============================================================
local function damage(t, amount, src)
  if t.hp <= 0 then return end
  t.hp = t.hp - amount
  t.flash = 0.12
  if t.side == "hero" then
    G.shake = max(G.shake, 3)
    floatText(t.x, t.y - 40, "-" .. amount, COL.red)
    Sfx.play("hurt")
    if t.hp <= 0 then
      t.hp = 0
      G.state = "over"; G.overT = 0
      burst(t.x, t.y - 8, 40, {0.9, 0.3, 0.3}, 90, 1.0)
      Sfx.play("boom")
    end
  else
    if amount >= 3 or t.boss then floatText(t.x + rnd(-4, 4), t.y - 34 * t.scale - (t.fly and 28 or 0), tostring(amount), t.side == "enemy" and COL.white or COL.red) end
    Sfx.play("hit")
  end
  if src and src.lifelink and G.hero.hp > 0 then
    local h = G.hero
    local before = h.hp
    h.hp = min(h.maxhp, h.hp + amount)
    if h.hp > before then floatText(h.x, h.y - 44, "+" .. (h.hp - before), COL.green) end
  end
end

local function explode(x, y, r, dmg, col)
  for _, e in ipairs(G.enemies) do
    local d = dist(x, y, e.x, e.y)
    if d < r + 12 * e.scale then
      damage(e, dmg)
      if not e.boss and d > 0.1 then
        e.kbx = e.kbx + (e.x - x) / d * 140
        e.kby = e.kby + (e.y - y) / d * 60
      end
    end
  end
  table.insert(G.fx, {kind = "ring", x = x, y = y, r = 2, maxr = r, life = 0.35, max = 0.35, col = col})
  table.insert(G.fx, {kind = "light", x = x, y = y, r = r * 2.2, life = 0.4, max = 0.4, col = col})
  burst(x, y, 40, col, 140, 0.7, 60, 2)
  burst(x, y, 20, {1, 1, 0.8}, 90, 0.4, 0, 1)
  G.shake = max(G.shake, 5)
  Sfx.play("boom")
end

local function lightning(x, y)
  local pts = {}
  local sx = x + rnd(-30, 30)
  local n = 9
  for i = 0, n do
    local t = i / n
    pts[#pts + 1] = sx + (x - sx) * t + (i > 0 and i < n and rnd(-7, 7) or 0)
    pts[#pts + 1] = 0 + (y - 0) * t
  end
  table.insert(G.fx, {kind = "bolt", pts = pts, life = 0.3, max = 0.3})
  table.insert(G.fx, {kind = "light", x = x, y = y, r = 70, life = 0.3, max = 0.3, col = {0.6, 0.7, 1}})
  burst(x, y, 14, {0.8, 0.9, 1}, 90, 0.4)
end

local function bestTarget(radius)
  local best, bestN = nil, -1
  for _, e in ipairs(G.enemies) do
    local n = 0
    for _, o in ipairs(G.enemies) do if dist(e.x, e.y, o.x, o.y) < radius then n = n + 1 end end
    n = n + (e.boss and 3 or 0) - e.x / 400
    if n > bestN then best, bestN = e, n end
  end
  return best
end

local function summon(def, x, y)
  if #G.allies >= MAX_ALLIES then return false end
  local u = newUnit("ally", def, x, y)
  u.atk = u.atk + G.allyBuff
  u.hp = u.hp + G.allyBuff; u.maxhp = u.hp
  table.insert(G.allies, u)
  table.insert(G.fx, {kind = "ring", x = x, y = y - 4, r = 2, maxr = 24, life = 0.4, max = 0.4, col = {1, 1, 0.8}})
  burst(x, y - 14, 16, {1, 1, 0.7}, 60, 0.6, -20)
  return true
end

local function heroBolt(target, dmg, kind)
  local h = G.hero
  local sx, sy = h.x + 14, h.y - 18
  local a = math.atan2((target.y - 14 * target.scale - (target.fly and 28 or 0)) - sy, target.x - sx)
  table.insert(G.projs, {kind = kind or "bolt", x = sx, y = sy, vx = math.cos(a) * 190, vy = math.sin(a) * 190,
    dmg = dmg, target = target, life = 2})
end

local CARD_FX = {}
CARD_FX.raio = function(x, y)
  table.insert(G.fx, {kind = "beam", x = x, y = y, life = 0.45, max = 0.45})
  table.insert(G.fx, {kind = "light", x = x, y = y, r = 60, life = 0.5, max = 0.5, col = {1, 0.9, 0.4}})
  for _, e in ipairs(G.enemies) do
    if dist(x, y, e.x, e.y) < 20 + 12 * e.scale then damage(e, 4) end
  end
  burst(x, y, 24, {1, 0.9, 0.4}, 100, 0.5)
  G.shake = max(G.shake, 2)
  Sfx.play("zap")
end
CARD_FX.fogo = function(x, y)
  local h = G.hero
  local d = max(1, dist(h.x + 14, h.y - 20, x, y))
  table.insert(G.projs, {kind = "fireball", x = h.x + 14, y = h.y - 20, tx = x, ty = y,
    vx = (x - h.x - 14) / d * 230, vy = (y - h.y + 20) / d * 230, life = d / 230, dmg = 7})
  Sfx.play("shoot")
end
CARD_FX.exercito = function()
  local h = G.hero
  local ok = summon({img = "soldier", atk = 1, hp = 1, spd = 36, token = true}, h.x + 30, clamp(h.y - 20, GTOP, GBOT))
  ok = summon({img = "soldier", atk = 1, hp = 1, spd = 36, token = true}, h.x + 30, clamp(h.y + 20, GTOP, GBOT)) or ok
  return ok
end
CARD_FX.tempestade = function()
  local list = {}
  for _, e in ipairs(G.enemies) do list[#list + 1] = e end
  shuffle(list)
  for i = 1, min(8, #list) do
    local e = list[i]
    table.insert(G.timers, {t = i * 0.09, fn = function()
      if e.hp > 0 then lightning(e.x, e.y - 6); damage(e, 5); Sfx.play("zap") end
    end})
  end
  G.shake = max(G.shake, 3)
end
CARD_FX.cura = function()
  local h = G.hero
  local function heal(u)
    local b = u.hp
    u.hp = min(u.maxhp, u.hp + 6)
    burst(u.x, u.y - 16, 10, {0.5, 1, 0.5}, 40, 0.8, -40)
    if u.hp > b then floatText(u.x, u.y - 40, "+" .. (u.hp - b), COL.green) end
  end
  heal(h)
  for _, a in ipairs(G.allies) do heal(a) end
  table.insert(G.fx, {kind = "light", x = h.x, y = h.y, r = 120, life = 0.7, max = 0.7, col = {0.4, 1, 0.5}})
  Sfx.play("heal")
end
CARD_FX.planicie = function()
  if G.maxMana >= 10 then G.mana = min(G.maxMana, G.mana + 1) return end
  G.maxMana = G.maxMana + 1
  G.mana = min(G.maxMana, G.mana + 1)
  floatText(160, 44, "+1 MANA MÁX.", COL.cyan)
end
CARD_FX.montanha = function()
  G.mana = min(G.maxMana, G.mana + 2)
  floatText(160, 44, "+2 MANA", COL.cyan)
end
CARD_FX.espada = function()
  G.hero.dmg = G.hero.dmg + 1
  table.insert(G.artifacts, "sword")
  floatText(G.hero.x, G.hero.y - 46, "DANO +1", COL.yellow)
end
CARD_FX.totem = function()
  G.manaRate = G.manaRate * 0.7
  table.insert(G.artifacts, "totem")
  floatText(160, 44, "MANA MAIS RÁPIDA", COL.cyan)
end
CARD_FX.estandarte = function()
  G.allyBuff = G.allyBuff + 1
  for _, a in ipairs(G.allies) do a.atk = a.atk + 1; a.hp = a.hp + 1; a.maxhp = a.maxhp + 1 end
  table.insert(G.artifacts, "banner")
  floatText(G.hero.x, G.hero.y - 46, "ALIADOS +1/+1", COL.yellow)
end

local function playCard(i, tx, ty)
  local slot = G.hand[i]
  local card = slot and slot.card
  if not card then return end
  if G.mana < card.cost then
    floatText(W / 2, H - CH - 30, "MANA INSUFICIENTE", COL.red)
    Sfx.play("error")
    return
  end
  if card.target and not tx then
    local t = bestTarget(card.radius or 20)
    if not t then floatText(W / 2, H - CH - 30, "SEM ALVO", COL.red); Sfx.play("error"); return end
    tx, ty = t.x, t.y
  end
  local ok = true
  if card.unit then
    local h = G.hero
    ok = summon(card.unit, h.x + 30, clamp(h.y + rnd(-24, 24), GTOP, GBOT))
  elseif CARD_FX[card.id] then
    local r = CARD_FX[card.id](tx, ty)
    if r == false then ok = false end
  end
  if not ok then floatText(W / 2, H - CH - 30, "LIMITE DE CRIATURAS", COL.red); Sfx.play("error"); return end
  G.mana = G.mana - card.cost
  table.insert(G.discard, card.id)
  slot.card = nil
  slot.cd = 2.2
  slot.cdMax = 2.2
  G.selected = nil
  Sfx.play("card")
end

local function useAbility(i)
  local a = G.abil[i]
  if a.cd > 0 then Sfx.play("error"); return end
  local h = G.hero
  if i == 1 then
    explode(h.x, h.y - 6, 72, 5 + floor(G.wave / 3), {0.5, 0.85, 1})
  else
    h.fury = 5
    burst(h.x, h.y - 16, 24, {1, 0.3, 0.2}, 70, 0.6, -30)
    Sfx.play("zap")
  end
  a.cd = a.max
end

local function nearest(list, x, y, maxd, filter)
  local best, bd = nil, maxd or 1e9
  for _, u in ipairs(list) do
    if u.hp > 0 and (not filter or filter(u)) then
      local d = dist(x, y, u.x, u.y)
      if d < bd then best, bd = u, d end
    end
  end
  return best, bd
end

local function moveToward(u, tx, ty, dt, spd)
  local d = dist(u.x, u.y, tx, ty)
  if d < 1 then u.moving = false return end
  local s = min(d, (spd or u.spd) * dt)
  u.x = u.x + (tx - u.x) / d * s
  u.y = u.y + (ty - u.y) / d * s
  u.moving = true
end

local function spawnEnemy(kind)
  local def = D.enemies[kind]
  local e = newUnit("enemy", def, W + rnd(8, 40), rnd(GTOP, GBOT))
  local m = 1 + (G.wave - 1) * 0.18
  e.hp = math.ceil(e.hp * m); e.maxhp = e.hp
  if G.wave >= 6 then e.atk = e.atk + 1 end
  e.kind = kind
  table.insert(G.enemies, e)
end

local function spawnBoss()
  local b = G.bossDef
  local def = {img = b.img, img2 = b.img2, hp = floor(b.hp * (1 + (G.wave - 1) * 0.4)), dmg = b.dmg + floor(G.wave / 3),
    spd = b.spd, scale = b.scale, fly = b.fly, boss = true, name = b.name, crown = b.crown, reach = 12}
  local e = newUnit("enemy", def, W + 30, (GTOP + GBOT) / 2)
  table.insert(G.enemies, e)
  G.boss = e
  G.bossSpawned = true
  banner("CHEFE: " .. b.name .. "!", COL.red, 2.4)
  G.shake = 6
  Sfx.play("boss")
end

local function rewardChoices()
  local pool = {}
  for _, id in ipairs(D.rewardPool) do pool[#pool + 1] = id end
  shuffle(pool)
  return {pool[1], pool[2], pool[3]}
end

local function updateBattle(dt)
  local h = G.hero
  G.time = G.time + dt
  -- mana
  if G.mana < G.maxMana then
    G.manaT = G.manaT + dt
    if G.manaT >= G.manaRate then G.manaT = 0; G.mana = G.mana + 1 end
  else G.manaT = 0 end
  -- mão / recarga
  for _, s in ipairs(G.hand) do
    if not s.card then
      s.cd = s.cd - dt
      if s.cd <= 0 then s.card = drawCard(); s.cd = 0 end
    end
  end
  for _, a in ipairs(G.abil) do a.cd = max(0, a.cd - dt) end
  -- timers
  for i = #G.timers, 1, -1 do
    local t = G.timers[i]
    t.t = t.t - dt
    if t.t <= 0 then table.remove(G.timers, i); t.fn() end
  end
  -- spawn
  if G.state == "battle" then
    G.spawnT = G.spawnT - dt
    if G.spawnT <= 0 and #G.spawnList > 0 then
      local n = random(1, min(3, #G.spawnList))
      for _ = 1, n do spawnEnemy(table.remove(G.spawnList)) end
      G.spawnT = max(0.45, 1.7 - G.wave * 0.1) * rnd(0.6, 1.3)
    end
    if not G.bossSpawned and (G.spawnTotal - #G.spawnList) >= G.bossAt then spawnBoss() end
  end
  -- herói
  h.anim = h.anim + dt
  h.flash = h.flash - dt
  h.fury = max(0, h.fury - dt)
  if h.tx then
    moveToward(h, h.tx, h.ty, dt, 75)
    if not h.moving then h.tx = nil end
  else h.moving = false end
  h.x = clamp(h.x, 14, W * 0.55)
  h.y = clamp(h.y, GTOP, GBOT)
  h.shotT = h.shotT - dt * (h.fury > 0 and 3 or 1)
  if h.shotT <= 0 then
    local t = nearest(G.enemies, h.x, h.y, 270)
    if t then
      heroBolt(t, h.dmg)
      h.shotT = 0.6
      Sfx.play("shoot")
    end
  end
  -- aliados
  for i, a in ipairs(G.allies) do
    a.anim = a.anim + dt; a.cd = a.cd - dt; a.flash = a.flash - dt
    local t, d = nearest(G.enemies, a.x, a.y, a.ranged and 175 or 250)
    if a.ranged then
      if t then
        a.moving = false
        if a.cd <= 0 then
          local ang = math.atan2(t.y - a.y, t.x - a.x)
          table.insert(G.projs, {kind = "arrow", x = a.x + 12, y = a.y - 16, vx = math.cos(ang) * 220, vy = math.sin(ang) * 220,
            dmg = a.atk, target = t, life = 1.5})
          a.cd = 1.1
          Sfx.play("arrow")
        end
      else moveToward(a, h.x + a.ox, clamp(h.y + a.oy, GTOP, GBOT), dt) end
    else
      if t then
        local reach = 16 + 10 * t.scale
        if d > reach then moveToward(a, t.x - reach * 0.8, t.y, dt)
        else
          a.moving = false
          if a.cd <= 0 then
            a.cd = 0.9
            damage(t, a.atk, a)
            burst(t.x, t.y - 16, 5, {1, 1, 0.7}, 50, 0.25)
          end
        end
      else moveToward(a, h.x + a.ox, clamp(h.y + a.oy, GTOP, GBOT), dt) end
    end
    a.x = clamp(a.x, 8, W - 8); a.y = clamp(a.y, GTOP, GBOT)
  end
  -- inimigos
  local targets = {h}
  for _, a in ipairs(G.allies) do targets[#targets + 1] = a end
  for _, e in ipairs(G.enemies) do
    e.anim = e.anim + dt; e.cd = e.cd - dt; e.flash = e.flash - dt
    local t, d = nearest(targets, e.x, e.y)
    if t then
      local reach = e.reach * e.scale * 1.2 + 10
      if d > reach then moveToward(e, t.x + reach * 0.7, t.y, dt)
      else
        e.moving = false
        if e.cd <= 0 then
          e.cd = e.boss and 1.4 or 1.0
          damage(t, e.atk, e)
          burst(t.x, t.y - 16, 6, {1, 0.3, 0.3}, 50, 0.3)
          if e.boss then G.shake = max(G.shake, 4) end
        end
      end
    end
    e.x = e.x + e.kbx * dt; e.y = e.y + e.kby * dt
    e.kbx = e.kbx * (1 - min(1, dt * 6)); e.kby = e.kby * (1 - min(1, dt * 6))
    e.y = clamp(e.y, GTOP, GBOT)
  end
  -- separação (evita amontoar)
  local function separate(list)
    for i = 1, #list do
      local a = list[i]
      for j = i + 1, #list do
        local b = list[j]
        local dx, dy = b.x - a.x, b.y - a.y
        local r = 9 * (a.scale + b.scale)
        if dx * dx + dy * dy < r * r and (a.fly == b.fly) then
          local d = sqrt(dx * dx + dy * dy) + 0.01
          local p = (r - d) * 0.5
          a.x, a.y = a.x - dx / d * p, a.y - dy / d * p * 0.6
          b.x, b.y = b.x + dx / d * p, b.y + dy / d * p * 0.6
        end
      end
    end
  end
  separate(G.enemies)
  separate(G.allies)
  -- projéteis
  for i = #G.projs, 1, -1 do
    local p = G.projs[i]
    p.life = p.life - dt
    if p.kind == "fireball" then
      p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
      if random() < 0.8 then table.insert(G.parts, {x = p.x, y = p.y, vx = rnd(-20, 20), vy = rnd(-20, 20), life = 0.3, max = 0.3, col = {1, 0.5, 0.1}, grav = 0, size = 2}) end
      if p.life <= 0 then explode(p.tx, p.ty, 42, p.dmg, {1, 0.5, 0.15}); table.remove(G.projs, i) end
    else
      if p.target and p.target.hp > 0 and p.kind == "bolt" then
        local ty = p.target.y - 14 * p.target.scale - (p.target.fly and 28 or 0)
        local a = math.atan2(ty - p.y, p.target.x - p.x)
        p.vx, p.vy = math.cos(a) * 200, math.sin(a) * 200
      end
      p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
      local hit = false
      for _, e in ipairs(G.enemies) do
        if e.hp > 0 then
          local ey = e.y - 14 * e.scale - (e.fly and 28 or 0)
          if dist(p.x, p.y, e.x, ey) < 8 + 11 * e.scale then
            damage(e, p.dmg)
            burst(p.x, p.y, 6, p.kind == "bolt" and {0.6, 0.9, 1} or {1, 0.9, 0.6}, 60, 0.3)
            hit = true
            break
          end
        end
      end
      if hit or p.life <= 0 or p.x > W + 20 or p.x < -20 then table.remove(G.projs, i) end
    end
  end
  -- mortes
  for i = #G.enemies, 1, -1 do
    local e = G.enemies[i]
    if e.hp <= 0 then
      table.remove(G.enemies, i)
      G.kills = G.kills + 1
      local col = (e.img == "skeleton") and {0.9, 0.9, 0.8} or (e.img == "bat" or e.img == "imp") and {0.7, 0.3, 0.9} or {0.5, 0.8, 0.3}
      burst(e.x, e.y - 14 * e.scale - (e.fly and 28 or 0), e.boss and 80 or 14, col, e.boss and 160 or 70, e.boss and 1.2 or 0.6)
      if e.boss then
        explode(e.x, e.y - 10, 30, 0, {1, 0.8, 0.3})
        banner("CHEFE DERROTADO!", COL.yellow, 2)
        G.mana = G.maxMana
        if G.boss == e then G.boss = nil end
      end
      Sfx.play("die")
    end
  end
  for i = #G.allies, 1, -1 do
    local a = G.allies[i]
    if a.hp <= 0 then
      table.remove(G.allies, i)
      burst(a.x, a.y - 6, 14, {0.9, 0.9, 1}, 60, 0.6)
      Sfx.play("die")
    end
  end
  -- fim da onda
  if G.state == "battle" and #G.spawnList == 0 and G.bossSpawned and #G.enemies == 0 then
    if G.wave >= D.MAX_WAVES then
      G.state = "win"; G.overT = 0
      banner("VITÓRIA!", COL.yellow, 99)
    else
      G.state = "cleared"; G.clearT = 1.4
      banner("ONDA " .. G.wave .. " CONCLUÍDA!", COL.green, 1.4)
      Sfx.play("wave")
    end
  end
  if G.state == "cleared" then
    G.clearT = G.clearT - dt
    if G.clearT <= 0 then
      G.state = "reward"
      G.reward = rewardChoices()
      G.selected = nil
    end
  end
end

local function updateFx(dt)
  for i = #G.parts, 1, -1 do
    local p = G.parts[i]
    p.life = p.life - dt
    p.vy = p.vy + (p.grav or 0) * dt
    p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
    if p.life <= 0 then table.remove(G.parts, i) end
  end
  for i = #G.fx, 1, -1 do
    local f = G.fx[i]
    f.life = f.life - dt
    if f.kind == "ring" then f.r = f.maxr * (1 - f.life / f.max) end
    if f.life <= 0 then table.remove(G.fx, i) end
  end
  for i = #G.texts, 1, -1 do
    local t = G.texts[i]
    t.life = t.life - dt
    t.y = t.y - dt * 18
    if t.life <= 0 then table.remove(G.texts, i) end
  end
  G.shake = max(0, G.shake - dt * 18)
  G.bannerT = G.bannerT - dt
  -- partículas das fogueiras
  for _, b in ipairs(G.braziers) do
    if random() < dt * 30 then
      table.insert(G.parts, {x = b[1] + rnd(-5, 5), y = b[2] - 20, vx = rnd(-5, 5), vy = rnd(-30, -15), life = rnd(0.3, 0.7), max = 0.7,
        col = random() < 0.5 and {1, 0.7, 0.2} or {1, 0.4, 0.1}, grav = -10, size = random() < 0.3 and 2 or 1})
    end
  end
end

-- ============================================================
-- LÖVE callbacks
-- ============================================================
function love.load()
  love.graphics.setDefaultFilter("nearest", "nearest")
  love.graphics.setLineStyle("rough")
  if TEST then love.window.setMode(1920, 864) end
  font = Font.create()
  love.graphics.setFont(font)
  Art.load()
  for k, v in pairs(ICONS) do icons[k] = Art.makeImage(v) end
  for id, c in pairs(D.cards) do cardArt[id] = makeCardArt(c) end
  flashShader = love.graphics.newShader([[
    vec4 effect(vec4 c, Image t, vec2 tc, vec2 sc) { vec4 p = Texel(t, tc); return vec4(1.0, 1.0, 1.0, p.a) * c; }
  ]])
  resize()
  Sfx.load()
  if not TEST then Sfx.music:play() end
  newGame()
end

function love.resize()
  resize()
end

function love.update(dt)
  dt = min(dt, 1 / 30)
  if G.paused and not TEST then return end
  if G.state == "battle" or G.state == "cleared" then
    updateBattle(dt)
  elseif G.state == "over" or G.state == "win" then
    G.overT = G.overT + dt
  end
  updateFx(dt)
  if TEST then
    G.testT = (G.testT or 0) + dt
    G.testPlay = (G.testPlay or 0) - dt
    if not G.testNoHeal then G.hero.hp = max(G.hero.hp, 5) end
    if G.testPlay <= 0 then
      G.testPlay = 0.9
      for i = 1, 5 do
        local s = G.hand[i]
        if s.card and s.card.cost <= G.mana then G.selected = i; playCard(i); break end
      end
      if G.abil[1].cd == 0 and #G.enemies > 6 then useAbility(1) end
    end
    if G.state == "reward" then G.shotReward = (G.shotReward or 0) + 1 end
    if G.testT > 13 and not G.shot1 then
      G.shot1 = true
      G.selected = 2
      love.graphics.captureScreenshot("shot1.png")
    end
    if G.testT > 15 and not G.boss and not G.bossSpawned then spawnBoss() end
    if G.testT > 19 and not G.shot2 then G.shot2 = true; G.selected = nil; love.graphics.captureScreenshot("shot2.png") end
    if G.testT > 20 and not G.shot3 then
      G.shot3 = true
      G.state = "reward"; G.reward = rewardChoices()
    end
    if G.testT > 20.5 and not G.shot4 then G.shot4 = true; love.graphics.captureScreenshot("shot3.png") end
    if TEST == "2" and G.testT > 21.6 and not G.t2 then
      G.t2 = true
      G.state = "battle"; startWave(7)
      G.maxMana = 10; G.mana = 10
      for _, id in ipairs({"golem", "anjo", "estandarte", "espada", "totem", "montanha", "cura"}) do
        G.hand[1].card = D.cards[id]; G.mana = 10; playCard(1)
      end
      for _ = 1, 30 do spawnEnemy(G.spawnList[#G.spawnList] or "orc"); table.remove(G.spawnList) end
      spawnBoss()
      for _, e in ipairs(G.enemies) do e.x = e.x - rnd(120, 300) end
    end
    if TEST == "2" and G.testT > 23 and not G.t3 then
      G.t3 = true; G.hand[1].card = D.cards.tempestade; G.mana = 10; playCard(1)
      G.hand[1].card = D.cards.raio; playCard(1, 400, 220)
    end
    if TEST == "2" and G.testT > 23.4 and not G.t4 then G.t4 = true; love.graphics.captureScreenshot("shot4.png") end
    if TEST == "2" and G.testT > 24 and not G.t5 then G.t5 = true; G.paused = true end
    if TEST == "2" and G.testT > 24.5 and not G.t6 then G.t6 = true; love.graphics.captureScreenshot("shot5.png") end
    if TEST == "2" and G.testT > 25 and not G.t7 then G.t7 = true; G.paused = false; G.testNoHeal = true; damage(G.hero, 99) end
    if TEST == "2" and G.testT > 27.5 and not G.t8 then G.t8 = true; love.graphics.captureScreenshot("shot6.png") end
    if G.testT > (TEST == "2" and 28 or 21.5) then love.event.quit() end
  end
end

-- ---------- desenho ----------
local function panel(x, y, w, h, alpha)
  local lg = love.graphics
  lg.setColor(0.07, 0.06, 0.13, alpha or 0.9)
  lg.rectangle("fill", x, y, w, h)
  lg.setColor(0.04, 0.03, 0.07, 1)
  lg.rectangle("line", x - 0.5, y - 0.5, w + 1, h + 1)
  lg.setColor(0.62, 0.62, 0.74, 1)
  lg.rectangle("line", x + 1.5, y + 1.5, w - 3, h - 3)
  lg.setColor(0.32, 0.32, 0.44, 1)
  lg.rectangle("line", x + 2.5, y + 2.5, w - 5, h - 5)
  lg.setColor(0.85, 0.85, 0.95, 1)
  for _, c in ipairs({{x + 1, y + 1}, {x + w - 3, y + 1}, {x + 1, y + h - 3}, {x + w - 3, y + h - 3}}) do
    lg.rectangle("fill", c[1], c[2], 2, 2)
  end
end

local function bar(x, y, w, h, v, col, back)
  local lg = love.graphics
  lg.setColor(0.04, 0.03, 0.07)
  lg.rectangle("fill", x - 1, y - 1, w + 2, h + 2)
  lg.setColor(back or {0.25, 0.1, 0.12})
  lg.rectangle("fill", x, y, w, h)
  lg.setColor(col)
  lg.rectangle("fill", x, y, floor(w * clamp(v, 0, 1) + 0.5), h)
  lg.setColor(1, 1, 1, 0.35)
  lg.rectangle("fill", x, y, floor(w * clamp(v, 0, 1) + 0.5), 1)
end

local function drawUnit(u)
  local lg = love.graphics
  local img = Art.img[u.img]
  if u.img2 and u.moving and floor(u.anim * 6) % 2 == 1 then img = Art.img[u.img2] end
  if u.fly and u.img2 and floor(u.anim * 8) % 2 == 1 then img = Art.img[u.img2] end
  local iw, ih = img:getDimensions()
  local s = u.scale * 2
  local z = u.fly and floor((28 + math.sin(u.anim * 5) * 6) / 2) * 2 or 0
  local bob = (u.moving and not u.fly) and ((floor(u.anim * 6) % 2) * -2) or 0
  local x, y = floor(u.x / 2) * 2, floor(u.y / 2) * 2
  -- sombra
  lg.setColor(1, 1, 1, u.fly and 0.6 or 1)
  local sw = s * iw / 14
  lg.draw(Art.shadowImg, x - floor(7 * sw / 2) * 2, y - 4, 0, sw, s)
  local sx = (u.side == "enemy") and -s or s
  if u.flash > 0 and (G.state == "battle" or G.state == "cleared") then lg.setShader(flashShader); lg.setColor(1, 1, 1, 1)
  elseif u.tint then lg.setColor(u.tint)
  else lg.setColor(1, 1, 1, 1) end
  if u.side == "hero" and u.fury > 0 then
    lg.setColor(1, 0.75, 0.7)
  end
  lg.draw(img, x, y - floor(z) + bob, 0, sx, s, floor(iw / 2), ih)
  lg.setShader()
  if u.crown then
    local c = Art.img.crown
    lg.setColor(1, 1, 1)
    lg.draw(c, x - floor(c:getWidth() * s * 0.4) + (u.side == "enemy" and -floor(2 * s) or 0), y - floor(z) - floor(ih * s) - floor(2 * s) + 2, 0, s * 0.8, s * 0.8)
  end
end

local function drawWorld()
  local lg = love.graphics
  lg.setColor(1, 1, 1)
  lg.draw(bgImg, 0, 0, 0, 2, 2)
  -- braseiros
  local draws = {}
  for _, b in ipairs(G.braziers) do draws[#draws + 1] = {y = b[2], brazier = b} end
  draws[#draws + 1] = {y = G.hero.y, u = G.hero}
  for _, a in ipairs(G.allies) do draws[#draws + 1] = {y = a.y, u = a} end
  for _, e in ipairs(G.enemies) do draws[#draws + 1] = {y = e.y + (e.fly and 0.1 or 0), u = e} end
  table.sort(draws, function(a, b) return a.y < b.y end)
  for _, d in ipairs(draws) do
    if d.u then
      if d.u.hp > 0 or d.u.side == "hero" then drawUnit(d.u) end
    else
      local b = d.brazier
      lg.setColor(1, 1, 1)
      lg.draw(icons.brazier, b[1] - 8, b[2] - 16, 0, 2, 2)
      local f = floor(math.sin(G.time * 13 + b[1]) * 1.5) * 2
      lg.setColor(1, 0.5, 0.1); lg.rectangle("fill", b[1] - 6, b[2] - 22 - f / 2, 12, 8)
      lg.setColor(1, 0.85, 0.3); lg.rectangle("fill", b[1] - 4, b[2] - 26 - f, 8, 8)
      lg.setColor(1, 1, 0.8); lg.rectangle("fill", b[1] - 2, b[2] - 22, 4, 4)
    end
  end
  -- projéteis
  for _, p in ipairs(G.projs) do
    local x, y = floor(p.x / 2) * 2, floor(p.y / 2) * 2
    if p.kind == "bolt" then
      lg.setColor(0.3, 0.55, 1); lg.rectangle("fill", x - 6, y - 2, 12, 6)
      lg.setColor(0.6, 0.85, 1); lg.rectangle("fill", x - 4, y - 2, 8, 4)
      lg.setColor(1, 1, 1); lg.rectangle("fill", x, y - 2, 4, 4)
    elseif p.kind == "arrow" then
      local a = math.atan2(p.vy, p.vx)
      lg.setLineWidth(2)
      lg.setColor(0.85, 0.7, 0.45); lg.line(x, y, x - math.cos(a) * 14, y - math.sin(a) * 14)
      lg.setLineWidth(1)
      lg.setColor(1, 1, 1); lg.rectangle("fill", x - 1, y - 1, 2, 2)
    elseif p.kind == "fireball" then
      lg.setColor(1, 0.45, 0.1); lg.rectangle("fill", x - 8, y - 6, 16, 12); lg.rectangle("fill", x - 6, y - 8, 12, 16)
      lg.setColor(1, 0.85, 0.3); lg.rectangle("fill", x - 4, y - 4, 8, 8)
      lg.setColor(1, 1, 0.9); lg.rectangle("fill", x - 2, y - 2, 4, 4)
    end
  end
  -- efeitos
  for _, f in ipairs(G.fx) do
    local a = f.life / f.max
    if f.kind == "ring" then
      lg.setColor(f.col[1], f.col[2], f.col[3], a)
      lg.setLineWidth(2)
      lg.ellipse("line", floor(f.x), floor(f.y), floor(f.r), floor(f.r * 0.55))
      lg.ellipse("line", floor(f.x), floor(f.y), floor(f.r * 0.8), floor(f.r * 0.44))
      lg.setLineWidth(1)
    elseif f.kind == "beam" then
      local w = floor(10 * a) + 2
      lg.setColor(1, 0.8, 0.3, a); lg.rectangle("fill", f.x - w, 0, w * 2, f.y)
      lg.setColor(1, 1, 0.85, a); lg.rectangle("fill", f.x - floor(w / 2), 0, w, f.y)
      lg.ellipse("fill", f.x, f.y, w * 2, w)
    elseif f.kind == "bolt" then
      lg.setColor(0.6, 0.7, 1, a); lg.setLineWidth(6); lg.line(f.pts)
      lg.setColor(1, 1, 1, a); lg.setLineWidth(2); lg.line(f.pts); lg.setLineWidth(1)
    end
  end
  -- partículas
  for _, p in ipairs(G.parts) do
    local a = clamp(p.life / p.max * 1.5, 0, 1)
    lg.setColor(p.col[1], p.col[2], p.col[3], a)
    lg.rectangle("fill", floor(p.x / 2) * 2, floor(p.y / 2) * 2, p.size * 2, p.size * 2)
  end
  -- luz dinâmica (aditiva)
  lg.setBlendMode("add")
  local gw = Art.glowImg:getWidth() / 2
  local function light(x, y, r, col, al)
    lg.setColor(col[1] * al, col[2] * al, col[3] * al, 1)
    lg.draw(Art.glowImg, floor(x), floor(y), 0, r / gw, r / gw * 0.8, gw, gw)
  end
  for _, b in ipairs(G.braziers) do light(b[1], b[2] - 20, 56 + math.sin(G.time * 9 + b[1]) * 3, {1, 0.55, 0.2}, 0.35) end
  for _, p in ipairs(G.projs) do
    if p.kind == "fireball" then light(p.x, p.y, 50, {1, 0.5, 0.2}, 0.5)
    elseif p.kind == "bolt" then light(p.x, p.y, 22, {0.4, 0.7, 1}, 0.4) end
  end
  for _, f in ipairs(G.fx) do
    if f.kind == "light" then light(f.x, f.y, f.r, f.col, 0.5 * f.life / f.max) end
  end
  if G.hero.fury > 0 then light(G.hero.x, G.hero.y - 16, 40, {1, 0.3, 0.2}, 0.35) end
  lg.setBlendMode("alpha")
  -- barras de vida e P/R
  for _, e in ipairs(G.enemies) do
    if e.hp > 0 and not e.boss then
      local img = Art.img[e.img]
      local bw = max(14, floor(img:getWidth() * e.scale * 1.2))
      local by = floor(e.y - img:getHeight() * e.scale * 2 - (e.fly and 34 or 0) - 4)
      bar(floor(e.x - bw / 2), by, bw, 3, e.hp / e.maxhp, {0.9, 0.15, 0.15}, {0.25, 0.05, 0.08})
    end
  end
  for _, a in ipairs(G.allies) do
    local s = a.atk .. "/" .. max(0, a.hp)
    local w = font:getWidth(s) + 6
    local x, y = floor(a.x - w / 2), floor(a.y + 2)
    lg.setColor(0.07, 0.08, 0.18, 0.9); lg.rectangle("fill", x, y, w, 9)
    lg.setColor(0.55, 0.65, 0.95); lg.rectangle("line", x + 0.5, y + 0.5, w - 1, 8)
    txt(s, x + 3, y - 1, COL.white, nil, nil, 1, false)
  end
  -- textos flutuantes
  for _, t in ipairs(G.texts) do
    local c = t.col
    txt(t.s, floor(t.x - 60), floor(t.y), {c[1], c[2], c[3], clamp(t.life / t.max * 2, 0, 1)}, "center", 120, 1, "full")
  end
end

local function drawCardFace(card, x, y, opts)
  opts = opts or {}
  local lg = love.graphics
  local afford = opts.afford ~= false
  lg.setColor(0, 0, 0, 0.5); lg.rectangle("fill", x + 2, y + 3, CW, CH)
  lg.setColor(0.08, 0.05, 0.05); lg.rectangle("fill", x, y, CW, CH)
  local gold = {0.83, 0.62, 0.24}
  if card.type == "FEITIÇO" then gold = {0.86, 0.52, 0.22}
  elseif card.type == "TERRENO" then gold = {0.6, 0.62, 0.3}
  elseif card.type == "ARTEFATO" then gold = {0.66, 0.6, 0.72} end
  lg.setColor(gold); lg.rectangle("fill", x + 1, y + 1, CW - 2, CH - 2)
  lg.setColor(1, 0.9, 0.55, 0.8); lg.rectangle("line", x + 1.5, y + 1.5, CW - 3, CH - 3)
  lg.setColor(0.93, 0.88, 0.76); lg.rectangle("fill", x + 3, y + 3, CW - 6, CH - 6)
  -- barra do nome
  lg.setColor(0.83, 0.77, 0.63); lg.rectangle("fill", x + 3, y + 3, CW - 6, 10)
  if font:getWidth(card.name) > CW - 24 then txt(card.name, x + 4, y + 2, COL.ink, nil, nil, 1, false)
  else txt(card.name, x + 3, y + 2, COL.ink, "center", CW - 6, 1, false) end
  -- arte
  lg.setColor(0.08, 0.05, 0.05); lg.rectangle("fill", x + 3, y + 13, CW - 6, 32)
  lg.setColor(1, 1, 1); lg.draw(cardArt[card.id], x + 4, y + 14)
  -- tipo
  lg.setColor(0.83, 0.77, 0.63); lg.rectangle("fill", x + 3, y + 45, CW - 6, 10)
  lg.setColor(0.08, 0.05, 0.05); lg.rectangle("fill", x + 3, y + 55, CW - 6, 1)
  txt(card.type, x + 5, y + 44, {0.45, 0.16, 0.12}, nil, nil, 1, false)
  -- descrição
  txt(card.short, x + 5, y + 57, COL.ink, "left", CW - 8, 1, false)
  if card.unit then
    local s = card.unit.atk .. "/" .. card.unit.hp
    local w = font:getWidth(s) + 6
    lg.setColor(0.08, 0.05, 0.05); lg.rectangle("fill", x + CW - w - 4, y + CH - 13, w + 2, 11)
    lg.setColor(0.93, 0.88, 0.76); lg.rectangle("fill", x + CW - w - 3, y + CH - 12, w, 9)
    txt(s, x + CW - w, y + CH - 13, COL.ink, nil, nil, 1, false)
  end
  -- custo
  local cx, cy = x + CW - 9, y - 4
  lg.setColor(0.08, 0.05, 0.05); lg.circle("fill", cx, cy, 8)
  lg.setColor(afford and {0.9, 0.85, 0.7} or {0.5, 0.45, 0.45}); lg.circle("fill", cx, cy, 7)
  lg.setColor(afford and {0.2, 0.45, 0.9} or {0.6, 0.2, 0.2}); lg.circle("fill", cx, cy, 5)
  txt(tostring(card.cost), cx - 2, cy - 6, afford and COL.white or COL.red, nil, nil, 1, true)
  if not afford then
    lg.setColor(0.05, 0.03, 0.1, 0.45); lg.rectangle("fill", x, y, CW, CH)
  end
end

local function drawHUD()
  local lg = love.graphics
  local h = G.hero
  -- retrato
  panel(4, 4, 38, 36)
  lg.setColor(0.25, 0.2, 0.4); lg.rectangle("fill", 7, 7, 32, 30)
  lg.setColor(1, 1, 1); lg.draw(Art.img.portrait, 7, 8, 0, 2, 2)
  if h.flash > 0 then lg.setColor(1, 0, 0, 0.4); lg.rectangle("fill", 7, 7, 32, 30) end
  -- vida
  panel(44, 4, 104, 36)
  txt("JOGADOR", 50, 6, COL.white)
  txt("♥", 50, 17, COL.red)
  txt(h.hp .. "/" .. h.maxhp, 60, 17, COL.white)
  bar(50, 31, 92, 4, h.hp / h.maxhp, h.hp / h.maxhp > 0.3 and {0.3, 0.85, 0.35} or {0.95, 0.3, 0.2})
  -- mana
  local mw = max(110, G.maxMana * 10 + 14)
  panel(150, 4, mw, 36)
  for i = 1, G.maxMana do
    lg.setColor(1, 1, 1)
    lg.draw(i <= G.mana and icons.gem or icons.gemOff, 156 + (i - 1) * 10, 9)
  end
  txt("MANA: " .. G.mana .. "/" .. G.maxMana, 156, 18, COL.cyan)
  bar(156, 31, mw - 12, 3, G.mana >= G.maxMana and 1 or G.manaT / G.manaRate, {0.35, 0.65, 1}, {0.1, 0.12, 0.25})
  -- artefatos em jogo
  local ax = 150 + mw + 4
  for i, a in ipairs(G.artifacts) do
    if i <= 6 then
      panel(ax + (i - 1) * 20, 4, 18, 18)
      lg.setColor(1, 1, 1)
      local ic = icons[a]
      lg.draw(ic, ax + (i - 1) * 20 + 9 - floor(ic:getWidth() / 2), 13 - floor(ic:getHeight() / 2))
    end
  end
  -- chefe
  if G.boss and G.boss.hp > 0 then
    local bx = max(ax + 4 + min(6, #G.artifacts) * 20, floor(W / 2 - 90))
    local bw = min(180, W - 160 - bx)
    txt("☠ " .. G.boss.name, bx, 24, COL.red)
    bar(bx, 34, bw, 4, G.boss.hp / G.boss.maxhp, {0.85, 0.15, 0.25}, {0.2, 0.04, 0.08})
  end
  -- onda
  panel(W - 150, 4, 112, 36)
  txt("☠", W - 144, 7, COL.white)
  txt("ONDA " .. G.wave .. " / " .. D.MAX_WAVES, W - 134, 7, COL.white)
  txt("INIMIGOS: " .. remaining(), W - 144, 17, {1, 0.55, 0.5})
  txt("ABATES: " .. G.kills, W - 144, 27, COL.yellow)
  -- engrenagem
  local gx, gy, gw, gh = gearRect()
  panel(gx, gy, gw, gh)
  lg.setColor(1, 1, 1); lg.draw(icons.gear, gx + 10, gy + 10)
end

local function drawHand()
  local lg = love.graphics
  -- habilidades
  for i, a in ipairs(G.abil) do
    local x, y, w, h = abilRect(i)
    panel(x, y, w, h)
    local ic = icons[a.icon]
    lg.setColor(1, 1, 1)
    lg.draw(ic, x + floor(w / 2 - ic:getWidth()), y + floor(h / 2 - ic:getHeight()) - 2, 0, 2, 2)
    if a.cd > 0 then
      local f = a.cd / a.max
      lg.setColor(0, 0, 0, 0.65); lg.rectangle("fill", x + 3, y + 3 + floor((h - 6) * (1 - f)), w - 6, floor((h - 6) * f))
      txt(tostring(math.ceil(a.cd)), x, y + 12, COL.white, "center", w)
    else
      lg.setColor(1, 1, 0.6, 0.35 + 0.25 * math.sin(G.time * 6)); lg.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1)
    end
    txt(a.name, x - 4, y + h + 2, a.cd > 0 and COL.gray or COL.yellow, "center", w + 8)
  end
  -- baralho
  local dx, dy = W - 46, H - 70
  for k = 2, 0, -1 do
    lg.setColor(0.08, 0.05, 0.05); lg.rectangle("fill", dx + k * 2, dy - k * 2, 28, 38)
    lg.setColor(0.35, 0.2, 0.45); lg.rectangle("fill", dx + k * 2 + 1, dy - k * 2 + 1, 26, 36)
    lg.setColor(0.83, 0.62, 0.24); lg.rectangle("line", dx + k * 2 + 2.5, dy - k * 2 + 2.5, 23, 33)
  end
  lg.setColor(1, 0.85, 0.4); lg.draw(icons.gem, dx + 11, dy + 15)
  txt("BARALHO", dx - 14, dy + 40, COL.white, "center", 56)
  txt(tostring(#G.deck), dx - 14, dy + 50, COL.yellow, "center", 56)
  -- cartas na mão
  local order = {}
  for i = 1, 5 do if i ~= G.selected then order[#order + 1] = i end end
  if G.selected then order[#order + 1] = G.selected end
  for _, i in ipairs(order) do
    local s = G.hand[i]
    local x, y = cardRect(i)
    if s.card then
      if i == G.selected then
        local pulse = 0.6 + 0.4 * math.sin(G.time * 8)
        lg.setColor(1, 0.95, 0.4, pulse); lg.rectangle("line", x - 1.5, y - 1.5, CW + 3, CH + 3)
        lg.rectangle("line", x - 2.5, y - 2.5, CW + 5, CH + 5)
      end
      drawCardFace(s.card, x, y, {afford = G.mana >= s.card.cost})
    else
      lg.setColor(0.05, 0.04, 0.1, 0.75); lg.rectangle("fill", x, y + 10, CW, CH - 10)
      lg.setColor(0.4, 0.4, 0.55); lg.rectangle("line", x + 0.5, y + 10.5, CW - 1, CH - 11)
      local f = clamp(s.cd / (s.cdMax or 2.2), 0, 1)
      lg.setColor(0.3, 0.5, 1, 0.35); lg.rectangle("fill", x + 2, y + 12 + floor((CH - 14) * f), CW - 4, floor((CH - 14) * (1 - f)))
      txt("RECARGA", x, y + 40, COL.cyan, "center", CW)
      txt(string.format("%.1fs", max(0, s.cd)), x, y + 52, COL.white, "center", CW)
    end
  end
  -- dica da carta selecionada
  if G.selected and G.hand[G.selected].card then
    local c = G.hand[G.selected].card
    local x = cardRect(G.selected)
    local tw = 190
    local hint = c.target and "TOQUE NO ALVO NA ARENA (OU NA CARTA)" or "TOQUE NA CARTA DE NOVO PARA JOGAR"
    local _, lines = font:getWrap(c.desc, tw - 12)
    local _, hl = font:getWrap(hint, tw - 12)
    local th = 30 + #lines * 10 + #hl * 10
    local px = clamp(x + CW / 2 - tw / 2, 4, W - tw - 4)
    local py = H - CH - 2 - 14 - th - 14
    panel(px, py, tw, th, 0.95)
    txt(c.name, px + 6, py + 4, COL.yellow)
    txt(c.type .. "  -  " .. c.cost .. " MANA", px + 6, py + 14, COL.gray)
    txt(c.desc, px + 6, py + 24, COL.white, "left", tw - 12)
    txt(hint, px + 6, py + 26 + #lines * 10, COL.cyan, "left", tw - 12)
  end
end

local function rewardRect(i)
  local gap = 24
  local total = 3 * CW + 2 * gap
  return floor(W / 2 - total / 2) + (i - 1) * (CW + gap), 118, CW, CH
end

local function drawOverlay()
  local lg = love.graphics
  if G.bannerT > 0 and G.state ~= "win" then
    local a = clamp(G.bannerT * 2, 0, 1)
    local c = G.bannerCol
    lg.setColor(0, 0, 0, 0.45 * a); lg.rectangle("fill", 0, 92, W, 34)
    txt(G.banner, 0, 98, {c[1], c[2], c[3], a}, "center", W, 2, "full")
  end
  if G.state == "reward" then
    lg.setColor(0.02, 0.01, 0.05, 0.7); lg.rectangle("fill", 0, 0, W, H)
    txt("ONDA " .. G.wave .. " CONCLUÍDA!", 0, 58, COL.yellow, "center", W, 2, "full")
    txt("ESCOLHA UMA CARTA PARA SEU BARALHO", 0, 86, COL.white, "center", W, 1, "full")
    for i = 1, 3 do
      local c = D.cards[G.reward[i]]
      local x, y = rewardRect(i)
      drawCardFace(c, x, y + floor(math.sin(G.time * 3 + i) * 2))
      txt(c.desc, x - 10, y + CH + 8, COL.white, "center", CW + 20, 1, "full")
    end
  elseif G.state == "over" or G.state == "win" then
    lg.setColor(0.05, 0.0, 0.02, min(0.75, G.overT)); lg.rectangle("fill", 0, 0, W, H)
    local win = G.state == "win"
    txt(win and "VITÓRIA!" or "DERROTA", 0, 100, win and COL.yellow or COL.red, "center", W, 4, "full")
    txt("ONDA ALCANÇADA: " .. G.wave .. "     ABATES: " .. G.kills, 0, 160, COL.white, "center", W, 1, "full")
    if G.overT > 1.2 then
      txt("TOQUE PARA LUTAR DE NOVO", 0, 190, {1, 1, 0.6, 0.6 + 0.4 * math.sin(G.time * 5)}, "center", W, 1, "full")
    end
  end
  if G.paused then
    lg.setColor(0.02, 0.01, 0.05, 0.75); lg.rectangle("fill", 0, 0, W, H)
    txt("PAUSA", 0, 80, COL.yellow, "center", W, 3, "full")
    local items = {"CONTINUAR", "SOM: " .. (Sfx.on and "LIGADO" or "DESLIGADO"), "RECOMEÇAR"}
    for i, s in ipairs(items) do
      local x, y, w, h = floor(W / 2 - 70), 130 + (i - 1) * 34, 140, 26
      panel(x, y, w, h)
      txt(s, x, y + 8, COL.white, "center", w)
    end
  end
end

function love.draw()
  local lg = love.graphics
  G.time = G.time or 0
  if G.state ~= "battle" and G.state ~= "cleared" then G.time = G.time + love.timer.getDelta() end
  lg.setCanvas(canvas)
  lg.clear(0, 0, 0, 1)
  lg.push()
  if G.shake > 0 then lg.translate(floor(rnd(-G.shake, G.shake)), floor(rnd(-G.shake, G.shake))) end
  drawWorld()
  lg.pop()
  drawHUD()
  if G.state ~= "reward" then drawHand() end
  drawOverlay()
  lg.setCanvas()
  lg.clear(0, 0, 0, 1)
  lg.setColor(1, 1, 1)
  lg.draw(canvas, ox, oy, 0, scale, scale)
end

-- ---------- entrada (toque e mouse) ----------
local function toCanvas(x, y) return (x - ox) / scale, (y - oy) / scale end

local function pressed(id, sx, sy)
  local x, y = toCanvas(sx, sy)
  if G.paused then
    for i = 1, 3 do
      if inRect(x, y, floor(W / 2 - 70), 130 + (i - 1) * 34, 140, 26) then
        Sfx.play("tick")
        if i == 1 then G.paused = false
        elseif i == 2 then Sfx.toggle()
        else newGame() end
      end
    end
    return
  end
  if G.state == "over" or G.state == "win" then
    if G.overT > 1.2 then newGame() end
    return
  end
  if G.state == "reward" then
    for i = 1, 3 do
      local rx, ry, rw, rh = rewardRect(i)
      if inRect(x, y, rx, ry, rw, rh + 30) then
        local id2 = G.reward[i]
        table.insert(G.deck, random(1, #G.deck + 1), id2)
        G.hero.hp = min(G.hero.maxhp, G.hero.hp + 3)
        G.mana = G.maxMana
        Sfx.play("card")
        startWave(G.wave + 1)
        return
      end
    end
    return
  end
  if inRect(x, y, gearRect()) then G.paused = true; Sfx.play("tick"); return end
  for i = 1, 2 do
    local ax, ay, aw, ah = abilRect(i)
    if inRect(x, y, ax, ay, aw, ah + 10) then useAbility(i); return end
  end
  -- cartas (a selecionada primeiro, pois fica por cima)
  local order = {}
  if G.selected then order[1] = G.selected end
  for i = 1, 5 do if i ~= G.selected then order[#order + 1] = i end end
  for _, i in ipairs(order) do
    local cx, cy = cardRect(i)
    if inRect(x, y, cx, cy - 8, CW, CH + 10) then
      if G.hand[i].card then
        if G.selected == i then playCard(i)
        else G.selected = i; Sfx.play("tick") end
      end
      return
    end
  end
  -- arena
  if y > H - 20 then return end
  local sel = G.selected and G.hand[G.selected].card
  if sel and sel.target then
    playCard(G.selected, x, clamp(y, GTOP - 20, GBOT))
    return
  end
  G.selected = nil
  G.moveTouch = id
  G.hero.tx, G.hero.ty = x, clamp(y, GTOP, GBOT)
end

local function moved(id, sx, sy)
  if G.moveTouch == id and not G.paused then
    local x, y = toCanvas(sx, sy)
    G.hero.tx, G.hero.ty = x, clamp(y, GTOP, GBOT)
  end
end

local function released(id)
  if G.moveTouch == id then G.moveTouch = nil end
end

function love.touchpressed(id, x, y) pressed(id, x, y) end
function love.touchmoved(id, x, y) moved(id, x, y) end
function love.touchreleased(id) released(id) end
function love.mousepressed(x, y, b, istouch) if not istouch then pressed("mouse", x, y) end end
function love.mousemoved(x, y, dx, dy, istouch) if not istouch and love.mouse.isDown(1) then moved("mouse", x, y) end end
function love.mousereleased(x, y, b, istouch) if not istouch then released("mouse") end end

function love.keypressed(k)
  if k == "escape" or k == "acback" then G.paused = not G.paused end
  local n = tonumber(k)
  if n and n >= 1 and n <= 5 then
    if G.selected == n then playCard(n) else G.selected = n end
  end
  if k == "q" then useAbility(1) elseif k == "e" then useAbility(2) end
end

function love.focus(f)
  if not f and G and G.state == "battle" then G.paused = true end
end
