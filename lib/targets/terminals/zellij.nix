{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords formatChord;
  inherit (common) assertUniqueBy assertUniqueKeys expandActions;
  zellijTable = {
    splitRight = ''NewPane "Right";'';
    splitDown = ''NewPane "Down";'';
    paneClose = "CloseFocus;";
    paneZoom = "ToggleFocusFullscreen;";
    focusLeft = ''MoveFocus "Left";'';
    focusDown = ''MoveFocus "Down";'';
    focusUp = ''MoveFocus "Up";'';
    focusRight = ''MoveFocus "Right";'';
    tabNew = "NewTab;";
    tabClose = "CloseTab;";
    tabNext = "GoToNextTab;";
    tabPrev = "GoToPreviousTab;";
    search = ''SwitchToMode "EnterSearch";'';
  };

  mkZellijKdl =
    {
      terminal ? { },
      modKey ? "super",
    }:
    let
      entries = assertUniqueKeys "zellij" (expandActions {
        format = "zellij";
        inherit modKey;
        actions = terminal;
        table = zellijTable;
      });
      lines = map (e: "bind ${builtins.toJSON e.key} { ${e.spec} }") entries;
    in
    if lines == [ ] then
      ""
    else
      ''
        keybinds {
            shared_except "locked" {
        ${lib.concatStringsSep "\n" lines}
            }
        }
      '';

in
{
  inherit
    mkZellijKdl
    ;
}
