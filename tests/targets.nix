{
  lib,
  chordLib,
  fixtures,
}:
let
  inherit (chordLib) targets;
  inherit (fixtures) sampleEditor sampleTerminal sampleWm;
in
{
  testEditorTargets = {
    expr =
      let
        zed = targets.mkZedKeymap { editor = sampleEditor; };
        nvim = targets.mkNeovimLua { editor = sampleEditor; };
        vsc = targets.mkVscodeKeybindings { editor = sampleEditor; };
        helix = targets.mkHelixKeys { editor = sampleEditor; };
        vscParaUp = lib.findFirst (e: e.key == "ctrl+up") { } vsc;
      in
      {
        zedContexts = map (e: e.context) zed;
        zedHover = (lib.findFirst (e: e.context == "Editor") { } zed).bindings."alt-a";
        zedParaUp = (lib.findFirst (e: e.context == "Editor") { } zed).bindings."ctrl-up";
        nvimHasHover = lib.hasInfix ''"<A-a>", vim.lsp.buf.hover'' nvim;
        nvimHasParaUp = lib.hasInfix ''"<C-Up>", "{"'' nvim;
        vscParaUpArgs = vscParaUp.args.to;
        helixHover = helix.normal."A-a";
      };
    expected = {
      zedContexts = [
        "Workspace"
        "Editor"
      ];
      zedHover = "editor::Hover";
      zedParaUp = "editor::MoveToStartOfParagraph";
      nvimHasHover = true;
      nvimHasParaUp = true;
      vscParaUpArgs = "prevBlankLine";
      helixHover = "hover";
    };
  };

  testTerminalAndWmTargets = {
    expr =
      let
        ghostty = targets.mkGhosttyKeybinds { terminal = sampleTerminal; };
        kitty = targets.mkKittyKeybinds { terminal = sampleTerminal; };
        alacritty = targets.mkAlacrittyKeybinds { terminal = sampleTerminal; };
        foot = targets.mkFootKeybinds { terminal = sampleTerminal; };
        zellij = targets.mkZellijKdl { terminal = sampleTerminal; };
        herdr = targets.mkHerdrKeys {
          terminal = sampleTerminal;
          extraGlobal."ctrl+p" = "mod.open:bar";
        };
        umbriel = targets.mkUmbrielKeybinds { wm = sampleWm; };
        niri = targets.mkNiriBinds { wm = sampleWm; };
        hyprLua = targets.mkHyprlandLuaBinds { wm = sampleWm; };
        hyprConf = targets.mkHyprlandBinds { wm = sampleWm; };
        river = targets.mkRiverctlBinds { wm = sampleWm; };
        sway = targets.mkSwayBinds { wm = sampleWm; };
      in
      {
        ghosttyHasBracket = builtins.elem "alt+bracket_left=previous_tab" ghostty;
        kittySplit = kitty."alt+n";
        alacrittyCount = builtins.length alacritty;
        footCopy = foot.clipboard-copy;
        zellijHasSplit = lib.hasInfix ''bind "Alt n" { NewPane "Right"; }'' zellij;
        herdrExtra = herdr.global."ctrl-p";
        herdrCopy = herdr.terminal."ctrl-shift-c";
        umbrielHasHeader = lib.hasPrefix "[keybinds]\n" umbriel;
        umbrielQuotesCmd = lib.hasInfix "spawn sh -c 'echo hello world'" umbriel;
        niriHasSpawn = lib.hasInfix ''Mod+Return hotkey-overlay-title="Open Terminal" repeat=false { spawn "foot"; }'' niri;
        hyprLuaFocusRepeats = lib.hasInfix ''hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }), { repeating = true })'' hyprLua;
        hyprConfAudioBindel = builtins.length hyprConf.bindel;
        riverHasAudioLocked = lib.hasInfix "riverctl map -repeat locked None XF86AudioRaiseVolume spawn" river;
        riverHasAudioNormal = lib.hasInfix "riverctl map -repeat normal None XF86AudioRaiseVolume spawn" river;
        swayHasAudio = lib.hasInfix "bindsym --locked XF86AudioRaiseVolume exec noctalia msg volume-up 3" sway;
      };
    expected = {
      ghosttyHasBracket = true;
      kittySplit = "launch --location=vsplit";
      alacrittyCount = 3;
      footCopy = "Control+Shift+c";
      zellijHasSplit = true;
      herdrExtra = "mod.open:bar";
      herdrCopy = "terminal.copy";
      umbrielHasHeader = true;
      umbrielQuotesCmd = true;
      niriHasSpawn = true;
      hyprLuaFocusRepeats = true;
      hyprConfAudioBindel = 1;
      riverHasAudioLocked = true;
      riverHasAudioNormal = true;
      swayHasAudio = true;
    };
  };
}
