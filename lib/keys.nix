# Canonical modifier order, valid special key names, and shared XKB keymap fragments.
{
  validModifiers = [
    "mod"
    "super"
    "ctrl"
    "alt"
    "shift"
  ];

  modOrder = {
    mod = 0;
    super = 1;
    ctrl = 2;
    alt = 3;
    shift = 4;
  };

  validSpecialKeys = [
    "return"
    "enter"
    "space"
    "tab"
    "escape"
    "backspace"
    "delete"
    "up"
    "down"
    "left"
    "right"
    "pageup"
    "pagedown"
    "home"
    "end"
    "comma"
    "period"
    "slash"
    "question"
    "backslash"
    "semicolon"
    "apostrophe"
    "grave"
    "minus"
    "equal"
    "plus"
    "bracketleft"
    "bracketright"
    "print"
    "screenshot"
    "launch1"
    "audio_up"
    "audio_down"
    "audio_mute"
    "mic_mute"
    "media_play"
    "media_pause"
    "media_next"
    "media_prev"
    "brightness_up"
    "brightness_down"
  ];

  # Shared XF86 keysym names used by Wayland compositors (Umbriel, Niri, Hyprland, River, Sway).
  xkbMediaKeys = {
    screenshot = "XF86SelectiveScreenshot";
    launch1 = "XF86Launch1";
    audio_up = "XF86AudioRaiseVolume";
    audio_down = "XF86AudioLowerVolume";
    audio_mute = "XF86AudioMute";
    mic_mute = "XF86AudioMicMute";
    media_play = "XF86AudioPlay";
    media_pause = "XF86AudioPause";
    media_next = "XF86AudioNext";
    media_prev = "XF86AudioPrev";
    brightness_up = "XF86MonBrightnessUp";
    brightness_down = "XF86MonBrightnessDown";
  };

  # Shared literal punctuation keys used by editors and terminals (Zed, VS Code, Neovim, Helix, Herdr, Kitty, Zellij).
  literalPunctuationKeys = {
    comma = ",";
    period = ".";
    slash = "/";
    question = "?";
    backslash = "\\";
    semicolon = ";";
    apostrophe = "'";
    grave = "`";
    minus = "-";
    equal = "=";
    plus = "+";
    bracketleft = "[";
    bracketright = "]";
  };
}
