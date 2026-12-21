{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords mkFormatter;
  inherit (chords.keys) literalPunctuationKeys xkbMediaKeys;
  inherit (common)
    formatCmd
    assertUniqueBy
    assertUniqueKeys
    resolveModPrefix
    expandActions
    ;

  format = mkFormatter {
    name = "hyprland";
    sep = " + ";
    modMap = {
      super = "SUPER";
      ctrl = "CTRL";
      alt = "ALT";
      shift = "SHIFT";
    };
    upperAlpha = true;
    upperFn = true;
    strictSpecialKeys = true;
    keyMap = xkbMediaKeys // {
      return = "RETURN";
      enter = "RETURN";
      space = "SPACE";
      tab = "TAB";
      escape = "ESCAPE";
      backspace = "BACKSPACE";
      delete = "DELETE";
      up = "UP";
      down = "DOWN";
      left = "LEFT";
      right = "RIGHT";
      pageup = "PAGE_UP";
      pagedown = "PAGE_DOWN";
      home = "HOME";
      end = "END";
      comma = "comma";
      period = "period";
      slash = "slash";
      question = "question";
      backslash = "backslash";
      semicolon = "semicolon";
      apostrophe = "apostrophe";
      grave = "grave";
      minus = "minus";
      equal = "equal";
      plus = "plus";
      bracketleft = "bracketleft";
      bracketright = "bracketright";
      print = "PRINT";
    };
  };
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
        formatter = format { inherit modKey; };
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
            key = format { inherit modKey; } c;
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
          raw = format { inherit modKey; } c;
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

in
{
  inherit
    format
    mkHyprlandLuaBinds
    mkHyprlandBinds
    ;
}
