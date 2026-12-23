# Pluto SDR Yocto Workspace

Yocto workspace for the ADALM-PLUTO (Zynq XC7Z010). The workspace builds
`core-image-minimal` and the Pluto FIT firmware image.

Refer to [docs/Yocto_overview.md](docs/Yocto_overview.md) for the workspace
layout, layers, and phases.

## Quick start

Clone the workspace and its submodules:

```
git clone <workspace-url> pluto-yocto-wks
cd pluto-yocto-wks
git submodule update --init
```

Make the build directory (first time only):

```
. init_build.sh --init --dl_dir=<path> --sstate=<path> --tmpdir=<local path>
```

Start the build environment (each new shell):

```
. init_build.sh
```

Build the initramfs:

```
bitbake core-image-minimal
```

Build the FIT firmware image. The FIT image contains the ADI stock bitstream.
To use a different bitstream, set `PLUTO_BITSTREAM` in `build/conf/local.conf`
to the path of a `.bit` file:

```
bitbake pluto-fit
```

Output: `build/deploy/images/pluto/`

| File        | Use                                      |
| ----------- | ---------------------------------------- |
| `pluto.dfu` | DFU write or DFU RAM boot                |
| `pluto.frm` | Mass-storage update (stock ADI firmware) |
| `pluto.itb` | FIT image                                |

## Firmware in flash

The Pluto boots the FIT image from flash at power-on. To write a new image:

1. If the ADALM-UARTJTAG is connected, remove its JTAG BOOT jumper. The jumper blocks the flash.
2. On the Pluto, start the flash DFU mode:

   ```
   echo 3 > /sys/kernel/debug/zynq_rst/code && reboot
   ```

3. On the host, write the image. Then boot it:

   ```
   dfu-util -a firmware.dfu -D build/deploy/images/pluto/pluto.dfu
   dfu-util -a firmware.dfu -e
   ```

The write does not change the stored personalities. For a boot from RAM
without a flash write, for the stock firmware, and for the USB access rule, see
`docs/Yocto_overview.md` sections 14.1 and 14.2.

## JTAG RAM boot

Boot `core-image-minimal` from RAM with the JTAG-HS3 and the ADALM-UARTJTAG.
The procedure writes nothing to QSPI flash. Install the JTAG BOOT jumper on the
ADALM-UARTJTAG before you connect the power.

```
bitbake core-image-minimal
scripts/jtag/pluto-jtag-boot.sh
```

`bitbake core-image-minimal` also deploys the ADI JTAG bootstrap files
(`ps7_init.tcl`, `system_top.bit`, `u-boot.elf`) to
`build/deploy/images/pluto/adi-jtag-bootstrap/`. The script uses the Rev.B
device tree. Give `--rev=a` or `--rev=c` for a different hardware revision.

Open the serial console before the boot. The CP2104 on the ADALM-UARTJTAG
gives the console port. The JTAG-HS3 also gives a `/dev/ttyUSB*` port.
Select the CP2104 with its `/dev/serial/by-id/` name:

```
ls /dev/serial/by-id/
minicom -D /dev/serial/by-id/usb-Silicon_Labs_CP2104_USB_to_UART_Bridge_Controller_*-if00-port0 -b 115200
```

| Item              | Value                                                                                 |
| ----------------- | ------------------------------------------------------------------------------------- |
| Line settings     | 115200 8N1                                                                            |
| Flow control      | None. Push `Ctrl-A O`, select "Serial port setup", set "Hardware Flow Control" to No. |
| Save the settings | `Ctrl-A O`, then "Save setup as dfl"                                                  |
| Exit minicom      | `Ctrl-A X`                                                                            |

Your user must be in the `dialout` group to open the port.

Log in as `root`. The image has no password.
See `docs/Yocto_overview.md` section 14.4.

## SSH over USB

The image configures the Pluto USB data port as a USB network device.
Connect it to the host, then boot the Pluto.

| Side  | Address                              |
| ----- | ------------------------------------ |
| Pluto | `192.168.2.1`                        |
| Host  | `192.168.2.10` (DHCP from the Pluto) |

```
ssh root@192.168.2.1
```

The host keys change at each boot. See `docs/Yocto_overview.md` section 14.5
for an `~/.ssh/config` entry that stops the warning.

## Network link to Zephyr

Linux and Zephyr on CPU1 have a network link through shared memory.

| Side   | Address                     |
| ------ | --------------------------- |
| Linux  | `192.168.3.1` on `amp0`     |
| Zephyr | `192.168.3.2` (application) |

A personality forwards ports of the Pluto to Zephyr. The personality
`pluto-net` forwards port 15201 to the RPC server of Zephyr:

```
rtosutils-cli --ip 192.168.2.1 --port 15201 get-tasks
```

For access from a different PC on the LAN, see `docs/Yocto_overview.md`
section 14.6. For the design, see section 8.6.

The header `amp_pipe_shm.h` of the link is a copy of the file in
`zephyr-common`. `scripts/check-amp-pipe-abi.sh` compares the two files.

## Personalities

A personality is an `.ipk` package with ordered scripts, a bitstream, and a
Zephyr ELF. The repository [pluto-personalities](https://github.com/cweave72/pluto-personalities)
makes the packages. Its README gives the full procedure. For the platform
design, see `docs/Yocto_overview.md` section 9.

The root filesystem is in RAM. A reboot removes a personality that only
`opkg install` installed. `personality store` keeps the package in flash. The
boot script installs all stored personalities. It starts one only if you set
a default.

## Manual commands

Run the host commands from the workspace root, unless the table gives a
different directory. Run the Pluto commands as `root` on the Pluto.

### Build (host)

| Task                                                      | Command                                                                                           |
| --------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| Start the build environment (each new shell)              | `. init_build.sh`                                                                                 |
| Build the initramfs                                       | `bitbake core-image-minimal`                                                                      |
| Build the FIT image                                       | `bitbake pluto-fit`                                                                               |
| Build a Zephyr application (its directory)                | `make BOARD=pluto_cpu1 PRISTINE=y build`                                                          |
| Convert a bitstream to `.bit.bin`                         | `python3 meta-pluto-platform/recipes-bsp/pluto-bitstream/files/bit2bin.py <in.bit> <out.bit.bin>` |
| Compare the two copies of the AMP pipe header             | `scripts/check-amp-pipe-abi.sh`                                                                   |
| Make a personality package (`pluto-personalities/<name>`) | `make ipk`                                                                                        |

### Boot and connect (host)

CPU1 needs the AMP device tree. On Rev.B, the FIT image contains it. The JTAG
RAM boot needs `--dtb`.

The JTAG BOOT jumper on the ADALM-UARTJTAG selects the boot mode at power-on.
Install it for a JTAG boot. Remove it for a boot from flash and for the DFU
commands. The serial console operates in the two modes.

| Task                                                    | Command                                                                                                     |
| ------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| Show the DFU mode (`boot.dfu`: flash, `dummy.dfu`: RAM) | `dfu-util -l`                                                                                               |
| Write or load the image in DFU mode                     | `dfu-util -a firmware.dfu -D build/deploy/images/pluto/pluto.dfu`                                           |
| Stop the DFU mode and boot                              | `dfu-util -a firmware.dfu -e`                                                                               |
| JTAG boot from RAM with the AMP device tree             | `scripts/jtag/pluto-jtag-boot.sh --dtb=build/deploy/images/pluto/zynq-pluto-sdr-revb-amp.dtb`               |
| JTAG boot from RAM with the stock device tree           | `scripts/jtag/pluto-jtag-boot.sh`                                                                           |
| Open the serial console                                 | `minicom -D /dev/serial/by-id/usb-Silicon_Labs_CP2104_USB_to_UART_Bridge_Controller_*-if00-port0 -b 115200` |
| Log in through USB                                      | `ssh root@192.168.2.1`                                                                                      |
| Log in and ignore the changed host key                  | `ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.2.1`                          |
| Copy a package to the Pluto                             | `scp <file.ipk> root@192.168.2.1:/tmp/`                                                                     |
| Stop CPU1 when its output fills the console             | `ssh root@192.168.2.1 'echo stop > /sys/class/remoteproc/remoteproc0/state'`                                |

### Reboot (Pluto)

| Task                         | Command                                              |
| ---------------------------- | ---------------------------------------------------- |
| Reboot from flash            | `reboot`                                             |
| Reboot to the flash DFU mode | `echo 3 > /sys/kernel/debug/zynq_rst/code && reboot` |
| Reboot to the RAM DFU mode   | `echo 7 > /sys/kernel/debug/zynq_rst/code && reboot` |

### Personalities (Pluto)

| Task                                        | Command                                          |
| ------------------------------------------- | ------------------------------------------------ |
| Install a personality in RAM only           | `opkg install /tmp/<file.ipk>`                   |
| Install the same version again              | `opkg install --force-reinstall /tmp/<file.ipk>` |
| Show the installed packages                 | `opkg list-installed`                            |
| Show the installed and stored personalities | `personality list`                               |
| Start or restart a personality              | `personality start <name>`                       |
| Restart the active personality              | `personality restart`                            |
| Stop the active personality                 | `personality stop`                               |
| Show the personality, FPGA, and CPU1 state  | `personality status`                             |
| Install a personality and keep it in flash  | `personality store /tmp/<file.ipk>`              |
| Remove a personality from flash             | `personality unstore <name>`                     |
| Start a stored personality at each boot     | `personality default <name>`                     |
| Start no personality at boot                | `personality default none`                       |
| Erase all stored personalities              | `personality format-persist`                     |
| Show the personality log                    | `grep personality /var/log/messages`             |
| Stop and remove a personality               | `opkg remove personality-<name>`                 |

### CPU1, FPGA, and registers (Pluto)

`personality` does the CPU1 and FPGA steps. Use these commands only for
tests without a personality. File names are relative to `/lib/firmware`.

| Task                            | Command                                                        |
| ------------------------------- | -------------------------------------------------------------- |
| Select the CPU1 program         | `echo <file.elf> > /sys/class/remoteproc/remoteproc0/firmware` |
| Start CPU1                      | `echo start > /sys/class/remoteproc/remoteproc0/state`         |
| Stop CPU1                       | `echo stop > /sys/class/remoteproc/remoteproc0/state`          |
| Show the CPU1 state             | `cat /sys/class/remoteproc/remoteproc0/state`                  |
| Show the link to Zephyr         | `cat /sys/bus/platform/devices/amp-pipe/link`                  |
| Test the network link to Zephyr | `ping 192.168.3.2`                                             |
| Show the port forwards          | `iptables -t nat -S personality`                               |
| Load a bitstream                | `echo <file.bit.bin> > /sys/class/fpga_manager/fpga0/firmware` |
| Show the FPGA state             | `cat /sys/class/fpga_manager/fpga0/state`                      |
| Read a PL register              | `fpga_reg <address>`                                           |
| Write a PL register             | `fpga_reg <address> <value>`                                   |
| Remove a device from its driver | `echo <device> > /sys/bus/<bus>/drivers/<driver>/unbind`       |
| Attach a device to its driver   | `echo <device> > /sys/bus/<bus>/drivers/<driver>/bind`         |

Before you load a bitstream without the ADI cores, unbind the ADI PL
drivers. `pluto-demo/init/10_adi_unbind.sh` in `pluto-personalities` gives
the devices.
