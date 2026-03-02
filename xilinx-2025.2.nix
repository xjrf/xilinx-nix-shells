# Xilinx Vivado/Vitis 2025.2 Development Environment
#
# Usage:
#   nix-shell ./xilinx-2025.2.nix
#
# Requirements:
#   - dialout group: Serial port access (minicom, screen, picocom)
#   - plugdev group: USB/JTAG device access
#
# Setup:
#   1. Add user to groups:
#      sudo usermod -aG dialout,plugdev $USER
#      (then log out and log back in)
#
#   2. Install JTAG udev rules (optional):
#      install-jtag-rules
#
# Features:
#   - Full Vivado/Vitis runtime support
#   - JTAG hardware access via libusb
#   - Serial port communication tools
#   - Skips device detection during installation (XILINX_SKIP_DEVICE_DETECT=1)

{
  pkgs ? import <nixpkgs> { },
}:

(pkgs.buildFHSEnv {
  name = "xilinx-env";

  targetPkgs =
    pkgs: with pkgs; [
      # Utilities
      bash
      coreutils
      util-linux
      which
      findutils
      gnugrep
      gnused
      gawk
      file
      unzip
      nettools

      # Installer dependencies (optional)
      perl
      python3
      tcl
      tk

      # X11 and graphics dependencies
      xorg.libX11
      xorg.libXext
      xorg.libXrender
      xorg.libXtst
      xorg.libXi
      xorg.libXft
      xorg.libxcb
      xorg.libSM
      xorg.libICE
      xorg.libXrandr
      xorg.libXcomposite
      xorg.libXcursor
      xorg.libXdamage
      xorg.libXfixes
      xorg.libXScrnSaver
      libxkbfile

      # OpenGL support
      libGL
      libGLU
      mesa
      mesa.drivers
      libgbm

      # GUI libraries
      freetype
      fontconfig
      cairo
      pango
      gdk-pixbuf
      gtk3
      gtk2
      glib
      pixman
      nss
      nspr
      atk
      cups
      libdrm
      libxkbcommon
      alsa-lib

      # System libraries
      openssl
      openssl_3
      ncurses5
      ncurses
      glibc
      stdenv.cc.cc

      # USB and hardware access (JTAG support)
      libusb1
      libusb-compat-0_1
      libudev0-shim
      systemd

      # Serial port utilities
      minicom
      screen
      picocom

      # Additional libraries
      zlib
      libuuid
      libxcrypt-legacy
      libpng
      libjpeg
      libtiff
      expat
      dbus
      protobuf
      libyaml

      # Development tools
      gnumake
      gcc
      git
      graphviz
      boost
    ];

  multiPkgs =
    pkgs: with pkgs; [
      # 32-bit library support
      zlib
      libusb1
      ncurses5
    ];

  profile = ''
        # Create /bin/bash symlink for Xilinx scripts (run as root outside FHS)
        if [ ! -e /bin/bash ]; then
          echo "⚠️  /bin/bash not found. Run: sudo ln -sf /run/current-system/sw/bin/bash /bin/bash" >&2
        fi

        # Check group membership for device access
        if ! groups | grep -q dialout; then
          echo "⚠️  Not in 'dialout' group. Run: sudo usermod -aG dialout $USER && re-login" >&2
        fi

        if ! groups | grep -q plugdev; then
          echo "⚠️  Not in 'plugdev' group. Run: sudo usermod -aG plugdev $USER && re-login" >&2
        fi

        # Function to install JTAG udev rules
        install-jtag-rules() {
          echo "Installing Xilinx JTAG udev rules..."
          cat > /tmp/52-xilinx-ftdi-usb.rules <<'EOF'
    # Xilinx JTAG device udev rules
    # Installation:
    #   sudo cp 52-xilinx-ftdi-usb.rules /etc/udev/rules.d/
    #   sudo udevadm control --reload-rules
    #   sudo udevadm trigger

    # Digilent devices
    ATTR{idVendor}=="1443", MODE:="666"
    ACTION=="add", ATTR{idVendor}=="1443", RUN+="/sbin/modprobe ftdi_sio" RUN+="/bin/sh -c '/bin/echo 1443 %s{idProduct} > /sys/bus/usb-serial/drivers/ftdi_sio/new_id'"

    # Xilinx Platform Cable USB II
    ATTR{idVendor}=="03fd", ATTR{idProduct}=="0008", MODE="666"
    ATTR{idVendor}=="03fd", ATTR{idProduct}=="0007", MODE="666"
    ATTR{idVendor}=="03fd", ATTR{idProduct}=="0009", MODE="666"
    ATTR{idVendor}=="03fd", ATTR{idProduct}=="000d", MODE="666"
    ATTR{idVendor}=="03fd", ATTR{idProduct}=="000f", MODE="666"
    ATTR{idVendor}=="03fd", ATTR{idProduct}=="0013", MODE="666"
    ATTR{idVendor}=="03fd", ATTR{idProduct}=="0015", MODE="666"

    # Future Technology Devices International (FTDI)
    ATTR{idVendor}=="0403", ATTR{idProduct}=="6001", MODE="666"
    ATTR{idVendor}=="0403", ATTR{idProduct}=="6010", MODE="666"
    ATTR{idVendor}=="0403", ATTR{idProduct}=="6011", MODE="666"
    ATTR{idVendor}=="0403", ATTR{idProduct}=="6014", MODE="666"
    EOF
          sudo cp /tmp/52-xilinx-ftdi-usb.rules /etc/udev/rules.d/
          sudo udevadm control --reload-rules
          sudo udevadm trigger
          rm /tmp/52-xilinx-ftdi-usb.rules
          echo "✓ JTAG udev rules installed successfully"
          echo "  Unplug and replug your JTAG device to apply changes"
        }

        export -f install-jtag-rules
  '';

  runScript = pkgs.writeScript "xilinx-shell-wrapper" ''
        #!${pkgs.bash}/bin/bash
        export LIBRARY_PATH=/usr/lib
        export LD_LIBRARY_PATH=/usr/lib:/opt/xilinx-2025.2/2025.2/Vivado/lib/lnx64.o:/opt/xilinx-2025.2/2025.2/Vitis/lib/lnx64.o:/opt/xilinx-2025.2/2025.2/Vitis/tps/lnx64/lib
        export C_INCLUDE_PATH=/usr/include
        export CPLUS_INCLUDE_PATH=/usr/include
        export CMAKE_LIBRARY_PATH=/usr/lib
        export CMAKE_INCLUDE_PATH=/usr/include
        export XILINX_SKIP_DEVICE_DETECT=1

        # Force X11 backend for GTK/Java GUI (Vivado crashes under Wayland)
        export GDK_BACKEND=x11
        export _JAVA_AWT_WM_NONREPARENTING=1
        unset WAYLAND_DISPLAY

        # Create temporary bashrc that sets prompt
        BASHRC_TEMP=$(mktemp /tmp/.xilinx-bashrc.XXXXXX)
        trap "rm -f $BASHRC_TEMP" EXIT

        cat > "$BASHRC_TEMP" << 'BASHRC_EOF'
    # Source system bashrc if it exists
    [ -f /etc/bash.bashrc ] && . /etc/bash.bashrc
    [ -f ~/.bashrc ] && . ~/.bashrc

    # Override prompt
    export PS1='\[\033[1;32m\][xilinx-shell]\[\033[0m\] \[\033[1;34m\]\w\[\033[0m\]\$ '
    BASHRC_EOF

        exec bash --rcfile "$BASHRC_TEMP"
  '';
}).env
