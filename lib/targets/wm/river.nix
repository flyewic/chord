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
    name = "river";
    modMap = {
      super = "Super";
      ctrl = "Control";
      alt = "Alt";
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
      pageup = "Page_Up";
      pagedown = "Page_Down";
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
    join = { mods, key, ... }: {
      mods = if mods == [ ] then "None" else lib.concatStringsSep "+" mods;
      inherit key;
    };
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
        formatter = format { inherit modKey; };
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
                k = format { inherit modKey; } c;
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

in
{
  inherit
    format
    mkRiverctlBinds
    ;
}
