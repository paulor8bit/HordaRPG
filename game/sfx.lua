-- Efeitos sonoros e música chiptune gerados por código
local Sfx = {on = true}
local RATE = 22050
local sounds, last = {}, {}

local function gen(dur, fn)
  local n = math.floor(dur * RATE)
  local sd = love.sound.newSoundData(n, RATE, 16, 1)
  for i = 0, n - 1 do
    local t = i / RATE
    local v = fn(t, t / dur)
    if v > 1 then v = 1 elseif v < -1 then v = -1 end
    sd:setSample(i, v)
  end
  return sd
end

local function sq(ph) return (ph % 1) < 0.5 and 1 or -1 end
local function tri(ph) local p = ph % 1; return 4 * math.abs(p - 0.5) - 1 end
local noise = function() return love.math.random() * 2 - 1 end

local function add(name, vol, dur, fn)
  local src = love.audio.newSource(gen(dur, fn), "static")
  src:setVolume(vol)
  sounds[name] = {src}
  for i = 2, 4 do sounds[name][i] = src:clone() end
end

function Sfx.load()
  local ph = 0
  add("shoot", 0.25, 0.09, function(t, p) ph = ph + (900 - 500 * p) / RATE; return sq(ph) * (1 - p) * 0.5 end)
  add("arrow", 0.25, 0.07, function(t, p) return noise() * (1 - p) * 0.4 end)
  add("hit", 0.30, 0.06, function(t, p) ph = ph + (200 - 120 * p) / RATE; return (sq(ph) * 0.5 + noise() * 0.5) * (1 - p) end)
  local lp = 0
  add("boom", 0.55, 0.45, function(t, p) lp = lp + (noise() - lp) * (0.25 - p * 0.2); return lp * 2.2 * (1 - p) ^ 1.5 end)
  add("card", 0.35, 0.22, function(t, p)
    local f = ({523, 659, 784, 1046})[math.min(4, math.floor(p * 4) + 1)]
    ph = ph + f / RATE; return sq(ph) * 0.35 * (1 - p * 0.6) end)
  add("tick", 0.25, 0.04, function(t, p) ph = ph + 1400 / RATE; return sq(ph) * 0.3 * (1 - p) end)
  add("error", 0.30, 0.18, function(t, p) ph = ph + 140 / RATE; return sq(ph) * 0.35 * (1 - p) end)
  add("die", 0.25, 0.12, function(t, p) ph = ph + (500 - 400 * p) / RATE; return tri(ph) * 0.6 * (1 - p) + noise() * 0.15 * (1 - p) end)
  add("heal", 0.30, 0.35, function(t, p) ph = ph + (400 + 600 * p) / RATE; return tri(ph) * 0.5 * (1 - p) end)
  add("zap", 0.40, 0.25, function(t, p) ph = ph + (1800 - 1500 * p) / RATE; return (sq(ph) * 0.4 + noise() * 0.6) * (1 - p) end)
  add("hurt", 0.40, 0.15, function(t, p) ph = ph + (300 - 200 * p) / RATE; return sq(ph) * 0.5 * (1 - p) end)
  add("wave", 0.40, 0.6, function(t, p)
    local f = ({392, 523, 659, 784})[math.min(4, math.floor(p * 6) + 1)] or 784
    ph = ph + f / RATE; return sq(ph) * 0.3 * (1 - p) end)
  add("boss", 0.50, 0.9, function(t, p) ph = ph + (110 + 20 * math.sin(t * 30)) / RATE; return (sq(ph) * 0.5 + noise() * 0.2) * (1 - p) end)

  -- música: arpejos sombrios em lá menor (loop)
  local chords = {{220, 261.6, 329.6}, {174.6, 220, 261.6}, {196, 246.9, 293.7}, {164.8, 196, 246.9}}
  local step = 0.18
  local steps = 64
  local p1, p2, p3 = 0, 0, 0
  local music = gen(step * steps, function(t)
    local s = math.floor(t / step)
    local ch = chords[math.floor(s / 16) % 4 + 1]
    local arp = {1, 2, 3, 2, 1, 3, 2, 3}
    local note = ch[arp[s % 8 + 1]] * 2
    local lt = (t % step) / step
    p1 = p1 + note / RATE
    p2 = p2 + ch[1] / 2 / RATE
    p3 = p3 + ch[1] / RATE
    local lead = sq(p1) * 0.18 * (1 - lt) ^ 2
    local bass = tri(p2) * 0.35
    local pad = tri(p3) * 0.08
    return lead + bass + pad
  end)
  Sfx.music = love.audio.newSource(music, "static")
  Sfx.music:setLooping(true)
  Sfx.music:setVolume(0.35)
end

function Sfx.play(name)
  if not Sfx.on then return end
  local now = love.timer.getTime()
  if last[name] and now - last[name] < 0.05 then return end
  last[name] = now
  local list = sounds[name]
  if not list then return end
  for _, s in ipairs(list) do
    if not s:isPlaying() then s:play(); return end
  end
end

function Sfx.toggle()
  Sfx.on = not Sfx.on
  if Sfx.on then Sfx.music:play() else Sfx.music:pause() end
end

return Sfx
