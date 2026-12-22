{ lib
, stdenvNoCC
, fetchFromGitHub
, coreutils
, gnugrep
, gnused
, cups
, ghostscript
}:

# OKI Data CUPS drivers (PPDs + shell filters), as packaged by Debian
# (printer-driver-oki). Usage on NixOS:
#   services.printing.drivers = [ pkgs.printer-driver-oki ];
stdenvNoCC.mkDerivation {
  pname = "printer-driver-oki";
  version = "0-unstable-2023-04-15";

  src = fetchFromGitHub {
    owner = "rbalint";
    repo = "printer-driver-oki";
    rev = "9f48d5a6c5938126a5aa91a902668aa877c3c22b";
    hash = "sha256-IEJr47QkKImd0UxLSXTFASIuu2r6Pd861Dsvy434CKk=";
  };

  dontBuild = true;

  # The filters hard-code FHS paths for every tool they call.
  postPatch = ''
    for f in filters/*; do
      substituteInPlace "$f" \
        --replace-quiet "/bin/rm"  "${coreutils}/bin/rm" \
        --replace-quiet '"/bin/cat"'      '"${coreutils}/bin/cat"' \
        --replace-quiet '"/usr/bin/cut"'  '"${coreutils}/bin/cut"' \
        --replace-quiet '"/bin/echo"'     '"${coreutils}/bin/echo"' \
        --replace-quiet '"/bin/mktemp"'   '"${coreutils}/bin/mktemp"' \
        --replace-quiet '"/usr/bin/sort"' '"${coreutils}/bin/sort"' \
        --replace-quiet '"/usr/bin/tr"'   '"${coreutils}/bin/tr"' \
        --replace-quiet '"/bin/grep"'     '"${gnugrep}/bin/grep"' \
        --replace-quiet '"/bin/sed"'      '"${gnused}/bin/sed"' \
        --replace-quiet '"/usr/bin/gs"'   '"${ghostscript}/bin/gs"' \
        --replace-quiet '"/usr/lib/cups/filter/rastertohp"' '"${cups}/lib/cups/filter/rastertohp"' \
        --replace-quiet "PATH=/bin:/usr/sbin:/usr/bin" "PATH=${lib.makeBinPath [ coreutils gnugrep gnused ghostscript ]}"
    done
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/cups/filter
    make install PREFIX=$out
    # CUPS (and NixOS hardware.printers model = "okidata/...") looks for PPDs only under share/cups/model.
    mkdir -p $out/share/cups/model
    ln -s ../../ppd/okidata $out/share/cups/model/okidata
    runHook postInstall
  '';

  meta = {
    description = "OKI Data CUPS printer drivers (PPDs and filters), incl. MC361/MC561";
    homepage = "https://github.com/rbalint/printer-driver-oki";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
  };
}
