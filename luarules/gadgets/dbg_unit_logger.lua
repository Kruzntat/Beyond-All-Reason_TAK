function gadget:GetInfo()
  return {
    name    = "DBG: Unit Logger",
    desc    = "Logs unit telemetry to infolog at a set rate",
    author  = "BAR_TAK",
    date    = "2025-11-16",
    license = "MIT",
    layer   = 0,
    enabled = true,
  }
end

if not gadgetHandler:IsSyncedCode() then
  return
end

local sampleFrames = 15
local active = false
local LOG_SECTION = "DBG_UNIT_LOGGER"

local function logf(fmt, ...)
  Spring.Log(LOG_SECTION, LOG.INFO, string.format(fmt, ...))
end

local function setRate(hz)
  if hz and hz > 0 then
    sampleFrames = math.max(1, math.floor(30 / hz))
  end
end

function gadget:GameFrame(f)
  if not active then return end
  if f % sampleFrames ~= 0 then return end
  local units = Spring.GetAllUnits()
  for i = 1, #units do
    local u = units[i]
    local x, y, z = Spring.GetUnitPosition(u)
    if x then
      local defID = Spring.GetUnitDefID(u)
      local uname = UnitDefs[defID] and UnitDefs[defID].name or "unknown"
      local _, _, _, hp, maxhp = Spring.GetUnitHealth(u)
      local hdg = Spring.GetUnitHeading(u) or 0
      logf("u=%d type=%s pos=%.2f,%.2f,%.2f hdg=%d hp=%.1f/%.1f", u, uname, x, y, z, hdg, hp or -1, maxhp or -1)
    end
  end
end

local function handleCmd(line)
  local args = {}
  for w in string.gmatch(line, "%S+") do args[#args + 1] = w end
  if args[1] ~= "logger" then return false end
  if args[2] == "on" then
    active = true
    setRate(tonumber(args[3]))
    logf("on; sampleFrames=%d", sampleFrames)
    return true
  elseif args[2] == "off" then
    active = false
    logf("off")
    return true
  elseif args[2] == "rate" and args[3] then
    setRate(tonumber(args[3]))
    logf("rate set; sampleFrames=%d", sampleFrames)
    return true
  end
  return false
end

function gadget:RecvLuaMsg(msg, playerID)
  if handleCmd(msg) then return true end
  return false
end

function gadget:Initialize()
  logf("loaded; use '/luarules logger on [hz]', '/luarules logger off', '/luarules logger rate <hz>'")
end

function gadget:Shutdown()
  logf("shutdown")
end
