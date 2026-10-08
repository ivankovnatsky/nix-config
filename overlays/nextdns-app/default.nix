{
  lib,
  stdenvNoCC,
  fetchurl,
  undmg,
}:
stdenvNoCC.mkDerivation rec {
  pname = "nextdns-app";
  version = "2.1.4";

  # https://nextdns.io/download/macos/stable redirects here
  src = fetchurl {
    url = "https://storage.googleapis.com/nextdns_macos/NextDNS-${version}.dmg";
    hash = "sha256-rnCp457OimmejRVGyBTK7LeFbBsNmLA0MQHCiJIE9sQ=";
  };

  nativeBuildInputs = [ undmg ];
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -R *.app $out/Applications/
    runHook postInstall
  '';

  meta = with lib; {
    description = "NextDNS macOS app";
    homepage = "https://nextdns.io";
    license = licenses.unfree;
    platforms = platforms.darwin;
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };
}
