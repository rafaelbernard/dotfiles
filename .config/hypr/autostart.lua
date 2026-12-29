-- Extra autostart processes.
--
-- NOTE (Hyprland 0.57.2): hl.on("hyprland.start") in user files never runs —
-- the event fires once on the first frame, before these files are evaluated
-- (stock autostart.lua still catches it because it is required earlier).
-- So launch at eval time instead. The config evaluates several times per
-- load, and again on every reload; only the last eval's Lua state stays
-- live, so timers armed in an earlier eval die with it. Arming must be
-- unconditional — guard once-per-session work at fire time, not arm time.

local runtime = os.getenv("XDG_RUNTIME_DIR") or "/tmp"
local sig = os.getenv("HYPRLAND_INSTANCE_SIGNATURE") or "nohis"

local function once(key, fn)
  local lock = runtime .. "/omarchy-user-autostart-" .. key .. "-" .. sig
  return function()
    if os.rename(lock, lock) then return end
    local f = io.open(lock, "w")
    if f then
      f:write("done\n")
      f:close()
    end
    fn()
  end
end

-- o.exec_on_start("setxkbmap -layout us -variant intl")
hl.timer(once("session", function()
  hl.exec_cmd(o.launch("hypridle"))
  hl.exec_cmd("rm -rf $HOME/temp/*")
  hl.exec_cmd(o.launch("slack"))
end), { timeout = 500, type = "oneshot" })

hl.timer(once("terminal", function()
  hl.dispatch(hl.dsp.focus({ workspace = "2" }))
  hl.exec_cmd(o.launch("alacritty --class tmux -e tmux-notes"))
end), { timeout = 2000, type = "oneshot" })

hl.timer(once("browser", function()
  hl.dispatch(hl.dsp.focus({ workspace = "1" }))
  hl.exec_cmd(o.launch("firefox"))
end), { timeout = 5000, type = "oneshot" })

-- Rotate background every 10 minutes. Left unguarded so it re-arms on reload;
-- each eval's teardown leaves exactly one timer alive.
hl.timer(function()
  hl.exec_cmd("$HOME/.local/bin/rotate-background")
end, { timeout = 600000, type = "repeat" })
