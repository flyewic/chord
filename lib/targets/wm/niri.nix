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
    name = "niri";
    sep = "+";
    modMap = {
      mod = "Mod";
      super = "Super";
      ctrl = "Ctrl";
      alt = "Alt";
      shift = "Shift";
    };
    upperAlpha = true;
    upperFn = true;
    strictSpecialKeys = true;
    keyMap = xkbMediaKeys // {
      return = "Return";
      enter = "Return";
      space = "Space";
      tab = "Tab";
      escape = "Escape";
      backspace = "BackSpace";
      delete = "Delete";
      up = "Up";
      down = "Down";
      left = "Left";
      right = "Right";
      pageup = "Page_Up";
      pagedown = "Page_Down";
      home = "Home";
      end = "End";
      comma = "Comma";
      period = "Period";
      slash = "Slash";
      question = "Question";
      backslash = "Backslash";
      semicolon = "Semicolon";
      apostrophe = "Apostrophe";
      grave = "Grave";
      minus = "Minus";
      equal = "Equal";
      plus = "Plus";
      bracketleft = "BracketLeft";
      bracketright = "BracketRight";
      print = "Print";
    };
  };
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
        formatter = format { inherit modKey; };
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
              key = format { inherit modKey; } c;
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

in
{
  inherit
    format
    mkNiriBinds
    ;
}
