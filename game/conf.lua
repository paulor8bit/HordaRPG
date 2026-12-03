function love.conf(t)
  t.identity = "hordarpg"
  t.version = "11.5"
  t.window.title = "Horda RPG"
  t.window.width = 1280
  t.window.height = 720
  t.window.resizable = true
  t.window.fullscreen = (love._os == "Android" or love._os == "iOS")
  t.window.vsync = 1
  t.window.highdpi = false
  t.modules.joystick = false
  t.modules.physics = false
  t.modules.video = false
  t.accelerometerjoystick = false
end
