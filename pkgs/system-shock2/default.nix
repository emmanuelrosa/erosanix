{ lib
, mkWindowsAppNoCC
, fetchurl
, wine
, makeDesktopItem
, makeDesktopIcon
, copyDesktopItems
, copyDesktopIcons
, zenity
, enableVulkan ? false
, graphicsDriver ? "prefer-wayland"
, gameDir ? "$HOME/Games/SystemShock225thAnni"
}:
let
  wineGameDir = "drive_c/SystemShock225thAnni";
  exePath = "$WINEPREFIX/${wineGameDir}/SystemShock2Remastered.exe";
in mkWindowsAppNoCC rec {
  inherit wine graphicsDriver enableVulkan;

  pname = "system-shock2";
  version = "unknown";
  wineArch = "win64";
  inhibitIdle = true;
  dontUnpack = true;
  enableMonoBootPrompt = false;
  nativeBuildInputs = [ copyDesktopItems copyDesktopIcons ];

  # src is not used at all.
  # This package only provides a launcher.
  # You must provide the game itself.
  src = ./.;

  fileMap = { 
    "${gameDir}" = wineGameDir; 
    "$HOME/.local/share/${pname}" = "drive_c/users/$USER/Saved Games/Nightdive Studios/System Shock 2 Remastered"; 
  };

  winAppInstall = ''
    mkdir -p "$WINEPREFIX/${wineGameDir}"
  '';

  winAppRun = ''
    if [ -f "${exePath}" ]
    then
      $WINE start /unix "${exePath}";
    else
      ${zenity}/bin/zenity --error --text "Could not find System Shock 2 Remastered installation at: ${gameDir}"
    fi
  '';

  installPhase = ''
    runHook preInstall

    ln -s $out/bin/.launcher $out/bin/${pname}

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = pname;
      exec = pname;
      icon = pname;
      desktopName = "System Shock 2 Remastered";
      categories = [ "Game" "RolePlaying" ];
    })
  ];

  desktopIcon = makeDesktopIcon {
    name = pname;
    src = ./systemshock2.ico;
    icoIndex = 0;
  };

  meta = with lib; {
    description = "It’s the year 2114 and as you awake from cryo sleep on the FTL ship Von Braun, you are unable to remember who or where you are… and something has gone terribly wrong.";
    homepage = "https://atari.com/products/system-shock-2-25th-anniversary-remaster";
    license = licenses.unfree;
    maintainers = with maintainers; [ emmanuelrosa ];
    platforms = [ "x86_64-linux" ];
  };
}

