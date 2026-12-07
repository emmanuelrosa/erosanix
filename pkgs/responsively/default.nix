{
  lib,
  fetchurl,
  appimageTools,
}:

appimageTools.wrapType2 rec {
  pname = "responsively-app";
  version = "2.0.0"; #:version:#

  src = fetchurl {
    url = "https://github.com/responsively-org/responsively-app-releases/releases/download/v${version}/ResponsivelyApp-${version}.AppImage";
    sha256 = "0vqmdpzygxrcc75wfxqi730ckmzkc3kbj7zfj1f7jbw9lfcr9ab9"; #:hash:#
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };

  extraInstallCommands = ''
    install -m 444 -D ${appimageContents}/responsivelyapp.desktop $out/share/applications/responsivelyapp.desktop
    install -m 444 -D ${appimageContents}/usr/share/icons/hicolor/512x512/apps/responsivelyapp.png \
      $out/share/icons/hicolor/512x512/apps/responsivelyapp.png
    substituteInPlace $out/share/applications/responsivelyapp.desktop \
      --replace-fail 'Exec=AppRun' 'Exec=${pname}'
  '';

  meta = {
    description = "Modified web browser that helps in responsive web development";
    mainProgram = "responsively-app";
    homepage = "https://responsively.app/";
    changelog = "https://github.com/responsively-org/responsively-app/releases/tag/v${version}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ emmanuelrosa ];
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
