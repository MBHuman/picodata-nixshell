{ pkgs ? import <nixpkgs> { } }:

let
  python = pkgs.python311;
  pythonEnv = python.withPackages (ps: with ps; [
    pip
    setuptools
    wheel
    virtualenv
    # For testing / pytest
    pytest
    pytest-xdist
    # Optional: debugging
    ipdb
  ]);
in

pkgs.mkShell {
  name = "picodata-dev-shell";

  buildInputs = with pkgs; [
    # Core build tools
    rustup             # Install Rust/Cargo via rustup (preferred)
    cmake
    gcc
    gnumake
    git
    patch
    curl
    pkg-config
    libxcrypt
    autoconf
    automake
    libtool
    c-ares

    # Static linking support
    stdenv.cc.cc.lib   # libstdc++

    # Optional Web UI build
    nodejs_20          # or nodejs_18 / nodejs_latest
    yarn

    # Python environment for integration tests
    pythonEnv

    # Optional dependencies for dynamic_build
    openssl
    readline
    zlib
    zstd
    libyaml
    icu
    icu.dev
    openldap
  ];

  # Environment variables
  shellHook = ''
    export RUSTUP_HOME=$HOME/.rustup
    export CARGO_HOME=$HOME/.cargo
    export PATH=$CARGO_HOME/bin:$PATH
    export LDFLAGS="-L${pkgs.libxcrypt}/lib -L${pkgs.icu}/lib $LDFLAGS"
    export CFLAGS="-I${pkgs.libxcrypt}/include -I${pkgs.icu.dev}/include $CFLAGS"
    export NIX_LDFLAGS="-L${pkgs.libxcrypt}/lib -lcrypt -L${pkgs.icu}/lib -licuuc -licudata $NIX_LDFLAGS"
    export RUSTFLAGS="-L ${pkgs.libxcrypt}/lib -L ${pkgs.icu}/lib $RUSTFLAGS"
    export PKG_CONFIG_PATH="${pkgs.icu.dev}/lib/pkgconfig:$PKG_CONFIG_PATH"

    echo "▶ Picodata dev environment loaded"
    echo "   Rust via rustup is available. Run:"
    echo "       rustup toolchain install stable"
  '';
}
