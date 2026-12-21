# Terminal and multiplexer keymap target generators (Ghostty, Kitty, Alacritty, Foot, Herdr, Zellij).
{
  lib,
  chords,
  common,
}:
let
  inherit (chords) normalizeChords formatChord;
  inherit (common) assertUniqueBy assertUniqueKeys expandActions;
  # ---------- Terminals & Multiplexers ----------

  ghosttyTable = {
    copy = "copy_to_clipboard";
    paste = "paste_from_clipboard";
    splitRight = "new_split:right";
    splitDown = "new_split:down";
    paneClose = "close_surface";
    paneZoom = "toggle_split_zoom";
    focusLeft = "goto_split:left";
    focusDown = "goto_split:bottom";
    focusUp = "goto_split:top";
    focusRight = "goto_split:right";
    tabNew = "new_tab";
    tabClose = "close_tab";
    tabNext = "next_tab";
    tabPrev = "previous_tab";
    zoomIn = "increase_font_size:1";
    zoomOut = "decrease_font_size:1";
    zoomReset = "reset_font_size";
    scrollPageUp = "scroll_page_up";
    scrollPageDown = "scroll_page_down";
    clearScrollback = "clear_screen";
    newWindow = "new_window";
  };

  mkGhosttyKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? [ ],
    }:
    let
      entries = assertUniqueKeys "ghostty" (expandActions {
        format = "ghostty";
        inherit modKey;
        actions = terminal;
        table = ghosttyTable;
      });
    in
    (map (e: "${e.key}=${e.spec}") entries) ++ extraBindings;

  kittyTable = {
    copy = "copy_to_clipboard";
    paste = "paste_from_clipboard";
    splitRight = "launch --location=vsplit";
    splitDown = "launch --location=hsplit";
    paneClose = "close_window";
    paneZoom = "toggle_layout stack";
    focusLeft = "neighboring_window left";
    focusDown = "neighboring_window bottom";
    focusUp = "neighboring_window top";
    focusRight = "neighboring_window right";
    paneSwapLeft = "move_window left";
    paneSwapDown = "move_window bottom";
    paneSwapUp = "move_window top";
    paneSwapRight = "move_window right";
    tabNew = "new_tab";
    tabClose = "close_tab";
    tabNext = "next_tab";
    tabPrev = "previous_tab";
    zoomIn = "change_font_size all +1.0";
    zoomOut = "change_font_size all -1.0";
    zoomReset = "change_font_size all 0";
    search = "show_scrollback";
    scrollPageUp = "scroll_page_up";
    scrollPageDown = "scroll_page_down";
    clearScrollback = "clear_terminal scrollback active";
    newWindow = "new_os_window";
  };

  mkKittyKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? { },
    }:
    let
      entries = assertUniqueKeys "kitty" (expandActions {
        format = "kitty";
        inherit modKey;
        actions = terminal;
        table = kittyTable;
      });
    in
    (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) entries)) // extraBindings;

  mkKittyMapList = args: lib.mapAttrsToList (k: v: "${k} ${v}") (mkKittyKeybinds args);

  alacrittyTable = {
    copy = "Copy";
    paste = "Paste";
    zoomIn = "IncreaseFontSize";
    zoomOut = "DecreaseFontSize";
    zoomReset = "ResetFontSize";
    search = "SearchForward";
    scrollPageUp = "ScrollPageUp";
    scrollPageDown = "ScrollPageDown";
    clearScrollback = "ClearHistory";
    newWindow = "CreateNewWindow";
  };

  mkAlacrittyKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? [ ],
    }:
    let
      entries = assertUniqueBy (e: "${e.key.mods}|${e.key.key}") "alacritty" (expandActions {
        format = "alacritty";
        inherit modKey;
        actions = terminal;
        table = alacrittyTable;
      });
    in
    (map (
      e:
      {
        inherit (e.key) key;
        action = e.spec;
      }
      // lib.optionalAttrs (e.key.mods != "") { inherit (e.key) mods; }
    ) entries)
    ++ extraBindings;

  footTable = {
    copy = "clipboard-copy";
    paste = "clipboard-paste";
    zoomIn = "font-increase";
    zoomOut = "font-decrease";
    zoomReset = "font-reset";
    search = "search-start";
    scrollPageUp = "scrollback-up-page";
    scrollPageDown = "scrollback-down-page";
    newWindow = "spawn-terminal";
  };

  mkFootKeybinds =
    {
      terminal ? { },
      modKey ? "super",
      extraBindings ? { },
    }:
    let
      # Foot INI maps `<action> = <chord1> <chord2>`, and rejects duplicate chords across actions.
      _ = assertUniqueKeys "foot" (expandActions {
        format = "foot";
        inherit modKey;
        actions = terminal;
        table = footTable;
      });
      generated = builtins.seq _ (
        lib.filterAttrs (_: v: v != "") (
          lib.mapAttrs' (
            actionName: footAction:
            let
              chordsList = normalizeChords (terminal.${actionName} or null);
              formatted = map (formatChord {
                format = "foot";
                inherit modKey;
              }) chordsList;
            in
            lib.nameValuePair footAction (lib.concatStringsSep " " formatted)
          ) footTable
        )
      );
    in
    generated // extraBindings;

  herdrGlobalTable = {
    splitRight = "pane.split:right";
    splitDown = "pane.split:down";
    paneClose = "pane.close";
    paneZoom = "pane.zoom";
    focusLeft = "pane.go:left";
    focusDown = "pane.go:down";
    focusUp = "pane.go:up";
    focusRight = "pane.go:right";
    paneSwapLeft = "pane.swap:left";
    paneSwapDown = "pane.swap:down";
    paneSwapUp = "pane.swap:up";
    paneSwapRight = "pane.swap:right";
    tabNew = "tab.new";
    tabClose = "tab.close";
    tabNext = "tab.next";
    tabPrev = "tab.prev";
    zoomIn = "app.zoom_in";
    zoomOut = "app.zoom_out";
    zoomReset = "app.zoom_reset";
  };

  herdrTerminalTable = {
    copy = "terminal.copy";
    paste = "terminal.paste";
  };

  mkHerdrKeys =
    {
      terminal ? { },
      modKey ? "super",
      extraGlobal ? { },
      extraTerminal ? { },
    }:
    let
      globalEntries = assertUniqueKeys "herdr (global)" (expandActions {
        format = "herdr";
        inherit modKey;
        actions = terminal;
        table = herdrGlobalTable;
      });
      termEntries = assertUniqueKeys "herdr (terminal)" (expandActions {
        format = "herdr";
        inherit modKey;
        actions = terminal;
        table = herdrTerminalTable;
      });
      formatExtra = lib.mapAttrs' (
        k: v:
        lib.nameValuePair (formatChord {
          format = "herdr";
          inherit modKey;
        } k) v
      );
    in
    {
      global =
        (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) globalEntries))
        // (formatExtra extraGlobal);
      terminal =
        (builtins.listToAttrs (map (e: lib.nameValuePair e.key e.spec) termEntries))
        // (formatExtra extraTerminal);
    };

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
    mkGhosttyKeybinds
    mkKittyKeybinds
    mkKittyMapList
    mkAlacrittyKeybinds
    mkFootKeybinds
    mkHerdrKeys
    mkZellijKdl
    ;
}
