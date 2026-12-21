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
    name = "sway";
    sep = "+";
    modMap = {
      super = "Mod4";
      ctrl = "Ctrl";
      alt = "Mod1";
      shift = "Shift";
    };
    upperFn = true;
    strictSpecialKeys = true;
    keyMap = xkbMediaKeys // {
      return = "Return";
      enter = "Return";
      space = "space";
      tab = "Tab";
      escape = "Escape";
      backspace = "BackSpace";
      delete = "Delete";
      up = "Up";
      down = "Down";
      left = "Left";
      right = "Right";
      pageup = "Prior";
      pagedown = "Next";
      home = "Home";
      end = "End";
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
      print = "Print";
    };
  };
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
        formatter = format { inherit modKey; };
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
              key = format { inherit modKey; } c;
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
    format
    mkSwayBinds
    ;
}
