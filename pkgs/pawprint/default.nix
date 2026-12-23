{stdenv, inputs, ...}:
stdenv.mkDerivation (finalAttrs: {
  pname = "pawprint";
  version = inputs.pawprint.shortRev;
  src = inputs.pawprint;
  postPatch = ''
    substituteInPlace pawprint.c \
      --replace-fail "O_CREAT | O_WRONLY)" "O_CREAT | O_WRONLY, 0644)"
  '';
  makeFlags = [ "PREFIX=$(out)" "CC=${stdenv.cc.targetPrefix}cc" ];
})
