function widget:GetInfo()
  return {
    name      = "Dev: Reload Banner",
    desc      = "Shows a small DEV banner and logs hot-reload events",
    author    = "BAR_TAK",
    date      = "2025-11-16",
    license   = "MIT",
    layer     = 0,
    enabled   = true,
    handler   = false,
  }
end

local show = true

function widget:Initialize()
  Spring.Echo("[DEV] Widget loaded — hot-reload path active")
end

function widget:Shutdown()
  Spring.Echo("[DEV] Widget shutdown — luaui reload triggered")
end

function widget:KeyPress(key, mods, isRepeat)
  -- Toggle banner with Ctrl+Shift+D
  if not isRepeat and mods.ctrl and mods.shift and key == KEYSYMS.D then
    show = not show
    Spring.Echo("[DEV] Banner "..(show and "ON" or "OFF"))
  end
end

function widget:DrawScreen()
  if not show then return end
  local vsx, vsy = Spring.GetViewGeometry()
  gl.PushMatrix()
  gl.Color(1, 0.85, 0.2, 0.95)
  gl.Text("BAR_TAK DEV (Ctrl+Shift+D to toggle)", 20, vsy - 40, 16, "o")
  gl.Color(1,1,1,1)
  gl.PopMatrix()
end
