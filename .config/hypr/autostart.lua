-- Extra autostart processes.
--
-- NOTE (Hyprland 0.57.2): hl.on("hyprland.start") in user files never runs —
-- the event fires once on the first frame, before these files are evaluated
-- (stock autostart.lua still catches it because it is required earlier).
-- So launch at eval time instead. The config evaluates twice per load, and
-- again on every reload: guard one-shot work with a per-instance marker.

local runtime = os.getenv("XDG_RUNTIME_DIR") or "/tmp"
local sig = os.getenv("HYPRLAND_INSTANCE_SIGNATURE") or "nohis"
local marker = runtime .. "/omarchy-user-autostart-" .. sig

if not os.rename(marker, marker) then
  local f = assert(io.open(marker, "w"))
  f:write("done\n")
  f:close()

  -- o.exec_on_start("setxkbmap -layout us -variant intl")
  -- Slack autostarts via ~/.config/autostart/slack.desktop instead.
  hl.timer(function()
    hl.exec_cmd(o.launch("hypridle"))
    hl.exec_cmd("rm -rf $HOME/temp/*")
  end, { timeout = 500, type = "oneshot" })

  hl.timer(function()
    hl.dispatch(hl.dsp.focus({ workspace = "2" }))
    hl.exec_cmd(o.launch("alacritty -e tmux-notes"))
  end, { timeout = 2000, type = "oneshot" })

  hl.timer(function()
    hl.dispatch(hl.dsp.focus({ workspace = "1" }))
    hl.exec_cmd(o.launch("firefox"))
  end, { timeout = 5000, type = "oneshot" })
end

-- Rotate background every 10 minutes. Left unguarded so it re-arms on reload;
-- each eval's teardown leaves exactly one timer alive.
hl.timer(function()
  hl.exec_cmd("$HOME/.local/bin/rotate-background")
end, { timeout = 600000, type = "repeat" })
