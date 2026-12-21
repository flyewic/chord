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
    name = "umbriel";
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
        formatter = format { inherit modKey; };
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
            key = format { inherit modKey; } c;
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

in
{
  inherit
    format
    mkUmbrielKeybinds
    ;
}
