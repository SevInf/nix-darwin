{ lib, vimUtils }:

vimUtils.buildVimPlugin {
  pname = "code-explain";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = ./plugin;
  };

  meta = {
    description = "Neovim command that opens a file and highlights a line range for code walkthroughs";
    platforms = lib.platforms.unix;
  };
}
