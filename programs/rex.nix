{ lib, ... }:

{
  targets.darwin.defaults."com.superlogical.rex" = {
    "Workspace.terminalFontName" = "FiraCode Nerd Font Mono";
    "Workspace.terminalFontPointSize" = 16.0;
    "Workspace.terminalAllowsLigatures" = true;
    "Workspace.terminalSmoothScrolling" = true;
    "Workspace.tabStyle" = "vertical";
    "Workspace.tabIconTintMode" = "off";
    "Workspace.sidebarPosition" = "left";
    "Workspace.interfaceStyle" = "useTheme";
    "Workspace.inactivePaneFadeMode" = "both";
    "Workspace.lightThemeID" = "merino-light";
    "Workspace.darkThemeID" = "custom-BBDD9B2D-195C-4A9F-BAB0-046393873FD5";
    "Workspace.darkUsesExtendedThemePalette" = true;
  };

  home.activation.importRexTheme = lib.hm.dag.entryBetween [ "setDarwinDefaults" ] [ "writeBoundary" ] ''
    run /usr/bin/defaults import com.superlogical.rex ${../files/rex/themes.plist}
  '';
}
