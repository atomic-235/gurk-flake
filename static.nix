{
  pkgs,
  ...
}:

# Built by CI, not by consumers: the resulting binary is published as the
# release asset that package.nix fetches.
let
  data = builtins.fromJSON (builtins.readFile ./version.json);

  # sqlite's pkg-config links zlib but omits its search path; add it so proc
  # macros and the final static link can resolve -lz. Also guard sqlcipher's
  # postInstall, which assumes dynamic libraries exist.
  sqlite = pkgs.pkgsStatic.sqlite.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      substituteInPlace $out/lib/pkgconfig/sqlite3.pc \
        --replace-fail "Libs.private:  -lz" "Libs.private: -L${pkgs.pkgsStatic.zlib}/lib -lz"
    '';
  });

  sqlcipher = pkgs.pkgsStatic.sqlcipher.overrideAttrs (_old: {
    postInstall = ''
      mv $out/bin/{sqlite3,sqlcipher}
      mkdir -p $out/include/sqlcipher
      mv $out/include/sqlite3.h $out/include/sqlcipher/sqlite3.h
      mv $out/include/sqlite3ext.h $out/include/sqlcipher/sqlite3ext.h
      mv $out/lib/lib{sqlite3,sqlcipher}.a
      mv $out/lib/pkgconfig/{sqlite3,sqlcipher}.pc
      substituteInPlace $out/lib/pkgconfig/sqlcipher.pc \
        --replace-fail "-lsqlite3" "-lsqlcipher" \
        --replace-fail "-lz" "-L${pkgs.pkgsStatic.zlib}/lib -lz -lcrypto" \
        --replace-fail "includedir}" "includedir}/sqlcipher"
    '';
  });
in
(
  pkgs.pkgsStatic.gurk-rs.override {
    inherit sqlcipher sqlite;
  }
).overrideAttrs (old: {
  version = data.version;

  src = pkgs.fetchFromGitHub {
    owner = "boxdot";
    repo = "gurk-rs";
    tag = "v${data.version}";
    hash = data.srcHash;
  };

  patches = [ ./modal-keybindings.patch ];

  # sqlite's pkg-config links zlib; make sure the static build has it.
  buildInputs = old.buildInputs ++ [ pkgs.pkgsStatic.zlib ];

  env = (old.env or { }) // {
    NIX_LDFLAGS = "-L${pkgs.pkgsStatic.zlib}/lib";
  };

  # Static build only ships the release binary; run the test suite in the
  # regular build instead.
  doCheck = false;
})
