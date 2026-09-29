{ nvmSrc, pkgs }:
let
  # Upstream normally reads nvm-exec from the mutable data directory. Keep both
  # implementation files together in the store so fresh machines need no brew
  # symlinks in ~/.nvm, including for `nvm exec` and `nvm run`.
  nvmPackage = pkgs.runCommand "nvm-0.40.7" { nativeBuildInputs = [ pkgs.bash ]; } ''
    mkdir -p "$out"
    cp ${nvmSrc}/nvm.sh ${nvmSrc}/nvm-exec ${nvmSrc}/bash_completion ${nvmSrc}/LICENSE.md "$out/"
    chmod -R u+w "$out"
    substituteInPlace "$out/nvm.sh" \
      --replace-fail '"''${NVM_DIR}/nvm-exec"' "\"$out/nvm-exec\""
    patchShebangs "$out/nvm-exec"
  '';
in
''
  # Only the nvm implementation is immutable. Downloaded Node versions stay local.
  export NVM_DIR="''${NVM_DIR:-$HOME/.nvm}"
  nvm() {
    unset -f nvm
    mkdir -p "$NVM_DIR"
    . "${nvmPackage}/nvm.sh" --no-use
    nvm "$@"
  }
''
