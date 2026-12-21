# Wayland compositor / window manager keymap target generators (Umbriel, Niri, Hyprland, River, Sway).
{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords formatChord;
  inherit (common)
    formatCmd
    assertUniqueBy
    assertUniqueKeys
    resolveModPrefix
    expandActions
    ;
  # ---------- Compositors / Window Managers ----------

  umbrielTable = {
    overview = {
      action = "overview-toggle";
      repeat = false;
    };
    closeWindow = {
      action = "window-close";
      repeat = false;
    };
    maximize = {
      action = "window-toggle-maximize";
      repeat = false;
    };
    fullscreen = {
      action = "window-toggle-fullscreen";
      repeat = false;
    };
    toggleFloat = {
      action = "window-toggle-floating";
      repeat = false;
    };
    quit = {
      action = "session-quit";
    };
    focusLeft = {
      action = "window-focus-left";
    };
    focusDown = {
      action = "window-focus-down";
    };
    focusUp = {
      action = "window-focus-up";
    };
    focusRight = {
      action = "window-focus-right";
    };
    moveLeft = {
      action = "column-move-left";
    };
    moveDown = {
      action = "window-move-down";
    };
    moveUp = {
      action = "window-move-up";
    };
    moveRight = {
      action = "column-move-right";
    };
    focusMonitorLeft = {
      action = "output-focus-left";
    };
    focusMonitorDown = {
      action = "output-focus-down";
    };
    focusMonitorUp = {
      action = "output-focus-up";
    };
    focusMonitorRight = {
      action = "output-focus-right";
    };
    moveToMonitorLeft = {
      action = "column-move-to-output-left";
    };
    moveToMonitorDown = {
      action = "column-move-to-output-down";
    };
    moveToMonitorUp = {
      action = "column-move-to-output-up";
    };
    moveToMonitorRight = {
      action = "column-move-to-output-right";
    };
    workspaceNext = {
      action = "workspace-next";
    };
    workspacePrev = {
      action = "workspace-previous";
    };
    moveToWorkspaceNext = {
      action = "column-move-to-workspace-next";
    };
    moveToWorkspacePrev = {
      action = "column-move-to-workspace-previous";
    };
  };

  mkUmbrielKeybinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = expandActions {
        format = "umbriel";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = umbrielTable;
      };
      execEntries = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "umbriel" item.cmd;
          in
          map (c: {
            action = "exec:${cmdStr}";
            key = formatChord {
              format = "umbriel";
              inherit modKey;
            } c;
            spec = {
              action = "spawn ${cmdStr}";
              repeat = if item.repeat or false then null else false;
              locked = item.locked or false;
            };
          }) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueBy (e: resolveModPrefix modKey e.key) "umbriel" (
        builtinEntries ++ execEntries
      );
      renderVal =
        {
          action,
          repeat ? null,
          locked ? false,
        }:
        if repeat == null && !locked then
          builtins.toJSON action
        else
          let
            parts = [
              "action = ${builtins.toJSON action}"
            ]
            ++ lib.optional (repeat != null) "repeat = ${if repeat then "true" else "false"}"
            ++ lib.optional locked "allow_when_locked = true";
          in
          "{ ${lib.concatStringsSep ", " parts} }";
      allLines = map (e: "${builtins.toJSON e.key} = ${renderVal e.spec}") allEntries;
    in
    if allLines == [ ] then "" else "[keybinds]\n" + lib.concatStringsSep "\n" allLines + "\n";

  niriTable = {
    overview = {
      action = "toggle-overview;";
      repeat = false;
    };
    closeWindow = {
      action = "close-window;";
      repeat = false;
    };
    maximize = {
      action = "maximize-column;";
      repeat = false;
    };
    fullscreen = {
      action = "fullscreen-window;";
      repeat = false;
    };
    toggleFloat = {
      action = "toggle-window-floating;";
      repeat = false;
    };
    quit = {
      action = "quit;";
    };
    focusLeft = {
      action = "focus-column-left;";
    };
    focusDown = {
      action = "focus-window-down;";
    };
    focusUp = {
      action = "focus-window-up;";
    };
    focusRight = {
      action = "focus-column-right;";
    };
    moveLeft = {
      action = "move-column-left;";
    };
    moveDown = {
      action = "move-window-down;";
    };
    moveUp = {
      action = "move-window-up;";
    };
    moveRight = {
      action = "move-column-right;";
    };
    focusMonitorLeft = {
      action = "focus-monitor-left;";
    };
    focusMonitorDown = {
      action = "focus-monitor-down;";
    };
    focusMonitorUp = {
      action = "focus-monitor-up;";
    };
    focusMonitorRight = {
      action = "focus-monitor-right;";
    };
    moveToMonitorLeft = {
      action = "move-column-to-monitor-left;";
    };
    moveToMonitorDown = {
      action = "move-column-to-monitor-down;";
    };
    moveToMonitorUp = {
      action = "move-column-to-monitor-up;";
    };
    moveToMonitorRight = {
      action = "move-column-to-monitor-right;";
    };
    workspaceNext = {
      action = "focus-workspace-down;";
    };
    workspacePrev = {
      action = "focus-workspace-up;";
    };
    moveToWorkspaceNext = {
      action = "move-column-to-workspace-down;";
    };
    moveToWorkspacePrev = {
      action = "move-column-to-workspace-up;";
    };
  };

  mkNiriBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = expandActions {
        format = "niri";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = niriTable;
      };
      renderNiriLine =
        {
          key,
          action,
          desc ? null,
          repeat ? null,
          locked ? false,
        }:
        let
          attrs =
            lib.optional (desc != null) "hotkey-overlay-title=${builtins.toJSON desc}"
            ++ lib.optional (repeat == false) "repeat=false"
            ++ lib.optional locked "allow-when-locked=true";
          attrStr = if attrs == [ ] then "" else " " + lib.concatStringsSep " " attrs;
        in
        "    ${key}${attrStr} { ${action} }";
      execEntries = lib.concatLists (
        map (
          item:
          if item.cmd == [ ] then
            throw "chord: niri exec entry has an empty 'cmd' list"
          else
            map (c: {
              action = "exec:${lib.concatStringsSep " " item.cmd}";
              key = formatChord {
                format = "niri";
                inherit modKey;
              } c;
              spec = {
                action = "spawn ${lib.concatMapStringsSep " " builtins.toJSON item.cmd};";
                desc = item.desc or null;
                repeat = if item.repeat or false then null else false;
                locked = item.locked or false;
              };
            }) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueBy (e: resolveModPrefix modKey e.key) "niri" (
        builtinEntries ++ execEntries
      );
      allLines = map (
        e:
        renderNiriLine {
          inherit (e) key;
          inherit (e.spec) action;
          desc = e.spec.desc or null;
          repeat = e.spec.repeat or null;
          locked = e.spec.locked or false;
        }
      ) allEntries;
    in
    lib.concatStringsSep "\n" allLines;

  hyprlandLuaTable = {
    closeWindow = {
      expr = "hl.dsp.window.close()";
    };
    maximize = {
      expr = ''hl.dsp.window.fullscreen({ mode = "maximized" })'';
    };
    fullscreen = {
      expr = "hl.dsp.window.fullscreen()";
    };
    toggleFloat = {
      expr = ''hl.dsp.window.float({ action = "toggle" })'';
    };
    quit = {
      expr = "hl.dsp.exit()";
    };
    focusLeft = {
      expr = ''hl.dsp.focus({ direction = "left" })'';
      repeat = true;
    };
    focusDown = {
      expr = ''hl.dsp.focus({ direction = "down" })'';
      repeat = true;
    };
    focusUp = {
      expr = ''hl.dsp.focus({ direction = "up" })'';
      repeat = true;
    };
    focusRight = {
      expr = ''hl.dsp.focus({ direction = "right" })'';
      repeat = true;
    };
    moveLeft = {
      expr = ''hl.dsp.window.move({ direction = "left" })'';
      repeat = true;
    };
    moveDown = {
      expr = ''hl.dsp.window.move({ direction = "down" })'';
      repeat = true;
    };
    moveUp = {
      expr = ''hl.dsp.window.move({ direction = "up" })'';
      repeat = true;
    };
    moveRight = {
      expr = ''hl.dsp.window.move({ direction = "right" })'';
      repeat = true;
    };
    focusMonitorLeft = {
      expr = ''hl.dsp.focus({ monitor = "left" })'';
    };
    focusMonitorDown = {
      expr = ''hl.dsp.focus({ monitor = "down" })'';
    };
    focusMonitorUp = {
      expr = ''hl.dsp.focus({ monitor = "up" })'';
    };
    focusMonitorRight = {
      expr = ''hl.dsp.focus({ monitor = "right" })'';
    };
    moveToMonitorLeft = {
      expr = ''hl.dsp.window.move({ monitor = "left" })'';
    };
    moveToMonitorDown = {
      expr = ''hl.dsp.window.move({ monitor = "down" })'';
    };
    moveToMonitorUp = {
      expr = ''hl.dsp.window.move({ monitor = "up" })'';
    };
    moveToMonitorRight = {
      expr = ''hl.dsp.window.move({ monitor = "right" })'';
    };
    workspaceNext = {
      expr = ''hl.dsp.focus({ workspace = "e+1" })'';
    };
    workspacePrev = {
      expr = ''hl.dsp.focus({ workspace = "e-1" })'';
    };
    moveToWorkspaceNext = {
      expr = ''hl.dsp.window.move({ workspace = "e+1" })'';
    };
    moveToWorkspacePrev = {
      expr = ''hl.dsp.window.move({ workspace = "e-1" })'';
    };
  };

  mkHyprlandLuaBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = expandActions {
        format = "hyprland";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = hyprlandLuaTable;
      };
      execEntries = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "hyprland" item.cmd;
          in
          map (c: {
            action = "exec:${cmdStr}";
            key = formatChord {
              format = "hyprland";
              inherit modKey;
            } c;
            spec = {
              expr = "hl.dsp.exec_cmd(${builtins.toJSON cmdStr})";
              locked = item.locked or false;
              repeat = item.repeat or false;
            };
          }) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueKeys "hyprlandLua" (builtinEntries ++ execEntries);
      allLines = map (
        e:
        let
          opts =
            lib.optional (e.spec.locked or false) "locked = true"
            ++ lib.optional (e.spec.repeat or false) "repeating = true";
          optStr = if opts == [ ] then "" else ", { ${lib.concatStringsSep ", " opts} }";
        in
        "hl.bind(${builtins.toJSON e.key}, ${e.spec.expr}${optStr})"
      ) allEntries;
    in
    lib.concatStringsSep "\n" allLines;

  # Native Hyprland `.conf` bindings (`{ bind; bindl; binde; bindel; }`).
  hyprlandConfTable = {
    closeWindow = {
      disp = "killactive,";
    };
    maximize = {
      disp = "fullscreen, 1";
    };
    fullscreen = {
      disp = "fullscreen, 0";
    };
    toggleFloat = {
      disp = "togglefloating,";
    };
    quit = {
      disp = "exit,";
    };
    focusLeft = {
      disp = "movefocus, l";
      repeat = true;
    };
    focusDown = {
      disp = "movefocus, d";
      repeat = true;
    };
    focusUp = {
      disp = "movefocus, u";
      repeat = true;
    };
    focusRight = {
      disp = "movefocus, r";
      repeat = true;
    };
    moveLeft = {
      disp = "movewindow, l";
      repeat = true;
    };
    moveDown = {
      disp = "movewindow, d";
      repeat = true;
    };
    moveUp = {
      disp = "movewindow, u";
      repeat = true;
    };
    moveRight = {
      disp = "movewindow, r";
      repeat = true;
    };
    focusMonitorLeft = {
      disp = "focusmonitor, l";
    };
    focusMonitorDown = {
      disp = "focusmonitor, d";
    };
    focusMonitorUp = {
      disp = "focusmonitor, u";
    };
    focusMonitorRight = {
      disp = "focusmonitor, r";
    };
    workspaceNext = {
      disp = "workspace, e+1";
    };
    workspacePrev = {
      disp = "workspace, e-1";
    };
    moveToWorkspaceNext = {
      disp = "movetoworkspace, e+1";
    };
    moveToWorkspacePrev = {
      disp = "movetoworkspace, e-1";
    };
  };

  mkHyprlandBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      toHyprParts =
        c:
        let
          raw = formatChord {
            format = "hyprland";
            inherit modKey;
          } c;
          parts = lib.splitString " + " raw;
          len = builtins.length parts;
        in
        {
          mods = lib.concatStringsSep " " (lib.take (len - 1) parts);
          key = lib.last parts;
        };
      classify =
        {
          locked ? false,
          repeat ? false,
        }:
        if locked && repeat then
          "bindel"
        else if locked then
          "bindl"
        else if repeat then
          "binde"
        else
          "bind";
      builtinRaw = lib.concatLists (
        lib.mapAttrsToList (
          actionName: chordVal:
          if hyprlandConfTable ? ${actionName} then
            let
              spec = hyprlandConfTable.${actionName};
            in
            map (
              c:
              let
                p = toHyprParts c;
              in
              {
                kind = classify { repeat = spec.repeat or false; };
                line = "${p.mods}, ${p.key}, ${spec.disp}";
              }
            ) (normalizeChords chordVal)
          else
            [ ]
        ) (builtins.removeAttrs wm [ "exec" ])
      );
      execRaw = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "hyprland" item.cmd;
          in
          map (
            c:
            let
              p = toHyprParts c;
            in
            {
              kind = classify {
                locked = item.locked or false;
                repeat = item.repeat or false;
              };
              line = "${p.mods}, ${p.key}, exec, ${cmdStr}";
            }
          ) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      all = builtinRaw ++ execRaw;
      byKind = kind: map (x: x.line) (builtins.filter (x: x.kind == kind) all);
    in
    {
      bind = byKind "bind";
      bindl = byKind "bindl";
      binde = byKind "binde";
      bindel = byKind "bindel";
    };

  riverTable = {
    closeWindow = "close";
    fullscreen = "toggle-fullscreen";
    toggleFloat = "toggle-float";
    quit = "exit";
    focusLeft = "focus-view left";
    focusDown = "focus-view down";
    focusUp = "focus-view up";
    focusRight = "focus-view right";
    moveLeft = "swap left";
    moveDown = "swap down";
    moveUp = "swap up";
    moveRight = "swap right";
    focusMonitorLeft = "focus-output left";
    focusMonitorDown = "focus-output down";
    focusMonitorUp = "focus-output up";
    focusMonitorRight = "focus-output right";
    moveToMonitorLeft = "send-to-output left";
    moveToMonitorDown = "send-to-output down";
    moveToMonitorUp = "send-to-output up";
    moveToMonitorRight = "send-to-output right";
  };

  mkRiverctlBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = map (e: e // { mode = "normal"; }) (expandActions {
        format = "river";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = riverTable;
      });
      execEntries = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "river" item.cmd;
            # River's `normal` and `locked` modes are mutually exclusive, so `locked = true`
            # binds in both modes to keep media/brightness keys working while unlocked.
            modes =
              if item.locked or false then
                [
                  "normal"
                  "locked"
                ]
              else
                [ "normal" ];
            repeatFlag = lib.optionalString (item.repeat or false) "-repeat ";
          in
          lib.concatLists (
            map (
              c:
              let
                k = formatChord {
                  format = "river";
                  inherit modKey;
                } c;
              in
              map (mode: {
                action = "exec:${cmdStr}";
                key = k;
                inherit mode;
                line = "riverctl map ${repeatFlag}${mode} ${k.mods} ${k.key} spawn ${lib.escapeShellArg cmdStr}";
              }) modes
            ) (normalizeChords item.key)
          )
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueBy (e: "${e.mode}:${e.key.mods}+${e.key.key}") "river" (
        (map (
          e: e // { line = "riverctl map normal ${e.key.mods} ${e.key.key} ${e.spec}"; }
        ) builtinEntries)
        ++ execEntries
      );
    in
    lib.concatStringsSep "\n" (map (e: e.line) allEntries);

  swayTable = {
    closeWindow = "kill";
    fullscreen = "fullscreen toggle";
    toggleFloat = "floating toggle";
    quit = "exit";
    focusLeft = "focus left";
    focusDown = "focus down";
    focusUp = "focus up";
    focusRight = "focus right";
    moveLeft = "move left";
    moveDown = "move down";
    moveUp = "move up";
    moveRight = "move right";
    workspaceNext = "workspace next";
    workspacePrev = "workspace prev";
  };

  mkSwayBinds =
    {
      wm ? { },
      modKey ? "super",
    }:
    let
      builtinEntries = expandActions {
        format = "sway";
        inherit modKey;
        actions = builtins.removeAttrs wm [ "exec" ];
        table = swayTable;
      };
      execEntries = lib.concatLists (
        map (
          item:
          let
            cmdStr = formatCmd "sway" item.cmd;
            lockedFlag = lib.optionalString (item.locked or false) "--locked ";
          in
          map (
            c:
            let
              key = formatChord {
                format = "sway";
                inherit modKey;
              } c;
            in
            {
              action = "exec:${cmdStr}";
              inherit key;
              line = "bindsym ${lockedFlag}${key} exec ${cmdStr}";
            }
          ) (normalizeChords item.key)
        ) (wm.exec or [ ])
      );
      allEntries = assertUniqueKeys "sway" (
        (map (e: e // { line = "bindsym ${e.key} ${e.spec}"; }) builtinEntries) ++ execEntries
      );
    in
    lib.concatStringsSep "\n" (map (e: e.line) allEntries);

in
{
  inherit
    mkUmbrielKeybinds
    mkNiriBinds
    mkHyprlandBinds
    mkHyprlandLuaBinds
    mkRiverctlBinds
    mkSwayBinds
    ;
}
