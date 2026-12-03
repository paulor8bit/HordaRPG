local D = {}

-- Cartas: criaturas, feitiços, terrenos e artefatos
D.cards = {
  soldado = {name = "SOLDADO", cost = 1, type = "CRIATURA", short = "Defensor leal",
    desc = "Invoca um soldado 2/3 que segura a linha de frente.",
    unit = {img = "soldier", atk = 2, hp = 3, spd = 34}},
  arqueira = {name = "ARQUEIRA", cost = 2, type = "CRIATURA", short = "Ataque à distância",
    desc = "Elfa 2/2 que dispara flechas de longe.",
    unit = {img = "archer", atk = 2, hp = 2, spd = 30, ranged = true}},
  cavaleiro = {name = "CAVALEIRO", cost = 3, type = "CRIATURA", short = "Armadura pesada",
    desc = "Cavaleiro 3/6 que avança contra a horda.",
    unit = {img = "knight", atk = 3, hp = 6, spd = 30}},
  anjo = {name = "ANJO", cost = 3, type = "CRIATURA", short = "Voa. Cura o herói",
    desc = "Anjo 3/3. Voa. Vínculo com a vida: cada golpe cura o herói.",
    unit = {img = "angel", atk = 3, hp = 3, spd = 46, fly = true, lifelink = true}},
  golem = {name = "GOLEM", cost = 4, type = "ARTEFATO", short = "Construto 5/10",
    desc = "Criatura artefato 5/10. Lenta, mas quase indestrutível.",
    unit = {img = "golem", atk = 5, hp = 10, spd = 20}},
  raio = {name = "RAIO SOLAR", cost = 1, type = "FEITIÇO", short = "4 de dano no alvo",
    desc = "Um raio de sol causa 4 de dano numa pequena área. Toque no alvo.", target = true, radius = 18},
  fogo = {name = "FOGO ARCANO", cost = 3, type = "FEITIÇO", short = "7 de dano em área",
    desc = "Bola de fogo que explode causando 7 de dano em área. Toque no alvo.", target = true, radius = 42},
  exercito = {name = "EXÉRCITO", cost = 2, type = "FEITIÇO", short = "Crie duas fichas 1/1",
    desc = "Crie duas fichas de criatura 1/1 Soldado branco."},
  tempestade = {name = "TEMPESTADE", cost = 4, type = "FEITIÇO", short = "8 raios de 5 dano",
    desc = "Raios atingem 8 inimigos aleatórios causando 5 de dano."},
  cura = {name = "CURA DIVINA", cost = 2, type = "FEITIÇO", short = "Cura 6 de todos",
    desc = "Cura 6 pontos de vida do herói e de todas as criaturas aliadas."},
  planicie = {name = "PLANÍCIE", cost = 0, type = "TERRENO", short = "+1 mana máxima",
    desc = "Adicione um cristal à sua reserva de mana (máximo 10)."},
  montanha = {name = "MONTANHA", cost = 0, type = "TERRENO", short = "+2 mana agora",
    desc = "Ganhe 2 de mana imediatamente."},
  espada = {name = "ESPADA", cost = 2, type = "ARTEFATO", short = "Herói +1 de dano",
    desc = "Espada rúnica: os projéteis do herói causam +1 de dano."},
  totem = {name = "TOTEM", cost = 2, type = "ARTEFATO", short = "Mana 30% mais rápida",
    desc = "Totem de mana: a mana regenera 30% mais rápido."},
  estandarte = {name = "ESTANDARTE", cost = 3, type = "ARTEFATO", short = "Aliados +1/+1",
    desc = "Todas as criaturas aliadas, atuais e futuras, ganham +1/+1."},
}
for id, c in pairs(D.cards) do c.id = id end

D.startDeck = {"soldado", "soldado", "arqueira", "anjo", "raio", "raio", "exercito",
  "planicie", "planicie", "fogo", "cura", "cavaleiro"}

D.rewardPool = {"soldado", "arqueira", "cavaleiro", "anjo", "golem", "raio", "fogo", "exercito",
  "tempestade", "cura", "planicie", "montanha", "espada", "totem", "estandarte"}

-- Inimigos
D.enemies = {
  goblin = {img = "goblin", img2 = "goblin2", hp = 3, dmg = 1, spd = 26, reach = 10},
  esqueleto = {img = "skeleton", img2 = "skeleton2", hp = 5, dmg = 1, spd = 20, reach = 10},
  morcego = {img = "bat", img2 = "bat2", hp = 2, dmg = 1, spd = 44, fly = true, reach = 10},
  diabrete = {img = "imp", hp = 4, dmg = 2, spd = 32, reach = 10, tint = {1, 0.9, 0.9}},
  orc = {img = "orc", hp = 14, dmg = 3, spd = 15, reach = 14},
}

D.bosses = {
  {name = "CHEFE ORC", img = "orc", scale = 2, hp = 70, dmg = 5, spd = 12, crown = true},
  {name = "REI ESQUELETO", img = "skeleton", img2 = "skeleton2", scale = 2.5, hp = 90, dmg = 5, spd = 13, crown = true},
  {name = "LORDE DEMÔNIO", img = "imp", scale = 2.5, hp = 120, dmg = 6, spd = 15, crown = true},
  {name = "MORCEGO ANCIÃO", img = "bat", img2 = "bat2", scale = 2.5, hp = 100, dmg = 4, spd = 22, fly = true},
}

D.MAX_WAVES = 10

function D.waveSpec(w)
  local list = {}
  local n = 18 + w * 6
  for i = 1, n do
    local r = love.math.random()
    local kind = "goblin"
    if w >= 2 and r < 0.22 then kind = "esqueleto"
    elseif w >= 2 and r < 0.38 then kind = "morcego"
    elseif w >= 3 and r < 0.50 then kind = "diabrete"
    elseif w >= 3 and r < 0.56 then kind = "orc" end
    if w == 1 and i % 9 == 0 then kind = "orc" end
    list[#list + 1] = kind
  end
  return list
end

return D
