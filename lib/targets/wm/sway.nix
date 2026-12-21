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
    mkSwayBinds
    ;
}
