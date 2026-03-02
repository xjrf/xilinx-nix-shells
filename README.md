# Xilinx Vivado/Vitis Nix Shells

Nix-shell environments for running Vivado/Vitis on NixOS. This repository does not include any Xilinx installers or binaries.

## Supported Versions
- Vivado/SDK 2018.3
- Vivado/Vitis 2025.2

Note: Other versions likely work as well, but you may need to adjust install paths and `LD_LIBRARY_PATH`.

## Usage
- 2018.3: `nix-shell ./xilinx-2018.3.nix`
- 2025.2: `nix-shell ./xilinx-2025.2.nix`

## Install Paths
The scripts assume the following locations:
- 2018.3: `/opt/xilinx-2018.3/Vivado/2018.3` and `/opt/xilinx-2018.3/SDK/2018.3`
- 2025.2: `/opt/xilinx-2025.2/2025.2/Vivado` and `/opt/xilinx-2025.2/2025.2/Vitis`

If your install paths differ, edit `LD_LIBRARY_PATH` in the corresponding `.nix` file.

## Device Access and Rules
- Add your user to the `dialout` and `plugdev` groups
- Run `install-jtag-rules` inside the shell to install JTAG udev rules

Example:
```
sudo usermod -aG dialout,plugdev $USER
```

## Wayland Note
The shell forces X11 environment variables to avoid Vivado crashes under Wayland.

## License
MIT
