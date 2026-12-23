{stdenv, inputs, ...}:
stdenv.mkDerivation (finalAttrs: {
  pname = "pawprint";
  version = inputs.pawprint.shortRev;
  src = inputs.pawprint;
  makeFlags = [ "PREFIX=$(out)" "CC=${stdenv.cc.targetPrefix}cc" ];
})
