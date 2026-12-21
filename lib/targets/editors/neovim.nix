{
  lib,
  chords,
  common,
}:
let
  inherit (chords) mkFormatter;
  inherit (chords.keys) literalPunctuationKeys xkbMediaKeys;
  inherit (common) assertUniqueKeys expandActions;

  format = mkFormatter {
    name = "neovim";
    modMap = {
      super = "D";
      ctrl = "C";
      alt = "A";
      shift = "S";
    };
    upperFn = true;
    strictSpecialKeys = true;
    keyMap = literalPunctuationKeys // {
      return = "CR";
      enter = "CR";
      space = "Space";
      tab = "Tab";
      escape = "Esc";
      backspace = "BS";
      delete = "Del";
      up = "Up";
      down = "Down";
      left = "Left";
      right = "Right";
      pageup = "PageUp";
      pagedown = "PageDown";
      home = "Home";
      end = "End";
    };
    join =
      {
        mods,
        key,
        c,
      }:
      if mods == [ ] && (chords.isAlphaNum c.key || builtins.stringLength key == 1) then
        key
      else
        "<${lib.concatStringsSep "-" (mods ++ [ key ])}>";
  };
  neovimTable = {
    paragraphUp = {
      modes = [
        "n"
        "v"
      ];
      rawRhs = "{";
      desc = "Jump to previous paragraph";
    };
    paragraphDown = {
      modes = [
        "n"
        "v"
      ];
      rawRhs = "}";
      desc = "Jump to next paragraph";
    };
    hover = {
      modes = [ "n" ];
      luaRhs = "vim.lsp.buf.hover";
      desc = "LSP hover";
    };
    gotoDefinition = {
      modes = [ "n" ];
      luaRhs = "vim.lsp.buf.definition";
      desc = "LSP goto definition";
    };
    findReferences = {
      modes = [ "n" ];
      luaRhs = "vim.lsp.buf.references";
      desc = "LSP references";
    };
    rename = {
      modes = [ "n" ];
      luaRhs = "vim.lsp.buf.rename";
      desc = "LSP rename";
    };
    codeAction = {
      modes = [
        "n"
        "v"
      ];
      luaRhs = "vim.lsp.buf.code_action";
      desc = "LSP code action";
    };
    format = {
      modes = [ "n" ];
      luaRhs = "function() vim.lsp.buf.format({ async = true }) end";
      desc = "Format buffer";
    };
    nextDiagnostic = {
      modes = [ "n" ];
      luaRhs = "function() vim.diagnostic.jump({ count = 1 }) end";
      desc = "Next diagnostic";
    };
    prevDiagnostic = {
      modes = [ "n" ];
      luaRhs = "function() vim.diagnostic.jump({ count = -1 }) end";
      desc = "Previous diagnostic";
    };
    save = {
      modes = [
        "n"
        "i"
      ];
      rawRhs = "<cmd>w<cr>";
      desc = "Save buffer";
    };
    splitRight = {
      modes = [ "n" ];
      rawRhs = "<cmd>vsplit<cr>";
      desc = "Split right";
    };
    splitDown = {
      modes = [ "n" ];
      rawRhs = "<cmd>split<cr>";
      desc = "Split down";
    };
    tabNext = {
      modes = [ "n" ];
      rawRhs = "<cmd>bnext<cr>";
      desc = "Next buffer";
    };
    tabPrev = {
      modes = [ "n" ];
      rawRhs = "<cmd>bprevious<cr>";
      desc = "Previous buffer";
    };
    tabClose = {
      modes = [ "n" ];
      rawRhs = "<cmd>bdelete<cr>";
      desc = "Close buffer";
    };
  };

  mkNeovimLua =
    {
      editor ? { },
      modKey ? "super",
      extraLua ? "",
    }:
    let
      entries = expandActions {
        formatter = format { inherit modKey; };
        actions = editor;
        table = neovimTable;
      };
      renderEntry =
        e:
        let
          modesLua = "{ ${lib.concatMapStringsSep ", " builtins.toJSON e.spec.modes} }";
          rhs = if e.spec ? luaRhs then e.spec.luaRhs else builtins.toJSON e.spec.rawRhs;
        in
        "vim.keymap.set(${modesLua}, ${builtins.toJSON e.key}, ${rhs}, { silent = true, desc = ${builtins.toJSON e.spec.desc} })";
      body = lib.concatStringsSep "\n" (map renderEntry entries);
    in
    lib.concatStringsSep "\n" (
      builtins.filter (s: s != "") [
        body
        extraLua
      ]
    );

in
{
  inherit
    format
    mkNeovimLua
    ;
}
