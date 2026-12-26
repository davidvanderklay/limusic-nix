{
  appimageTools,
  fetchurl,
  glib-networking,
  symlinkJoin,
}:

let
  version = "2.0.0-beta.6";
  src = fetchurl {
    url = "https://github.com/SimoHypers/limusic/releases/download/native-v${version}/limusic_${version}_amd64.AppImage";
    hash = "sha256-ZkLK5VUgLQpYxhhnY/M6SBgMrHcVkDZgrQ4I4MZCbLw=";
  };
  contents = appimageTools.extract {
    pname = "limusic-beta";
    inherit version src;
  };
  runtime = appimageTools.wrapAppImage {
    pname = "limusic-beta";
    inherit version contents;

    # The 2.0 AppImage bundles no libraries, unlike 1.x.
    extraPkgs = appimagePkgs: with appimagePkgs; [
      libsoup_3
      mpv-unwrapped
      webkitgtk_4_1
    ];

    # The host's GIO modules may need a newer glibc than the sandbox has, which
    # leaves the sign-in window without TLS.
    profile = ''
      export GIO_EXTRA_MODULES=${glib-networking}/lib/gio/modules
    '';
  };
in
symlinkJoin {
  name = "limusic-beta-${version}";
  paths = [ runtime ];

  # Named apart from the stable package so both can be installed together.
  postBuild = ''
    install -Dm444 ${contents}/limusic-native.desktop \
      $out/share/applications/limusic-native.desktop
    substituteInPlace $out/share/applications/limusic-native.desktop \
      --replace-fail 'Exec=limusic-native' 'Exec=limusic-beta' \
      --replace-fail 'Name=Limusic' 'Name=Limusic Beta'

    install -Dm444 ${contents}/limusic-native.png \
      $out/share/icons/hicolor/256x256/apps/limusic-native.png
  '';
}
