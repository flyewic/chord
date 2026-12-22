{
  fails = expr: !(builtins.tryEval (builtins.deepSeq expr expr)).success;

  sampleEditor = {
    paragraphUp = "ctrl+up";
    paragraphDown = "ctrl+down";
    hover = "alt+a";
    toggleSidebar = "ctrl+shift+b";
  };

  sampleTerminal = {
    copy = "ctrl+shift+c";
    paste = "ctrl+shift+v";
    splitRight = [
      "alt+n"
      "ctrl+shift+o"
    ];
    paneClose = "alt+x";
    tabPrev = "alt+bracketleft";
    zoomIn = "ctrl+plus";
  };

  sampleWm = {
    overview = [
      "mod+d"
      "mod+tab"
    ];
    closeWindow = "mod+q";
    focusLeft = [
      "mod+left"
      "mod+h"
    ];
    workspaceNext = "mod+u";
    exec = [
      {
        key = "mod+return";
        cmd = [ "foot" ];
        desc = "Open Terminal";
      }
      {
        key = "audio_up";
        cmd = [
          "noctalia"
          "msg"
          "volume-up"
          "3"
        ];
        locked = true;
        repeat = true;
      }
      {
        key = "mod+shift+s";
        cmd = [
          "sh"
          "-c"
          "echo hello world"
        ];
      }
    ];
  };
}
