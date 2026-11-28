{
  sway-unwrapped, # sway from nixpkgs which will be overridden

  # dependencies
  glslang,
  hwdata,
  lua54Packages,
  vulkan-loader,
  xwayland,
  seatd,
  lcms,
  libdisplay-info,
  libxcb-render-util,
  libxcb-errors,
  libliftoff,
  libgbm,
  readline,

  src, # source of scroll, supplied on our own
}:
sway-unwrapped.overrideAttrs (old: {
  inherit src;
  pname = "scroll-unwrapped";
  meta.mainProgram = "scroll";

  mesonFlags = old.mesonFlags ++ [
    "-Dc_args=-Wno-error=maybe-uninitialized"
  ];

  passthru.providedSessions = [ "scroll" ];
  patches = [ ];

  nativeBuildInputs = old.nativeBuildInputs ++ [
    glslang
    lcms
    hwdata
    libliftoff
  ];

  buildInputs = old.buildInputs ++ [
    lua54Packages.lua
    vulkan-loader
    xwayland
    seatd
    lcms
    libdisplay-info
    libxcb-render-util
    libxcb-errors
    libliftoff
    libgbm
    readline
  ];
})
