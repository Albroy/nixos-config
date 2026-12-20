{
  modules.homeManager.desktop =
    { lib, pkgs, ... }:

    let
      lua = lib.generators.mkLuaInline;

      mkBind = keys: dispatcher: {
        _args = [
          (lua keys)
          (lua dispatcher)
        ];
      };

      bind = keys: dispatcher: { inherit keys dispatcher; };

      mainBinds = [
        # Applications
        (bind ''mainMod .. " + RETURN"'' ''hl.dsp.exec_cmd("kitty")'')
        (bind ''mainMod .. " + B"'' ''hl.dsp.exec_cmd("firefox")'')
        (bind ''mainMod .. " + E"'' ''hl.dsp.exec_cmd("nautilus --new-window")'')
        # (bind ''mainMod .. " + CTRL + C"'' ''hl.dsp.exec_cmd("gnome-calculator")'')

        # Display zoom
        (bind ''mainMod .. " + SHIFT + mouse_down"'' ''function() zoom(1.1) end'')
        (bind ''mainMod .. " + SHIFT + mouse_up"'' ''function() zoom(0.9) end'')
        (bind ''mainMod .. " + SHIFT + Z"'' ''function() zoom(0) end'')

        # Windows
        (bind ''mainMod .. " + Q"'' "hl.dsp.window.kill()")
        (bind ''mainMod .. " + SHIFT + Q"'' ''hl.dsp.exec_cmd("hyprctl activewindow | grep pid | tr -d 'pid:' | xargs kill")'')
        (bind ''mainMod .. " + F"'' ''hl.dsp.window.fullscreen({ mode = "fullscreen" })'')
        (bind ''mainMod .. " + M"'' ''hl.dsp.window.fullscreen({ mode = "maximized" })'')
        (bind ''mainMod .. " + T"'' ''hl.dsp.window.float({ action = "toggle"})'')
        (bind ''mainMod .. " + J"'' ''hl.dsp.exec_cmd("hypr-window-join")'')
        (bind ''mainMod .. " + U"'' ''hl.dsp.exec_cmd("hypr-window-send")'')
        (bind ''mainMod .. " + SHIFT + J"'' ''hl.dsp.layout("togglesplit")'')

        # Focus
        (bind ''mainMod .. " + LEFT"'' ''hl.dsp.focus({ direction = "left" })'')
        (bind ''mainMod .. " + RIGHT"'' ''hl.dsp.focus({ direction = "right" })'')
        (bind ''mainMod .. " + UP"'' ''hl.dsp.focus({ direction = "up" })'')
        (bind ''mainMod .. " + DOWN"'' ''hl.dsp.focus({ direction = "down" })'')

        # Mouse window management
        (bind ''mainMod .. " + mouse:272"'' "hl.dsp.window.drag()")
        (bind ''mainMod .. " + mouse:273"'' "hl.dsp.window.resize()")

        # Resize
        (bind ''mainMod .. " + SHIFT + RIGHT"'' "hl.dsp.window.resize({ x = 100, y = 0, relative = true })")
        (bind ''mainMod .. " + SHIFT + LEFT"'' "hl.dsp.window.resize({ x = -100, y = 0, relative = true })")
        (bind ''mainMod .. " + SHIFT + DOWN"'' "hl.dsp.window.resize({ x = 0, y = 100, relative = true })")
        (bind ''mainMod .. " + SHIFT + UP"'' "hl.dsp.window.resize({ x = 0, y = -100, relative = true })")
        # Groups and swapping
        (bind ''mainMod .. " + G"'' "hl.dsp.group.toggle()")
        (bind ''mainMod .. " + ALT + LEFT"'' ''hl.dsp.window.swap({ direction = "left" })'')
        (bind ''mainMod .. " + ALT + RIGHT"'' ''hl.dsp.window.swap({direction = "r" })'')
        (bind ''mainMod .. " + ALT + UP"'' ''hl.dsp.window.swap({direction = "up" })'')
        (bind ''mainMod .. " + ALT + DOWN"'' ''hl.dsp.window.swap({direction = "down" })'')

        # Window cycling
        (bind ''"ALT + TAB"'' "hl.dsp.window.cycle_next()")
        (bind ''mainMod .. " + O"'' "hl.dsp.window.cycle_next()")
        (bind ''mainMod .. " + P"'' "hl.dsp.focus({ urgent_or_last = true })")

        # Hyprland
        # (bind ''mainMod .. " + CTRL + R"'' ''hl.dsp.exec_cmd("hyprctl reload")'')

        # Screenshots
        (bind ''mainMod .. " + PRINT"'' ''hl.dsp.exec_cmd("screenshot-menu")'')
        (bind ''mainMod .. " + SHIFT + S"'' ''hl.dsp.exec_cmd("screenshot-menu")'')
        # OCR
        (bind ''mainMod .. " + SHIFT + T"'' ''hl.dsp.exec_cmd("ocr-copy")'')

        # Launcher and clipboard
        (bind ''mainMod .. " + CTRL + RETURN"'' ''hl.dsp.exec_cmd("pkill rofi || rofi -show drun -replace -i")'')
        (bind ''mainMod .. " + V"'' ''hl.dsp.exec_cmd("cliphist list | rofi -dmenu -p clipboard | cliphist decode | wl-copy")'')

        # Waybar
        (bind ''mainMod .. " + SHIFT + B"'' ''hl.dsp.exec_cmd("systemctl --user restart waybar")'')
        (bind ''mainMod .. " + CTRL + B"'' ''hl.dsp.exec_cmd("pkill -SIGUSR1 waybar")'')

        # Focus menu
        (bind ''mainMod .. " + SPACE"'' ''hl.dsp.exec_cmd("hypr-focus")'')

        # Workspace
        (bind ''mainMod .. " + TAB"'' "hl.dsp.group.next()")
        (bind ''mainMod .. " + SHIFT + TAB"'' "hl.dsp.group.prev()")
        (bind ''mainMod .. " + mouse_down"'' ''hl.dsp.focus({ workspace = "e+1" })'')
        (bind ''mainMod .. " + mouse_up"'' ''hl.dsp.focus({ workspace = "e-1" })'')
        # (bind ''mainMod .. " + TAB"'' ''hl.dsp.workspace("m+1")'')
        # (bind ''mainMod .. " + SHIFT + TAB"'' ''hl.dsp.workspace("m-1")'')
        # (bind ''mainMod .. " + mouse_down"'' ''hl.dsp.workspace("e+1")'')
        # (bind ''mainMod .. " + mouse_up"'' ''hl.dsp.workspace("e-1")'')
        # (bind ''mainMod .. " + CTRL + DOWN"'' ''hl.dsp.workspace("empty")'')

        # Brightness and audio
        (bind ''"XF86MonBrightnessUp"'' ''hl.dsp.exec_cmd("brightnessctl set +5%")'')
        (bind ''"XF86MonBrightnessDown"'' ''hl.dsp.exec_cmd("brightnessctl set 5%-")'')
        (bind ''"XF86AudioRaiseVolume"'' ''hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +5%")'')
        (bind ''"XF86AudioLowerVolume"'' ''hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -5%")'')
        (bind ''"XF86AudioMute"'' ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'')
        (bind ''"XF86AudioPlay"'' ''hl.dsp.exec_cmd("playerctl play-pause")'')
        (bind ''"XF86AudioPause"'' ''hl.dsp.exec_cmd("playerctl pause")'')
        (bind ''"XF86AudioNext"'' ''hl.dsp.exec_cmd("playerctl next")'')
        (bind ''"XF86AudioPrev"'' ''hl.dsp.exec_cmd("playerctl previous")'')
        (bind ''"XF86AudioMicMute"'' ''hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle")'')

        # Lock
        (bind ''mainMod .. " + L"'' ''hl.dsp.exec_cmd("loginctl lock-session")'')
        # Other function keys
        (bind ''"XF86Calculator"'' ''hl.dsp.exec_cmd("gnome-calculator")'')
        # (bind ''"XF86Lock"'' ''hl.dsp.exec_cmd("hyprlock")'')
        (bind ''"code:238"'' ''hl.dsp.exec_cmd("brightnessctl -d '*::kbd_backlight' set +1")'')
        (bind ''"code:237"'' ''hl.dsp.exec_cmd("brightnessctl -d '*::kbd_backlight' set 1-")'')
      ];

      workspaceKeys = [
        "ampersand"
        "eacute"
        "quotedbl"
        "apostrophe"
        "parenleft"
        "minus"
        "egrave"
        "underscore"
        "ccedilla"
        "agrave"
      ];

      workspaceBinds = lib.concatLists (
        lib.imap0 (
          i: key:
          let
            ws = toString (i + 1);
          in
          [
            (bind ''mainMod .. " + ${key}"'' "hl.dsp.focus({ workspace = ${ws} })")
            (bind ''mainMod .. " + SHIFT + ${key}"'' "hl.dsp.window.move({ workspace =${ws} })")
          ]
        ) workspaceKeys
      );

    in
    {
      home.packages = with pkgs; [
        brightnessctl
        playerctl
        gnome-calculator
      ];

      services.cliphist.enable = true;

      wayland.windowManager.hyprland.settings = {
        mainMod = {
          _var = "SUPER";
        };
        zoom = {
          _var = lua ''
            function(f)
              local prev = hl.get_config("cursor.zoom_factor")
              local z = f == 0 and 1 or math.max(1, prev * f)
              hl.config({ cursor = { zoom_factor = z } })
              -- back to 1 through the config leaves stale zoomed tiles on later partial redraws.
              -- Reset always reloads: a pinch zoom does not show in the config value
              if f == 0 or (z == 1 and prev > 1) then
                hl.timer(function() hl.dispatch(hl.dsp.force_renderer_reload()) end, { timeout = 400, type = "oneshot" })
              end
            end'';
        };

        # touchpad
        gesture = [
          {
            fingers = 2;
            direction = "pinch";
            action = "cursorZoom";
            mode = "live";
          }
        ];

        bind = map (b: mkBind b.keys b.dispatcher) (mainBinds ++ workspaceBinds);
      };
    };
}
