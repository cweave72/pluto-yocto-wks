# Pluto SDR Yocto Workspace: Project Plan and Reference

This document has three functions:

- Project plan for the Pluto SDR Yocto workspace (sections 1, 3, 4, 8 to 14).
- Yocto how-to for the procedures in this workspace (sections 5 to 7, 15).
- Yocto reference for terms, syntax, and commands (sections 2, 16 to 18).

## Contents

- [1. Scope and goals](#1-scope-and-goals)
  - [1.1 End state](#11-end-state)
  - [1.2 Phase 1 target](#12-phase-1-target)
  - [1.3 Constraints](#13-constraints)
- [2. Yocto concepts](#2-yocto-concepts)
  - [2.1 Terms](#21-terms)
  - [2.2 Build flow](#22-build-flow)
  - [2.3 Configuration sequence](#23-configuration-sequence)
  - [2.4 Configuration responsibilities](#24-configuration-responsibilities)
- [3. Hardware summary](#3-hardware-summary)
  - [3.1 QSPI partition map](#31-qspi-partition-map)
  - [3.2 Boot sequence](#32-boot-sequence)
- [4. Yocto release and layers](#4-yocto-release-and-layers)
  - [4.1 Release](#41-release)
  - [4.2 Submodules](#42-submodules)
  - [4.3 Function of each layer](#43-function-of-each-layer)
  - [4.4 Excluded layers](#44-excluded-layers)
  - [4.5 Submodule procedures](#45-submodule-procedures)
- [5. Workspace layout](#5-workspace-layout)
  - [5.1 Build directory](#51-build-directory)
  - [5.2 `init_build.sh`](#52-init_buildsh)
  - [5.3 Templates and `TEMPLATECONF`](#53-templates-and-templateconf)
  - [5.4 Template `bblayers.conf`](#54-template-bblayersconf)
  - [5.5 Template `local.conf`](#55-template-localconf)
  - [5.6 Build caches](#56-build-caches)
- [6. `meta-pluto-platform` layer design](#6-meta-pluto-platform-layer-design)
  - [6.1 Make the layer](#61-make-the-layer)
  - [6.2 `layer.conf`](#62-layerconf)
  - [6.3 Machine: `pluto.conf`](#63-machine-plutoconf)
  - [6.4 Distro: `pluto.conf`](#64-distro-plutoconf)
  - [6.5 Kernel: `linux-pluto`](#65-kernel-linux-pluto)
  - [6.6 Kernel configuration procedure](#66-kernel-configuration-procedure)
  - [6.7 Out-of-tree module: `zynq-remoteproc`](#67-out-of-tree-module-zynq-remoteproc)
  - [6.8 Base packages of all images](#68-base-packages-of-all-images)
- [7. Firmware image (FIT)](#7-firmware-image-fit)
  - [7.1 FIT contents](#71-fit-contents)
  - [7.2 Device tree post-processing](#72-device-tree-post-processing)
  - [7.3 Output files](#73-output-files)
  - [7.4 Recipe outline](#74-recipe-outline)
  - [7.5 Image settings](#75-image-settings)
  - [7.6 Default bitstream](#76-default-bitstream)
  - [7.7 ADI JTAG bootstrap files](#77-adi-jtag-bootstrap-files)
- [8. AMP design](#8-amp-design)
  - [8.1 Remoteproc driver](#81-remoteproc-driver)
  - [8.2 Inter-processor interrupt](#82-inter-processor-interrupt)
  - [8.3 Kernel configuration fragments](#83-kernel-configuration-fragments)
  - [8.4 Device tree additions](#84-device-tree-additions)
  - [8.5 Zephyr requirements](#85-zephyr-requirements)
  - [8.6 AMP pipe: `amp-pipe`](#86-amp-pipe-amp-pipe)
- [9. FPGA personality model](#9-fpga-personality-model)
  - [9.1 Responsibilities](#91-responsibilities)
  - [9.2 Personality contents](#92-personality-contents)
  - [9.3 Manifest: `personality.conf`](#93-manifest-personalityconf)
  - [9.4 Package format](#94-package-format)
  - [9.5 Make a package: `pluto-personalities`](#95-make-a-package-pluto-personalities)
  - [9.6 Target tool: `personality`](#96-target-tool-personality)
  - [9.7 Start and stop sequences](#97-start-and-stop-sequences)
  - [9.8 Storage](#98-storage)
  - [9.9 Platform contract](#99-platform-contract)
  - [9.10 Limits](#910-limits)
- [10. AD9363 ownership](#10-ad9363-ownership)
  - [10.1 Driver compatibility](#101-driver-compatibility)
  - [10.2 Personality types](#102-personality-types)
  - [10.3 SPI controller](#103-spi-controller)
  - [10.4 Control GPIOs](#104-control-gpios)
  - [10.5 Project PL peripheral for Zephyr I/O](#105-project-pl-peripheral-for-zephyr-io)
- [11. JTAG with the HS3](#11-jtag-with-the-hs3)
  - [11.1 Cable](#111-cable)
  - [11.2 Tools](#112-tools)
  - [11.3 Procedures](#113-procedures)
  - [11.4 Observed behavior with the ADALM-UARTJTAG](#114-observed-behavior-with-the-adalm-uartjtag)
- [12. Phases](#12-phases)
- [13. Risks](#13-risks)
- [14. Target procedures](#14-target-procedures)
  - [14.1 DFU RAM boot (no QSPI write)](#141-dfu-ram-boot-no-qspi-write)
  - [14.2 QSPI write](#142-qspi-write)
  - [14.3 Serial console](#143-serial-console)
  - [14.4 JTAG RAM boot (no QSPI write)](#144-jtag-ram-boot-no-qspi-write)
  - [14.5 SSH over USB](#145-ssh-over-usb)
  - [14.6 Network access to Zephyr](#146-network-access-to-zephyr)
- [15. Yocto how-to](#15-yocto-how-to)
  - [15.1 First build](#151-first-build)
  - [15.2 Change a recipe from a different layer](#152-change-a-recipe-from-a-different-layer)
  - [15.3 Change source code with `devtool`](#153-change-source-code-with-devtool)
  - [15.4 Add a new recipe with `devtool`](#154-add-a-new-recipe-with-devtool)
  - [15.5 Add a package to the image](#155-add-a-package-to-the-image)
  - [15.6 Find a build failure](#156-find-a-build-failure)
  - [15.7 Find the value of a variable](#157-find-the-value-of-a-variable)
  - [15.8 Examine the root file system](#158-examine-the-root-file-system)
  - [15.9 Find where a name comes from](#159-find-where-a-name-comes-from)
  - [15.10 Add an application from an external repository](#1510-add-an-application-from-an-external-repository)
  - [15.11 Start a program on CPU1 and load a bitstream from Linux](#1511-start-a-program-on-cpu1-and-load-a-bitstream-from-linux)
  - [15.12 Start Zephyr on CPU1](#1512-start-zephyr-on-cpu1)
- [16. Metadata syntax reference](#16-metadata-syntax-reference)
  - [16.1 Assignment operators](#161-assignment-operators)
  - [16.2 Overrides](#162-overrides)
  - [16.3 Important recipe variables](#163-important-recipe-variables)
- [17. Command reference](#17-command-reference)
  - [17.1 Workspace](#171-workspace)
  - [17.2 BitBake](#172-bitbake)
  - [17.3 Layers and recipes](#173-layers-and-recipes)
  - [17.4 Devtool and package data](#174-devtool-and-package-data)
  - [17.5 JTAG](#175-jtag)
  - [17.6 Remoteproc and FPGA manager](#176-remoteproc-and-fpga-manager)
- [18. External references](#18-external-references)

## 1. Scope and goals

### 1.1 End state

- Linux runs on Zynq CPU0.
- Zephyr runs on Zynq CPU1.
- Linux loads FPGA personalities at runtime. A personality contains:
  - ordered start and stop scripts
  - one manifest
  - one FPGA bitstream (optional)
  - one Zephyr ELF (optional)
  - one Linux device tree overlay (optional)
- Projects deliver personalities as `.ipk` packages. Linux installs them into
  the RAM root filesystem. A flash partition stores them through a reboot.
- This workspace is the platform for many projects. It supplies the personality
  infrastructure. It does not know the function of a personality.

The device tree overlay is for Linux only. Zephyr uses a device tree at build
time only. The Zephyr ELF contains the result. Zephyr does not export a device
tree file.

### 1.2 Phase 1 target

Yocto builds `core-image-minimal` for the ADALM-PLUTO. The image boots from
the stock Pluto bootloader.

### 1.3 Constraints

| Constraint                                             | Effect                                                                              |
| ------------------------------------------------------ | ----------------------------------------------------------------------------------- |
| Projects build Zephyr outside Yocto with `west`.       | Yocto does not build Zephyr. The workspace does not use `meta-zephyr`.              |
| Projects supply their own HDL.                         | The workspace does not use the ADI `hdl` repository or `meta-adi`.                  |
| The project ports the Xilinx `zynq_remoteproc` driver. | A Yocto recipe builds the driver as an out-of-tree kernel module.                   |
| The project uses a Digilent JTAG-HS3.                  | The JTAG procedures use `xsdb` or OpenOCD with the HS3.                             |
| Projects deliver personalities as `.ipk` packages.     | Projects do not need Yocto. `pluto-personalities` makes the packages (section 9.5). |

## 2. Yocto concepts

### 2.1 Terms

| Term                        | Definition                                                                                                                                               |
| --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Yocto Project               | The umbrella project. It supplies the tools, the Poky distro, and the release schedule.                                                                  |
| OpenEmbedded-Core (oe-core) | The core metadata layer (`meta`). It contains the base recipes, classes, and machine tunes.                                                              |
| Poky distro                 | The Yocto Project reference distro (`DISTRO = "poky"`). The file is `meta-yocto/meta-poky/conf/distro/poky.conf`. The Pluto distro uses it as its base.  |
| poky repository             | A former git repository that combined `bitbake`, `openembedded-core`, and `meta-yocto`. It has no branch after Walnascar. The workspace does not use it. |
| BitBake                     | The task executor. It reads metadata, makes a task graph, and runs the tasks.                                                                            |
| Metadata                    | All recipes, classes, and configuration files. BitBake reads only metadata.                                                                              |
| Layer                       | A directory of metadata with a `conf/layer.conf` file. Layer names start with `meta-` by convention.                                                     |
| Recipe (`.bb`)              | Instructions to fetch, configure, compile, install, and package one software component.                                                                  |
| Append (`.bbappend`)        | A file that changes a recipe from a different layer. The file name must match the recipe name.                                                           |
| Class (`.bbclass`)          | Shared logic. A recipe uses a class with `inherit <class>`.                                                                                              |
| Include (`.inc`)            | A metadata fragment. A file uses it with `require` (error if missing) or `include` (no error).                                                           |
| Machine                     | The target hardware definition. `MACHINE` selects a file `conf/machine/<name>.conf`.                                                                     |
| Distro                      | The policy definition: init system, C library, features. `DISTRO` selects `conf/distro/<name>.conf`.                                                     |
| Image                       | A recipe that makes a root filesystem from a list of packages.                                                                                           |
| Task                        | One step of a recipe, for example `do_compile`. Each task has a log and a stamp.                                                                         |
| Package                     | An output of a recipe, for example an `.ipk` file. One recipe can make many packages.                                                                    |
| sstate                      | Shared state cache. It keeps task outputs. BitBake reuses them when the task inputs do not change.                                                       |
| Native recipe               | A recipe that builds a tool for the build host, for example `dtc-native`.                                                                                |
| `virtual/` provider         | An abstract name, for example `virtual/kernel`. `PREFERRED_PROVIDER` selects the recipe.                                                                 |
| Override                    | A suffix that makes a variable value conditional, for example `VAR:pluto`.                                                                               |
| Initramfs                   | A root filesystem in a `cpio` archive. The kernel loads it into RAM at boot.                                                                             |
| FIT                         | Flattened Image Tree. A u-boot container with kernel, device trees, ramdisk, and bitstream.                                                              |

### 2.2 Build flow

BitBake runs these tasks for a typical recipe, in this sequence:

| Task                   | Operation                                                                         |
| ---------------------- | --------------------------------------------------------------------------------- |
| `do_fetch`             | Downloads the source to `DL_DIR`.                                                 |
| `do_unpack`            | Extracts the source to the work directory `S`.                                    |
| `do_patch`             | Applies the patches in `SRC_URI`.                                                 |
| `do_configure`         | Runs the configure step, for example `cmake` or kernel `defconfig`.               |
| `do_compile`           | Runs the compile step.                                                            |
| `do_install`           | Copies the output to the staging directory `D`.                                   |
| `do_package`           | Splits the files in `D` into packages.                                            |
| `do_package_write_ipk` | Writes the package files.                                                         |
| `do_deploy`            | Copies files to `DEPLOY_DIR_IMAGE`. Only some classes and recipes have this task. |

An image recipe installs packages into a root filesystem (`do_rootfs`). Then it
writes the filesystem in each format in `IMAGE_FSTYPES` (`do_image_*`).

### 2.3 Configuration sequence

BitBake reads the configuration files in this sequence. A later file can
change a value from an earlier file.

1. `conf/bblayers.conf` in the build directory. This file lists the layers.
2. `conf/layer.conf` in each layer.
3. `conf/local.conf` in the build directory. This file sets `MACHINE` and `DISTRO`.
4. The machine file `conf/machine/${MACHINE}.conf`.
5. The distro file `conf/distro/${DISTRO}.conf`.
6. The global classes, for example `base.bbclass`.

BitBake then reads each recipe, its classes, and its appends.

### 2.4 Configuration responsibilities

Put each setting in one location only:

| Setting type | File in this workspace                                                                             | Contents                    | Example                                               |
| ------------ | -------------------------------------------------------------------------------------------------- | --------------------------- | ----------------------------------------------------- |
| Machine file | `meta-pluto-platform/conf/machine/pluto.conf`                                                      | Hardware settings           | CPU tune, console, kernel provider, device trees      |
| Distro file  | `meta-pluto-platform/conf/distro/pluto.conf`                                                       | Policy settings             | Init system, distro features, package format          |
| Packagegroup | `meta-pluto-platform/recipes-core/packagegroups/packagegroup-pluto-platform.bb`                    | Base packages of all images | `RDEPENDS:${PN}`                                      |
| Recipe       | `meta-pluto-platform/recipes-<category>/<name>/<name>_<version>.bb`                                | Component build             | Source, patches, build commands                       |
| `local.conf` | `build/conf/local.conf` (template: `meta-pluto-platform/conf/templates/default/local.conf.sample`) | Local build host settings   | `DL_DIR`, `SSTATE_DIR`, `TMPDIR`, `BB_NUMBER_THREADS` |

Do not put hardware or policy settings in `local.conf`. Other users and other
build hosts do not get `local.conf`.

## 3. Hardware summary

| Item           | Value                                                         |
| -------------- | ------------------------------------------------------------- |
| Board          | ADALM-PLUTO                                                   |
| SoC            | Zynq XC7Z010-1CLG225, dual Cortex-A9                          |
| RAM            | 512 MB DDR3L                                                  |
| RF transceiver | AD9363                                                        |
| Boot flash     | 32 MB QSPI                                                    |
| SD card        | None                                                          |
| USB            | OTG: DFU, mass storage, CDC-Ethernet (stock firmware)         |
| Console        | PS UART (`ttyPS0`, 115200) through the ADALM-UARTJTAG adapter |
| JTAG           | ADALM-UARTJTAG adapter, 10-pin ribbon                         |

### 3.1 QSPI partition map

Source: `arch/arm/boot/dts/xilinx/zynq-pluto-sdr.dtsi` in the ADI kernel.

| Label             | Offset     | Size   | Content                      |
| ----------------- | ---------- | ------ | ---------------------------- |
| `qspi-fsbl-uboot` | `0x000000` | 1 MB   | FSBL and u-boot (`boot.bin`) |
| `qspi-uboot-env`  | `0x100000` | 128 KB | u-boot environment           |
| `qspi-nvmfs`      | `0x120000` | 896 KB | Persistent configuration     |
| `qspi-linux`      | `0x200000` | 30 MB  | FIT firmware image           |

The platform Linux device tree divides `qspi-linux` into two partitions. The
stock u-boot does not change (section 9.8.2).

| Label          | Offset      | Size  | Content                             |
| -------------- | ----------- | ----- | ----------------------------------- |
| `qspi-linux`   | `0x200000`  | 14 MB | FIT firmware image                  |
| `qspi-persist` | `0x1000000` | 16 MB | Stored personality packages (JFFS2) |

### 3.2 Boot sequence

1. The Zynq BootROM reads `boot.bin` from `qspi-fsbl-uboot`.
2. The FSBL initializes the DDR and the clocks. Then it starts u-boot.
3. u-boot reads the environment from `qspi-uboot-env`.
4. u-boot reads `fit_size` bytes of the FIT image from `qspi-linux` into RAM.
5. u-boot loads the bitstream from the FIT image into the FPGA.
6. u-boot selects the device tree for the hardware revision.
7. u-boot starts the kernel with the initramfs.
8. The kernel mounts the initramfs as the root filesystem (`ramfs`).
9. `/etc/init.d/personality` installs the stored personality packages.
10. `/etc/init.d/personality` starts the default personality, if one is set.

Phases 1 to 3 change steps 4 to 10 only. Steps 1 to 3 use the stock files.

## 4. Yocto release and layers

### 4.1 Release

The workspace uses **Wrynose (Yocto 6.0 LTS)**. Support continues to April 2030.

Rationale:

- Scarthgap support stops in April 2028.
- The constraints remove `meta-adi` and `meta-zephyr`. These layers were the
  only reasons to stay on Scarthgap.
- The poky repository has no branch after Walnascar. The workspace uses
  `bitbake`, `openembedded-core`, and `meta-yocto` as separate submodules.

Each Yocto release has a code name. All layers in one build must support the
same code name. Each layer declares its supported code names in
`LAYERSERIES_COMPAT_<layer>`. BitBake stops with an error if a layer does not
declare the current code name.

Note: the term "Poky" has two meanings.

| Term            | Status on Wrynose                                        | Use in this workspace                                                                  |
| --------------- | -------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| poky repository | Discontinued. No branch after Walnascar.                 | Not used. Three submodules replace it: `bitbake`, `openembedded-core`, `meta-yocto`.   |
| Poky distro     | Active. In `meta-yocto/meta-poky/conf/distro/poky.conf`. | Used. `meta-pluto-platform/conf/distro/pluto.conf` requires `poky.conf` (section 6.4). |

In this document, "poky repository" means the former git repository. "Poky
distro" means the distro configuration.

### 4.2 Submodules

| Path                  | URL                                              | Branch    | Layers used           |
| --------------------- | ------------------------------------------------ | --------- | --------------------- |
| `bitbake`             | `https://git.openembedded.org/bitbake`           | `2.18`    | (tool)                |
| `openembedded-core`   | `https://git.openembedded.org/openembedded-core` | `wrynose` | `meta`                |
| `meta-yocto`          | `https://git.yoctoproject.org/meta-yocto`        | `wrynose` | `meta-poky`           |
| `meta-openembedded`   | `https://git.openembedded.org/meta-openembedded` | `wrynose` | `meta-oe`             |
| `meta-pluto-platform` | new repository (project-owned)                   | `main`    | `meta-pluto-platform` |

`openembedded-core` on Wrynose requires bitbake 2.18.0 or later.

### 4.3 Function of each layer

| Layer                 | Function in this workspace                                                                                             |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `meta` (oe-core)      | Base recipes: BusyBox, glibc, GCC, kernel classes, image classes, `u-boot-tools-native`, `dtc-native`. Cortex-A9 tune. |
| `meta-poky`           | The Poky distro file (`poky.conf`). `meta-pluto-platform` uses it as the base distro.                                  |
| `meta-oe`             | `libiio`, `dfu-util-native`, and other recipes that oe-core does not have.                                             |
| `meta-pluto-platform` | Machine, distro, kernel, FIT image, remoteproc module, personalities.                                                  |

The `meta-openembedded` repository contains many layers. The workspace uses
`meta-oe` only. Add other layers, for example `meta-python`, when a recipe needs them.

### 4.4 Excluded layers

| Layer                     | Reason                                                                                                                            |
| ------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| `meta-adi`                | Supports Scarthgap only. Targets PetaLinux. Has no Pluto machine. Depends on the ADI HDL flow.                                    |
| `meta-zephyr`             | The project builds Zephyr outside Yocto.                                                                                          |
| `meta-xilinx`, `meta-arm` | Phases 1 to 3 do not need them. The `oe-core` Cortex-A9 tune is sufficient. Phase 4 can add them for `bootgen` and `u-boot-xlnx`. |

### 4.5 Submodule procedures

Clone the workspace and its submodules:

```
git clone <workspace-url> pluto-yocto-wks
cd pluto-yocto-wks
git submodule update --init
```

Add a submodule that follows a branch:

```
git submodule add -b wrynose https://git.openembedded.org/meta-openembedded meta-openembedded
```

Move all submodules to the newest commit on their branches:

```
git submodule update --remote
git add <submodule paths>
git commit
```

The workspace commit records one commit for each submodule. Commit after each
submodule update. This keeps the build reproducible.

## 5. Workspace layout

```
pluto-yocto-wks/
  .gitmodules
  .gitignore                build/, settings.cfg
  README.md
  init_build.sh
  docs/
    Yocto_overview.md
  bitbake/                  submodule
  openembedded-core/        submodule
  meta-yocto/               submodule
  meta-openembedded/        submodule
  meta-pluto-platform/      submodule (project-owned repository)
  scripts/
    dfu-ram-boot.sh         loads pluto.dfu into RAM through DFU
    flash-frm.sh            writes firmware to QSPI through DFU
    jtag/                   xsdb TCL and OpenOCD configuration for the HS3
  build/                    generated, not in git
```

### 5.1 Build directory

`oe-init-build-env` makes the build directory and changes to it.

```
build/
  conf/
    local.conf            local build host settings
    bblayers.conf         layer list
    templateconf.cfg      path of the template that made conf/
  deploy/                 DEPLOY_DIR: build output
    images/pluto/         final images: zImage, DTBs, cpio.gz, pluto.itb
    ipk/                  package feed
  tmp/                    TMPDIR, if local.conf does not move it
    work/                 one work directory for each recipe
  downloads/              DL_DIR, if local.conf does not move it
  sstate-cache/           SSTATE_DIR, if local.conf does not move it
```

Put `DL_DIR` and `SSTATE_DIR` outside the workspace. Then many workspaces can
share them. `TMPDIR` must be on a local disk, not on a network share. Section
5.6 gives the cache locations for this workspace.

### 5.2 `init_build.sh`

The script combines the two reference scripts:

| Feature                                     | Source                            |
| ------------------------------------------- | --------------------------------- |
| `--init` option sets `TEMPLATECONF`         | `../beaglebone_lab/init_build.sh` |
| `--dl_dir`, `--sstate`, `--tmpdir` options  | `../cora_z7_yocto/init_build.sh`  |
| `settings.cfg` keeps the last option values | `../cora_z7_yocto/init_build.sh`  |

Changes from the reference scripts:

- The script sources `openembedded-core/oe-init-build-env`, not `poky/oe-init-build-env` (poky repository path).
- `TEMPLATECONF` points to `meta-pluto-platform/conf/templates/default`.
- The default cache locations come from section 5.6.1.
- The script does not set `BITBAKEDIR`. `oe-init-build-env` finds `openembedded-core/../bitbake` automatically.

You must source the script (`. init_build.sh`). Do not execute it. The script
changes the environment of the current shell.

Usage:

```
. init_build.sh [-h] [-p] [--init] [--dl_dir=PATH] [--sstate=PATH] [--tmpdir=PATH] [build_dir]
```

| Option             | Function                                                                                                |
| ------------------ | ------------------------------------------------------------------------------------------------------- |
| `-h`, `--help`     | Shows the usage.                                                                                        |
| `-p`, `--printenv` | Shows the settings. Does not start the environment.                                                     |
| `--init`           | Makes `build_dir/conf` from the template. The script also does this if `build_dir/conf` does not exist. |
| `--dl_dir=PATH`    | Sets `DL_DIR`.                                                                                          |
| `--sstate=PATH`    | Sets `SSTATE_DIR`.                                                                                      |
| `--tmpdir=PATH`    | Sets `TMPDIR`.                                                                                          |
| `build_dir`        | Build directory name in the workspace. Default: `build`.                                                |

`settings.cfg` keeps the last values as `PLUTO_DL_DIR`, `PLUTO_SSTATE_DIR`,
`PLUTO_TMPDIR`, and `PLUTO_BUILD_DIR`. The names have a prefix because a
`TMPDIR` variable in the shell changes the temporary directory of other tools.

Each run writes the three cache locations into `build_dir/conf/local.conf`.

### 5.3 Templates and `TEMPLATECONF`

`oe-init-build-env` makes `conf/` only when `conf/` does not exist. It copies
the files from the `TEMPLATECONF` directory:

| Template file          | Result in `build/conf/`                |
| ---------------------- | -------------------------------------- |
| `local.conf.sample`    | `local.conf`                           |
| `bblayers.conf.sample` | `bblayers.conf`                        |
| `conf-notes.txt`       | Text that the script shows after setup |

To apply a changed template, remove `build/conf/`. Then run `. init_build.sh --init`.

### 5.4 Template `bblayers.conf`

```
LCONF_VERSION = "7"

BBPATH = "${TOPDIR}"
BBFILES ?= ""

BBLAYERS ?= " \
  ##OEROOT##/meta \
  ##OEROOT##/../meta-yocto/meta-poky \
  ##OEROOT##/../meta-openembedded/meta-oe \
  ##OEROOT##/../meta-pluto-platform \
  "
```

`oe-init-build-env` replaces `##OEROOT##` with the absolute path of
`openembedded-core` when it makes `conf/bblayers.conf`. The paths are then
correct for any build directory location.

### 5.5 Template `local.conf`

Main lines of `meta-pluto-platform/conf/templates/default/local.conf.sample`:

```
MACHINE ??= "pluto"
DISTRO ?= "pluto"
DL_DIR = "${TOPDIR}/downloads"
SSTATE_DIR = "${TOPDIR}/sstate-cache"
TMPDIR = "${TOPDIR}/tmp"
DEPLOY_DIR = "${TOPDIR}/deploy"
BB_HASHSERVE_DB_DIR ?= "${HOME}/yocto/hashserv"
INHERIT += "rm_work"
RM_WORK_EXCLUDE += "core-image-minimal"
BB_GENERATE_MIRROR_TARBALLS = "1"
PLUTO_BITSTREAM ?= ""
EXTRA_IMAGE_FEATURES ?= "allow-empty-password empty-root-password allow-root-login"
CONF_VERSION = "2"
```

| Line                             | Function                                                                                |
| -------------------------------- | --------------------------------------------------------------------------------------- |
| `DL_DIR`, `SSTATE_DIR`, `TMPDIR` | `init_build.sh` replaces these lines (section 5.6.1). Use `=`, not `?=` (see below).    |
| `DEPLOY_DIR`                     | Puts the build output in `build/deploy/`. The default is `${TMPDIR}/deploy`.            |
| `PLUTO_BITSTREAM`                | Path of the platform default `.bit` file. Empty: the ADI stock bitstream (section 7.6). |
| `EXTRA_IMAGE_FEATURES`           | Development only: root login without a password. Remove for a release image.            |
| `CONF_VERSION`                   | Format version of `local.conf`. oe-core requires `2`.                                   |

Use `=` for `TMPDIR` in `local.conf`. `bitbake.conf` sets `TMPDIR ?=
"${TOPDIR}/tmp"` before it reads `local.conf`. The first `?=` assignment
wins, so `TMPDIR ?=` in `local.conf` has no effect. The workspace uses `=` for
all three cache variables for the same result in all cases.

BitBake records the first `TMPDIR` in `${TMPDIR}/saved_tmpdir`. If `TMPDIR`
moves, the sanity check stops the build with "TMPDIR has changed location".
Then remove the old `TMPDIR` directory or move it back.

`DEPLOY_DIR` is not in the task signatures. If `DEPLOY_DIR` changes after a
build, BitBake does not run the deploy tasks again. The new `DEPLOY_DIR` stays
empty, and image tasks fail with "Couldn't find license information". Remove
`TMPDIR` after a `DEPLOY_DIR` change. The next build restores all tasks from
sstate.

The sstate manifests in `TMPDIR` record the files in `DEPLOY_DIR`. Always remove
`TMPDIR` and `DEPLOY_DIR` together. If `DEPLOY_DIR` keeps old files, setscene
tasks fail with "trying to install files into a shared area when those files
already exist".

#### Build host load limits

BitBake starts one task for each CPU. Each task runs `make -j <CPUs>`. On a
host with less than approximately 2 GB RAM for each CPU, these defaults fill
the RAM. The host then swaps and stops responding.

The template sets these limits for a 12-CPU, 12 GB host:

```
BB_NUMBER_THREADS = "4"
PARALLEL_MAKE = "-j 4 -l 12"
BB_TASK_NICE_LEVEL = "19"
BB_TASK_IONICE_LEVEL = "2.7"
BB_PRESSURE_MAX_MEMORY = "20000"
```

| Variable                 | Effect                                                                                                                                          |
| ------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| `BB_NUMBER_THREADS`      | Maximum number of tasks at the same time.                                                                                                       |
| `PARALLEL_MAKE`          | `-j`: maximum compile jobs in each task. `-l`: `make` starts no new job while the load average is above the value.                              |
| `BB_TASK_NICE_LEVEL`     | CPU priority of the tasks. `19` is the lowest priority.                                                                                         |
| `BB_TASK_IONICE_LEVEL`   | Disk priority of the tasks, `class.priority`. `2.7` is the lowest best-effort priority.                                                         |
| `BB_PRESSURE_MAX_MEMORY` | BitBake starts no new task while the memory stall time is above the value, in microseconds per second (`/proc/pressure/memory`). `20000` is 2%. |

The maximum number of compile jobs is `BB_NUMBER_THREADS` multiplied by the
`PARALLEL_MAKE` `-j` value. Allow approximately 0.75 GB RAM for each compile job.

BitBake reads `local.conf` only when it starts. To change the limits during a
build:

1. Push Ctrl-C one time. BitBake completes the active tasks and stops.
2. Change `local.conf`.
3. Start the same `bitbake` command again. BitBake does not run the completed tasks again.

### 5.6 Build caches

#### 5.6.1 Locations

| Variable              | Default location          | Storage       | Content                                   |
| --------------------- | ------------------------- | ------------- | ----------------------------------------- |
| `DL_DIR`              | `~/netshare/yocto_dl`     | Network share | Source archives and git mirrors           |
| `SSTATE_DIR`          | `~/netshare/yocto_sstate` | Network share | Task output cache                         |
| `TMPDIR`              | `~/yocto/pluto_tmp`       | Local disk    | Work directories and sysroots             |
| `DEPLOY_DIR`          | `build/deploy`            | Local disk    | Images, package feed, and license data    |
| `BB_HASHSERVE_DB_DIR` | `~/yocto/hashserv`        | Local disk    | Hash equivalence database (`hashserv.db`) |

`init_build.sh` uses these values as defaults. The `--dl_dir`, `--sstate`, and
`--tmpdir` options change them.

#### 5.6.2 Storage rules

| Variable              | Network share | Reason                                                                                                                           |
| --------------------- | ------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| `DL_DIR`              | Permitted     | BitBake writes with lock files and renames. Many builds can share it.                                                            |
| `SSTATE_DIR`          | Permitted     | BitBake writes each file with a temporary name, then renames it. Many builds can share it.                                       |
| `TMPDIR`              | Prohibited    | The oe-core sanity check stops the build if `TMPDIR` is on NFS. `TMPDIR` also needs hard links and fast small-file access.       |
| `BB_HASHSERVE_DB_DIR` | Prohibited    | The database is SQLite. SQLite locks do not operate reliably on network file systems. BitBake stops if this directory is on NFS. |

The oe-core and BitBake checks detect NFS only. They do not detect CIFS. Apply
the same rules to CIFS.

#### 5.6.3 Hash equivalence database

Hash equivalence lets BitBake reuse sstate when a changed input gives an
identical output. The Poky distro sets these values:

```
BB_SIGNATURE_HANDLER ?= "OEEquivHash"
BB_HASHSERVE ??= "auto"
```

With `BB_HASHSERVE = "auto"`, BitBake starts a local hash server. By default,
the server keeps its database in the build directory. A shared `SSTATE_DIR`
then gives less reuse, and BitBake shows a warning.

Set `BB_HASHSERVE_DB_DIR` to one local directory for all build directories on
this host. If many hosts share `SSTATE_DIR`, run a permanent `bitbake-hashserv`
server instead.

#### 5.6.4 Size control

| Setting                             | Location      | Effect                                                                                                                       |
| ----------------------------------- | ------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `INHERIT += "rm_work"`              | `local.conf`  | Removes the work directory of each recipe after a successful build. `TMPDIR` stays small.                                    |
| `RM_WORK_EXCLUDE += "<recipe>"`     | `local.conf`  | Keeps the work directory of a recipe that you debug. The template keeps `core-image-minimal` (section 15.8).                 |
| `BB_GIT_SHALLOW = "1"`              | Kernel recipe | Clones the kernel with a short history. The git mirror in `DL_DIR` is smaller.                                               |
| `BB_GENERATE_MIRROR_TARBALLS = "1"` | `local.conf`  | Writes each git mirror as one tarball in `DL_DIR`. One large file transfers faster than many small files on a network share. |

Remove old sstate files:

```
openembedded-core/scripts/sstate-cache-management.py --cache-dir=<SSTATE_DIR> --stamps-dir=<TMPDIR>/stamps
```

The script keeps the sstate files that the stamps in `TMPDIR` use. It removes
the other versions. Run it first with `--dry-run` to see the files that it removes.

#### 5.6.5 CIFS mount settings

Check the mount options of the network share (`mount | grep cifs`). These
settings can cause build failures:

| Setting    | Problem                                                                                     | Recommended value                              |
| ---------- | ------------------------------------------------------------------------------------------- | ---------------------------------------------- |
| `vers=1.0` | SMB1 is slow and has security defects.                                                      | `vers=3.0` or later, if the server supports it |
| `soft`     | A slow server response gives an I/O error. The error can leave a partial file in the cache. | `hard`                                         |

NFS is an alternative to CIFS for `DL_DIR` and `SSTATE_DIR`.

## 6. `meta-pluto-platform` layer design

```
meta-pluto-platform/
  conf/
    layer.conf                    LAYERSERIES_COMPAT = "wrynose"
    machine/pluto.conf
    distro/pluto.conf
    templates/default/
      local.conf.sample
      bblayers.conf.sample
      conf-notes.txt
  recipes-kernel/
    linux/
      linux-pluto_6.12.bb
      files/amp.cfg               CONFIG_REMOTEPROC=y, netfilter options for iptables
      files/fpga-overlay.cfg
      files/zynq-pluto-sdr-revb-amp.dts   Rev.B + CPU1 memory + remoteproc and amp-pipe nodes + qspi-persist
    zynq-remoteproc/
      zynq-remoteproc.bb          inherit module
      README.md                   origin, port changes, binding
      files/zynq_remoteproc.c
      files/Makefile
    amp-pipe/
      amp-pipe.bb                 inherit module
      README.md                   device, network interface, shared header, test results
      files/amp_main.c            link, doorbell, /dev/amp_pipe0
      files/amp_net.c             network interface amp0
      files/amp_pipe_shm.h        COPY. The master is in zephyr-common (section 8.6)
  recipes-bsp/
    cpu1-hello/                   bare-metal CPU1 test program (/lib/firmware/cpu1-hello.elf)
    pluto-bitstream/              default bitstream for the FIT image and /lib/firmware (bit2bin.py)
    pluto-jtag-bootstrap/         fetches the ADI JTAG bootstrap files
    pluto-fit/                    makes pluto.itb, pluto.frm, pluto.dfu
  recipes-apps/
    fpga-reg/                     fpga_reg tool from common-linux (section 15.10)
  recipes-config/
    base-files/                   /etc/profile.d/aliases.sh: shell aliases
  recipes-connectivity/
    pluto-usb-gadget/             USB network gadget, udhcpd configuration
  recipes-core/
    packagegroups/                packagegroup-pluto-platform: base packages of all images
    init-ifupdown/                /etc/network/interfaces (usb0 = 192.168.2.1, amp0 = 192.168.3.1)
    busybox/                      pluto.cfg: extra applets (base64 for the kitty ssh kitten, devmem, flash_eraseall)
  recipes-support/
    personality/                  personality-runtime: personality tool, boot script, and script functions
```

The `recipes-<category>/<name>/` structure is a convention. `layer.conf`
finds recipes through `BBFILES` patterns. Put patches and other files for a
recipe in a `files/` directory or a `<recipe-name>/` directory next to the
recipe. BitBake searches these directories for `file://` entries in `SRC_URI`.

### 6.1 Make the layer

Use `bitbake-layers` to make the skeleton:

```
bitbake-layers create-layer ../meta-pluto-platform
bitbake-layers add-layer ../meta-pluto-platform
```

### 6.2 `layer.conf`

File: `meta-pluto-platform/conf/layer.conf`

```
BBPATH .= ":${LAYERDIR}"
BBFILES += "${LAYERDIR}/recipes-*/*/*.bb ${LAYERDIR}/recipes-*/*/*.bbappend"
BBFILE_COLLECTIONS += "pluto-platform"
BBFILE_PATTERN_pluto-platform = "^${LAYERDIR}/"
BBFILE_PRIORITY_pluto-platform = "10"
LAYERDEPENDS_pluto-platform = "core openembedded-layer"
LAYERSERIES_COMPAT_pluto-platform = "wrynose"
```

| Variable                    | Function                                                                                                             |
| --------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| `BBPATH`                    | Search path for `conf/` and `classes/` files.                                                                        |
| `BBFILES`                   | File patterns for recipes and appends.                                                                               |
| `BBFILE_COLLECTIONS`        | Layer name. Other layers use this name in `LAYERDEPENDS`.                                                            |
| `BBFILE_PRIORITY_<name>`    | Layer priority. If two layers have the same recipe, BitBake uses the recipe from the layer with the higher priority. |
| `LAYERDEPENDS_<name>`       | Layers that must also be in `bblayers.conf`.                                                                         |
| `LAYERSERIES_COMPAT_<name>` | Supported release code names.                                                                                        |

Names in this workspace:

| Item                           | Name                  |
| ------------------------------ | --------------------- |
| Layer repository and directory | `meta-pluto-platform` |
| Layer collection name          | `pluto-platform`      |
| Machine                        | `pluto`               |
| Distro                         | `pluto`               |

### 6.3 Machine: `pluto.conf`

File: `meta-pluto-platform/conf/machine/pluto.conf`

| Variable                            | Value                                                                                     | Function                                                      |
| ----------------------------------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------------------- |
| Tune                                | `require conf/machine/include/arm/armv7a/tune-cortexa9.inc`                               | Loads the compiler flags for the Cortex-A9.                   |
| `DEFAULTTUNE`                       | `cortexa9thf-neon`                                                                        | Selects Thumb-2, hard float, and NEON.                        |
| `SERIAL_CONSOLES`                   | `115200;ttyPS0`                                                                           | Starts a login prompt on the PS UART.                         |
| `KERNEL_IMAGETYPE`                  | `zImage`                                                                                  | Kernel file format for the FIT image.                         |
| `KERNEL_EXTRA_ARGS`                 | `UIMAGE_LOADADDR=0x8000`                                                                  | Kernel load address.                                          |
| `PREFERRED_PROVIDER_virtual/kernel` | `linux-pluto`                                                                             | Selects the kernel recipe.                                    |
| `KERNEL_DEVICETREE`                 | `xilinx/zynq-pluto-sdr.dtb xilinx/zynq-pluto-sdr-revb.dtb xilinx/zynq-pluto-sdr-revc.dtb` | Device trees that the kernel recipe compiles and deploys.     |
| `MACHINE_FEATURES`                  | `usbgadget`                                                                               | Enables recipes that need USB gadget support.                 |
| `IMAGE_FSTYPES`                     | `?= "cpio.gz"`                                                                            | Writes each image as a compressed `cpio` archive (initramfs). |
| `MACHINE_ESSENTIAL_EXTRA_RDEPENDS`  | `+= "packagegroup-pluto-platform"`                                                        | Adds the platform base packages to every image (section 6.8). |

### 6.4 Distro: `pluto.conf`

File: `meta-pluto-platform/conf/distro/pluto.conf`

```
PACKAGE_CLASSES ?= "package_ipk"
INIT_MANAGER ?= "mdev-busybox"
require conf/distro/poky.conf
DISTRO = "pluto"
DISTRO_NAME = "Pluto Linux"
DISTRO_FEATURES:append = " sysvinit"
```

- `require` loads the Poky distro from `meta-poky`. The Pluto distro changes only the settings that it needs.
- `INIT_MANAGER` selects the init system. `mdev-busybox` uses busybox `init` and `mdev`. It gives a small initramfs.
- `DISTRO_FEATURES:append = " sysvinit"` is necessary with `mdev-busybox`. The busybox `rcS` script runs the links in `/etc/rcS.d` and `/etc/rc5.d`. `update-rc.d` makes these links only if `sysvinit` is a distro feature. Without it, no init script starts: `mdev`, `syslog`, `dropbear`, and the USB gadget stay off.

Busybox init start sequence:

| Step | Item                                | Action                                                                                                       |
| ---- | ----------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| 1    | `/etc/inittab` (`::sysinit:`)       | Mounts `/proc`, `/sys`, `/dev`. Runs `/etc/init.d/rcS`.                                                      |
| 2    | `/etc/rcS.d/S*` (numerical order)   | `sysfs.sh` (S02), `mountall.sh` (S03), `mdev` (S04), `populate-volatile.sh` (S37), `pluto-usb-gadget` (S38). |
| 3    | `/etc/rc5.d/S*` (numerical order)   | `networking` (S01), `dropbear` (S10), `busybox-udhcpd`, `syslog`.                                            |
| 4    | `/etc/inittab` (`ttyPS0::respawn:`) | Starts `getty` on the serial console.                                                                        |

### 6.5 Kernel: `linux-pluto`

File: `meta-pluto-platform/recipes-kernel/linux/linux-pluto_6.12.bb`

| Item               | Value                                           |
| ------------------ | ----------------------------------------------- |
| Repository         | `https://github.com/analogdevicesinc/linux.git` |
| Branch             | `xlnx/release/v6.12.y-2026r1`                   |
| Base configuration | `KBUILD_DEFCONFIG = "zynq_pluto_defconfig"`     |
| Fragments          | `amp.cfg` (now), `fpga-overlay.cfg` (later)     |

The ADI kernel supplies these items:

- `zynq-pluto-sdr*.dts` device trees
- `zynq_pluto_defconfig`
- AD9361 family IIO drivers
- Zynq FPGA manager (`CONFIG_FPGA_MGR_ZYNQ_FPGA`)
- `of-fpga-region`
- OF configfs overlays (`drivers/of/configfs.c`)
- exported `zynq_cpun_start()` in `arch/arm/mach-zynq/platsmp.c`

Main lines of the recipe:

```
require recipes-kernel/linux/linux-yocto.inc

LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://COPYING;md5=6bc538ed5bd9a7fc9398086aedcd7e46"

KBRANCH = "xlnx/release/v6.12.y-2026r1"
SRC_URI = "git://github.com/analogdevicesinc/linux.git;protocol=https;branch=${KBRANCH};name=machine"
SRCREV_machine = "b486fe824008ce25f56036b03d891063e6f233a8"
LINUX_VERSION = "6.12.77"
LINUX_VERSION_EXTENSION = ""
PV = "${LINUX_VERSION}+git"
BB_GIT_SHALLOW = "1"
KBUILD_DEFCONFIG = "zynq_pluto_defconfig"
KCONFIG_MODE = "alldefconfig"
COMPATIBLE_MACHINE = "^pluto$"
```

| Line                                           | Function                                                                                             |
| ---------------------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `require recipes-kernel/linux/linux-yocto.inc` | Adds the `kernel` and `kernel-yocto` classes. `kernel-yocto` merges `.cfg` fragments from `SRC_URI`. |
| `SRCREV_machine`                               | Fixes the source commit. Use a commit hash, not `${AUTOREV}`, for reproducible builds.               |
| `LINUX_VERSION`                                | Must agree with the kernel `Makefile` at `SRCREV_machine`. A version check stops the build if not.   |
| `LINUX_VERSION_EXTENSION = ""`                 | Removes the default `-yocto-standard` suffix from the kernel version.                                |
| `BB_GIT_SHALLOW`                               | Clones with a short history. The full ADI history is several GB.                                     |
| `KBUILD_DEFCONFIG`                             | Base configuration from the kernel tree.                                                             |
| `KCONFIG_MODE = "alldefconfig"`                | Expands the short `defconfig` file to a full configuration.                                          |
| `COMPATIBLE_MACHINE`                           | Stops BitBake from using this recipe for other machines.                                             |

To move to a newer kernel commit:

1. Get the commit: `git ls-remote https://github.com/analogdevicesinc/linux.git refs/heads/xlnx/release/v6.12.y-2026r1`.
2. Set `SRCREV_machine` to the commit.
3. Set `LINUX_VERSION` to `VERSION.PATCHLEVEL.SUBLEVEL` from the `Makefile` at the commit.
4. Run `bitbake linux-pluto`.

The recipe also installs the project device tree `zynq-pluto-sdr-revb-amp.dts`.
A `do_configure:prepend` function copies it into `arch/arm/boot/dts/xilinx/`.
`KERNEL_DEVICETREE` in `conf/machine/pluto.conf` adds `xilinx/zynq-pluto-sdr-revb-amp.dtb`.

The `amp.cfg` fragment sets `CONFIG_REMOTEPROC=y` and the netfilter options for
`iptables` (section 8.3). The fragment
`fpga-overlay.cfg` comes in phase P2.

### 6.6 Kernel configuration procedure

1. Run `bitbake -c menuconfig virtual/kernel`.
2. Change the options and save.
3. Run `bitbake -c diffconfig virtual/kernel`.
4. Copy the output `fragment.cfg` to `recipes-kernel/linux/files/`.
5. Add the fragment to `SRC_URI`.
6. Run `bitbake -c kernel_configcheck -f virtual/kernel`.

The `kernel_configcheck` task shows the fragment options that the final
configuration does not contain. A missing dependency usually causes this.

### 6.7 Out-of-tree module: `zynq-remoteproc`

File: `meta-pluto-platform/recipes-kernel/zynq-remoteproc/zynq-remoteproc.bb`

```
SUMMARY = "Zynq-7000 remoteproc driver for CPU1"
LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-2.0-only;md5=801f80980d171dd6425610833a22dbe6"

inherit module

SRC_URI = " \
    file://Makefile \
    file://zynq_remoteproc.c \
    "
S = "${UNPACKDIR}"

RPROVIDES:${PN} += "kernel-module-zynq-remoteproc"
KERNEL_MODULE_AUTOLOAD += "zynq_remoteproc"
COMPATIBLE_MACHINE = "^pluto$"
```

| Line                     | Function                                                                 |
| ------------------------ | ------------------------------------------------------------------------ |
| `inherit module`         | Builds the module against the `virtual/kernel` source and configuration. |
| `LIC_FILES_CHKSUM`       | Uses the common GPL-2.0 license text. The layer has no `COPYING` file.   |
| `S = "${UNPACKDIR}"`     | Uses the local files as the source directory.                            |
| `KERNEL_MODULE_AUTOLOAD` | Writes a `/etc/modules-load.d/` entry. The module loads at boot.         |

The `Makefile` must have a `modules_install` target. The pattern comes from
`openembedded-core/meta-skeleton/recipes-kernel/hello-mod/`. The `Makefile`
also adds `-I$(srctree)/drivers/remoteproc` for `remoteproc_internal.h`.

`recipes-kernel/zynq-remoteproc/README.md` gives the driver origin, the port
changes, the device tree binding, and the start and stop sequence.

### 6.8 Base packages of all images

File: `meta-pluto-platform/recipes-core/packagegroups/packagegroup-pluto-platform.bb`

```
inherit packagegroup

RDEPENDS:${PN} = " \
    packagegroup-core-ssh-dropbear \
    pluto-usb-gadget \
    "
```

The machine configuration adds the group to every image:

```
MACHINE_ESSENTIAL_EXTRA_RDEPENDS += "packagegroup-pluto-platform"
```

`packagegroup-core-boot` includes `MACHINE_ESSENTIAL_EXTRA_RDEPENDS`. All
oe-core images include `packagegroup-core-boot`, for example
`core-image-minimal` and `core-image-base`. A new platform image gets the base
packages without changes.

| Location                                              | Scope                              | Use                                       |
| ----------------------------------------------------- | ---------------------------------- | ----------------------------------------- |
| `packagegroup-pluto-platform.bb`                      | All images for `MACHINE = "pluto"` | Packages that every platform image needs. |
| `IMAGE_INSTALL:append` in an image `.bbappend`        | One image                          | Packages for one image only.              |
| `CORE_IMAGE_EXTRA_INSTALL += "<pkg>"` in `local.conf` | All images, this build host only   | Local tests. Not in git.                  |

A packagegroup is a recipe with no source. It makes one empty package with
runtime dependencies. Add a package to `RDEPENDS:${PN}`, then build the image.
Use the package name, not the recipe name (section 15.5).

## 7. Firmware image (FIT)

The stock u-boot loads a FIT image from `qspi-linux`. The `pluto-fit` recipe
makes this image. The recipe copies the structure of
`plutosdr-fw/scripts/pluto.its`.

#### What a FIT image is

FIT (Flattened Image Tree) is the u-boot format for a multi-image file. A FIT
image uses the device tree format. It holds the boot images and a list of
boot configurations in one file.

| Part              | Content                                                                                                         |
| ----------------- | --------------------------------------------------------------------------------------------------------------- |
| `/images`         | One node for each binary: kernel, device trees, ramdisk, bitstream. Each node has type, load address, and data. |
| `hash@1`          | A checksum (MD5 for the Pluto) for each image. u-boot checks it before it uses the image.                       |
| `/configurations` | Named sets of images, for example `config@2` = kernel + `fdt@2` + ramdisk + `fpga@1`.                           |
| `default`         | The configuration that u-boot uses if the boot command gives no name.                                           |

The source file is an image tree source (`.its`). The `.its` file gives the
paths of the binaries. `mkimage -f pluto.its pluto.itb` reads the binaries and
writes the image tree blob (`.itb`). The `.itb` file contains all data.

`bootm <address>#<configuration>` boots from a FIT image in RAM. u-boot finds
the configuration, checks the hashes, and loads the bitstream into the PL. It
then puts the kernel and the ramdisk at their load addresses. It writes the
ramdisk location and the command line into the device tree, and starts the
kernel.

#### Purpose of the FIT image

The FIT image is the persistent boot image of the platform. It goes into the
`qspi-linux` partition, and the Pluto boots it at each power-on without a
host or a debugger.

| Boot method                  | Boot image                     | Persistent |
| ---------------------------- | ------------------------------ | ---------- |
| QSPI boot (power-on)         | FIT image in `qspi-linux`      | Yes        |
| DFU RAM boot (section 14.1)  | FIT image (`pluto.dfu`) in DDR | No         |
| JTAG RAM boot (section 14.4) | Separate files in DDR, no FIT  | No         |

The image uses the FIT format because the stock u-boot expects it. The stock
FSBL and u-boot stay in QSPI (section 3). The stock u-boot environment
(`include/configs/zynq_pluto_sdr.h` in the ADI u-boot) does these steps:

1. `adi_hwref` finds the hardware revision. It sets `fit_config`, for example `config@9`.
2. `sf read ${fit_load_address} 0x200000 ${fit_size}` copies the FIT image from `qspi-linux` to `0x2080000`.
3. `bootm ${fit_load_address}#${fit_config}` boots the configuration for the revision.

The FIT image gives these properties:

| Property                    | Reason                                                                                                         |
| --------------------------- | -------------------------------------------------------------------------------------------------------------- |
| One file                    | The DFU update and the mass-storage update (`.frm`) write one file to `qspi-linux`.                            |
| One image for all revisions | The image holds the device trees of Rev.A, Rev.B, and Rev.C. u-boot selects one at boot.                       |
| Bitstream before Linux      | u-boot loads `fpga@1` before the kernel starts. The PL peripherals in the device tree exist at probe time.     |
| Integrity check             | u-boot checks the hash of each image. A damaged write stops the boot, and u-boot enters DFU mode.              |
| Fixed format                | The stock u-boot has no other boot command for `qspi-linux`. A different format needs a new u-boot (phase P4). |

The JTAG RAM boot does not use the FIT image. `xsdb` loads each binary into
DDR, and the script does the u-boot device tree steps. Use the JTAG RAM boot
for development. Write the FIT image to QSPI to keep a boot image on the
board.

Oe-core has a `kernel-fitimage` class. The workspace does not use it. The
class cannot write the Pluto `magic` property or the `fpga@1` node in the
stock format.

### 7.1 FIT contents

| Node             | Content                            | Properties                                                                   |
| ---------------- | ---------------------------------- | ---------------------------------------------------------------------------- |
| root             | —                                  | `magic = "ITB PlutoSDR (ADALM-PLUTO)"`                                       |
| `fdt@1`          | `zynq-pluto-sdr.dtb`               | `type = "flat_dt"`                                                           |
| `fdt@2`          | `zynq-pluto-sdr-revb-amp.dtb`      | `type = "flat_dt"`                                                           |
| `fdt@3`          | `zynq-pluto-sdr-revc.dtb`          | `type = "flat_dt"`                                                           |
| `fpga@1`         | `system_top.bit`                   | `type = "fpga"`, `compatible = "u-boot,zynq-fpga-enc"`, `load = <0xF000000>` |
| `linux_kernel@1` | `zImage`                           | `load = <0x8000>`, `entry = <0x8000>`                                        |
| `ramdisk@1`      | `core-image-minimal-pluto.cpio.gz` | `compression = "gzip"`                                                       |

Keep all `config@N` entries from `pluto.its`. The stock u-boot selects a
configuration from the hardware revision.

`PLUTO_FIT_DTBS` in `pluto-fit.bb` gives the three device trees. Rev.B uses
the AMP device tree (section 8.4). Rev.A and Rev.C use the stock device
trees. They have no CPU1 support and no `qspi-persist` partition.

### 7.2 Device tree post-processing

The stock u-boot environment edits nodes under `/amba`. The ADI kernel names
this node `axi`. The recipe renames the node before it packs the DTB:

```
dtc -q -@ -I dtb -O dts in.dtb | sed 's/axi {/amba {/g' | dtc -q -@ -I dts -O dtb -o out.dtb
```

### 7.3 Output files

| File        | Make procedure                                                         |
| ----------- | ---------------------------------------------------------------------- |
| `pluto.itb` | `mkimage -f pluto.its pluto.itb`                                       |
| `pluto.frm` | Append the ASCII MD5 sum of `pluto.itb` to `pluto.itb`.                |
| `pluto.dfu` | `dfu-suffix -a pluto.dfu -v 0x0456 -p 0xb673` on a copy of `pluto.itb` |

### 7.4 Recipe outline

The `pluto-fit` recipe does not have source code. It collects the outputs of
other recipes from `DEPLOY_DIR_IMAGE`.

```
SUMMARY = "Pluto FIT firmware image"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

inherit deploy nopackages

SRC_URI = "file://pluto.its"
PLUTO_FIT_MAX_SIZE = "0xE00000"
DEPENDS = "u-boot-tools-native dtc-native dfu-util-native"

do_compile[depends] += " \
    virtual/kernel:do_deploy \
    core-image-minimal:do_image_complete \
    pluto-bitstream:do_deploy \
    "

do_compile() {
    # Copy inputs, rename axi to amba, run mkimage, make .frm and .dfu.
    # Stop if pluto.itb is larger than PLUTO_FIT_MAX_SIZE.
}

do_deploy() {
    install -m 0644 ${B}/pluto.itb ${B}/pluto.frm ${B}/pluto.dfu ${DEPLOYDIR}/
}
addtask deploy after do_compile
```

| Line                  | Function                                                                                |
| --------------------- | --------------------------------------------------------------------------------------- |
| `inherit deploy`      | Adds `DEPLOYDIR`. `do_deploy` output goes to `DEPLOY_DIR_IMAGE` through sstate.         |
| `inherit nopackages`  | Removes the packaging tasks. The recipe makes no packages.                              |
| `DEPENDS`             | Build-time dependencies. BitBake builds them first and puts them in the recipe sysroot. |
| `do_compile[depends]` | Task-level dependencies. `do_compile` starts after these tasks complete.                |

`DEPENDS` makes the files of a recipe available in the sysroot. It does not
wait for `do_deploy` or `do_image_complete`. Use `[depends]` for these tasks.

### 7.5 Image settings

Planned settings. Put each setting in the file that its scope needs (section 6.8):

| Variable                            | Value                              | Function                                                            |
| ----------------------------------- | ---------------------------------- | ------------------------------------------------------------------- |
| `IMAGE_FSTYPES`                     | `cpio.gz`                          | Writes the root filesystem as a compressed `cpio` archive.          |
| `INITRAMFS_IMAGE_BUNDLE`            | `0`                                | Keeps the initramfs out of the kernel file. The FIT image holds it. |
| `IMAGE_INSTALL:append`              | `" kernel-module-zynq-remoteproc"` | Adds the remoteproc module (phase 3).                               |
| `ROOTFS_POSTPROCESS_COMMAND:append` | `" pluto_preinstall_ipks"`         | Installs `PLUTO_PREINSTALL_IPKS` (section 9.8.3).                   |

`conf/distro/pluto.conf` adds `package-management` to `EXTRA_IMAGE_FEATURES`.
The feature installs `opkg` and its package database.
`packagegroup-pluto-platform` adds `personality-runtime` and `pluto-bitstream`.

The FIT image must not exceed 14 MB, the size of the platform `qspi-linux`
partition (section 9.8.2).

### 7.6 Default bitstream

The `pluto-bitstream` recipe supplies the platform default bitstream. The
`PLUTO_BITSTREAM` variable in `local.conf` gives the path. If
`PLUTO_BITSTREAM` is empty, the recipe uses the ADI stock `system_top.bit`
from `pluto-jtag-bootstrap` (section 7.7). The recipe puts the bitstream in
two locations:

| Location                              | Use                                         |
| ------------------------------------- | ------------------------------------------- |
| FIT image (`fpga@1`)                  | u-boot loads it at boot.                    |
| `/lib/firmware/pluto-default.bit.bin` | `fpga_load_default` loads it (section 9.2). |

The default bitstream must agree with the AXI peripherals in the Linux base
device tree. It must contain the platform contract items (section 9.9).

### 7.7 ADI JTAG bootstrap files

The `pluto-jtag-bootstrap` recipe fetches `plutosdr-jtag-bootstrap-v0.39.zip`
from the ADI `plutosdr-fw` release. `SRC_URI[sha256sum]` pins the archive.
The fetcher keeps the archive in `DL_DIR`. The layer keeps no binary files.

| File             | Content                                 | Use                              |
| ---------------- | --------------------------------------- | -------------------------------- |
| `ps7_init.tcl`   | PS initialization for the ADI stock HDL | JTAG boot (section 14.4)         |
| `system_top.bit` | ADI stock bitstream                     | JTAG boot, default FIT bitstream |
| `u-boot.elf`     | ADI u-boot (GPL-2.0-or-later)           | JTAG u-boot start (`--uboot`)    |

Output: `${DEPLOY_DIR_IMAGE}/adi-jtag-bootstrap/`. The machine configuration
sets `EXTRA_IMAGEDEPENDS = "pluto-jtag-bootstrap"`. Each image build deploys
the files.

The recipe fetches the files from ADI. The repositories do not distribute
them. `LICENSE = "GPL-2.0-or-later & Proprietary"` records the u-boot license
and the ADI HDL and Vivado output.

## 8. AMP design

### 8.1 Remoteproc driver

| Item              | Value                                                                |
| ----------------- | -------------------------------------------------------------------- |
| Source repository | `https://github.com/Xilinx/linux-xlnx.git`                           |
| Source branch     | `xlnx_rebase_v6.1_LTS` (commit `79905dcde453`)                       |
| Source file       | `drivers/remoteproc/zynq_remoteproc.c`                               |
| Build             | `zynq-remoteproc.bb`, `inherit module` (section 6.7)                 |
| Details           | `meta-pluto-platform/recipes-kernel/zynq-remoteproc/README.md`       |
| Status            | Start, stop, and restart of an ELF program on CPU1 operate. No RPMsg |

Main port items for kernel 6.12 (the README has the full list):

| Old code                                   | Action                                                                   |
| ------------------------------------------ | ------------------------------------------------------------------------ |
| `remove_cpu(1)`, `add_cpu(1)`              | No change. The kernel exports them.                                      |
| `zynq_cpun_start()`                        | No change. The ADI kernel exports this symbol.                           |
| `gic_send_sgi()`, SGI mapping              | Removed. The `amp-pipe` module supplies the interrupt (8.2).             |
| Carve-outs in `parse_fw`                   | Moved to `prepare` with `alloc` and `release` callbacks. `is_iomem` set. |
| `rproc_alloc()`, `rproc_add()`, `remove()` | Replaced with `devm_rproc_alloc()` and `devm_rproc_add()`.               |

### 8.2 Inter-processor interrupt

CPU0 and CPU1 signal each other with a software generated interrupt (SGI) of
the GIC. The `amp-pipe` module uses it as its doorbell (section 8.6). No kernel
patch is necessary, and the interrupt operates with any bitstream.

| Item                | Value                                                                         |
| ------------------- | ----------------------------------------------------------------------------- |
| Interrupt           | SGI 15 in each direction. Each CPU has its own copy of the SGI state.         |
| Linux SGIs          | Linux uses SGI 0 to 7. SGI 8 to 15 are free.                                  |
| Linux, receive      | `irq_create_fwspec_mapping()` and `request_percpu_irq()`                      |
| Linux, send         | `ipi_send_single()` to CPU1                                                   |
| Zephyr, receive     | `IRQ_CONNECT()` and `irq_enable()`                                            |
| Zephyr, send        | `pluto_cpu1_sgi_to_linux()` writes `GICD_SGIR`                                |
| Selection of an SGI | Property `doorbell-sgi` in the two device trees. The values must be the same. |

The kernel exports the Linux functions to modules. A PL mailbox is an
alternative if a project needs more interrupts.

### 8.3 Kernel configuration fragments

`amp.cfg` and `fpga-overlay.cfg`:

```
CONFIG_REMOTEPROC=y
CONFIG_RPMSG_VIRTIO=y
CONFIG_HOTPLUG_CPU=y
CONFIG_OF_OVERLAY=y
CONFIG_OF_CONFIGFS=y
CONFIG_FPGA_REGION=y
CONFIG_OF_FPGA_REGION=y
CONFIG_FPGA_BRIDGE=y
```

`zynq_pluto_defconfig` does not set `CONFIG_REMOTEPROC`, `CONFIG_RPMSG_VIRTIO`,
`CONFIG_OF_OVERLAY`, or `CONFIG_FPGA_BRIDGE` (examined in `/proc/config.gz` on the target). The
`amp.cfg` fragment in the layer sets `CONFIG_REMOTEPROC=y` now. Add the other
options when RPMsg and overlays come. `amp.cfg` also sets the netfilter, NAT, and
`iptables` options for the port forwards (section 9.2). They are built in, so
the image needs no kernel module packages for them. `zynq_pluto_defconfig` sets the options
that `qspi-persist` needs: `CONFIG_MTD`, `CONFIG_MTD_SPI_NOR`,
`CONFIG_SPI_ZYNQ_QSPI`, and `CONFIG_JFFS2_FS`.

### 8.4 Device tree additions

- A `reserved-memory` node with `no-map` for the Zephyr image.
- A `reserved-memory` region for the AMP pipe, and one for the trace buffer and other shared memory.
- A remoteproc node for the `zynq-remoteproc` module.
- An `amp-pipe` node for the `amp-pipe` module (section 8.6).
- An `fpga-region` node for personality overlays.
- The QSPI partitions `qspi-linux` (14 MB) and `qspi-persist` (16 MB) in place of the stock 30 MB `qspi-linux` (section 9.8.2).
- `spi0` with `status = "disabled"`. Section 10 gives the reason.
- No AD9363 node and no ADI AXI core nodes. The Linux RF overlay adds them (section 10).

During P1, use the stock ADI device tree without these changes. Apply the
changes in P2.

Current state: `recipes-kernel/linux/files/zynq-pluto-sdr-revb-amp.dts`
includes `zynq-pluto-sdr-revb.dts` and has these changes:

| Item                                   | Value                                                                             |
| -------------------------------------- | --------------------------------------------------------------------------------- |
| `reserved-memory/cpu1@1f000000`        | `0x1f000000`, 14 MB, `no-map`. CPU1 program memory.                               |
| `reserved-memory/amp-pipe@1fe00000`    | `0x1fe00000`, 1 MB, `no-map`. AMP pipe (section 8.6).                             |
| `reserved-memory/cpu1-shared@1ff00000` | `0x1ff00000`, 1 MB, `no-map`. Trace buffer and other shared memory.               |
| `remoteproc-cpu1`                      | `compatible = "xlnx,zynq_remoteproc"`. Uses the program area and the shared area. |
| `amp-pipe`                             | `compatible = "cweave72,amp-pipe"`. Uses the pipe area and SGI 15.                |
| `partition@qspi-linux`                 | 14 MB in place of 30 MB.                                                          |
| `partition@qspi-persist`               | `0x1000000`, 16 MB.                                                               |
| `partition@qspi-fsbl-uboot`            | `read-only`. Linux does not write the bootloader.                                 |

Linux uses `0x00000000`–`0x1effffff` (496 MB). The last 4 KB page of the area
(`0x1ffff000`) is the `cpu1-hello` status block. The FIT image uses this device
tree for Rev.B.

Do not give the pipe area to the remoteproc node. Remoteproc maps its areas as
non-cacheable memory, but the `amp-pipe` module maps the pipe as cacheable
memory. One area must not have two different mappings.

The stock u-boot puts the initramfs near the top of the Linux memory. On
Rev.B, it ends at approximately `0x1eb29000`, below the CPU1 area. The stock environment sets
`maxcpus=1`. The remoteproc driver starts CPU1 with this setting.

To add a device tree to the kernel recipe:

1. Put `zynq-pluto-sdr-revb-amp.dts` in `recipes-kernel/linux/files/`.
2. Add `file://zynq-pluto-sdr-revb-amp.dts` to `SRC_URI`.
3. Copy the file to `arch/arm/boot/dts/xilinx/` in a `do_configure:prepend` function.
4. Add `xilinx/zynq-pluto-sdr-revb-amp.dtb` to `KERNEL_DEVICETREE`.

### 8.5 Zephyr requirements

The project builds Zephyr in a separate `west` workspace. The Zephyr board
`pluto_cpu1` must obey these rules:

- Link the image into the `reserved-memory` carve-out.
- Do not initialize the GIC distributor. Linux owns it.
- Do not initialize the PL310 L2 cache controller. Linux owns it.
- Do not initialize the SCU. Linux owns it.
- Supply a remoteproc resource table.
- For the console, write only the TX FIFO of the Linux console UART (PS
  UART1). Do not configure the UART, use its interrupt, or read its RX path.
  Linux owns the UART. A PL UART or RPMsg is also permitted.
- Do not write the SLCR MIO pin configuration. The FSBL and Linux own it. Do not enable Zephyr `pinctrl` for PS pins.
- Do not access the PS GPIO controller. Do not enable the Zephyr PS GPIO driver (`xlnx,ps-gpio`). Linux owns the controller.
- Control FPGA I/O through project PL peripherals only (section 10.5).
- Enable only the PS peripherals that the personality gives to Zephyr. Set all other PS nodes to `status = "disabled"`.

The Zephyr board device tree describes the hardware at build time. The `west`
build compiles it into `zephyr.elf`. For each personality, these three items
must agree:

| Item                                  | Owner                   | Contents                               |
| ------------------------------------- | ----------------------- | -------------------------------------- |
| Bitstream                             | Project HDL flow        | PL peripherals and AXI addresses       |
| Linux overlay (`.dtbo`)               | Project HDL flow        | PL peripherals that Linux uses         |
| Zephyr board device tree and overlays | Zephyr `west` workspace | PL and PS peripherals that Zephyr uses |

A peripheral must appear in the Linux overlay or in the Zephyr device tree.
It must not appear in both.

#### Implementation

The board `pluto_cpu1` is in the Zephyr workspace repository `zephyr-common`
(`boards/adi/pluto_cpu1`). The board manual `README.md` in that directory
tells how the board operates and why. The board uses Zephyr v4.0.0 without a
patch. The test application is `applications/pluto_hello`.

The upstream Zynq-7000 support assumes that Zephyr owns the chip. The board
prevents seven upstream behaviors. Only the tests on the hardware showed five
of them:

| Upstream behavior                                           | Effect on Linux or CPU1                                     | Board change                                     |
| ----------------------------------------------------------- | ----------------------------------------------------------- | ------------------------------------------------ |
| The GIC driver disables and configures the full distributor | All Linux interrupts stop                                   | Own interrupt layer, banked and per-IRQ writes   |
| The vector table is copied to address 0                     | Zephyr writes Linux memory                                  | VBAR points to a table in the image              |
| The SoC reset hook sets VBAR to 0 and writes the SLCR       | Exceptions go to Linux memory                               | `CONFIG_SOC_RESET_HOOK=n`                        |
| No L1 cache invalidation before the MMU starts              | Random data from the caches after the reset                 | Invalidate the L1 caches in the early start code |
| The vector table page is mapped never-execute               | Prefetch abort loop at the first exception                  | Second vector table in `.text`                   |
| RAM is Shareable, and CPU1 starts with ACTLR.SMP = 0        | `STREX` always fails, atomics do not stop                   | Set ACTLR.SMP (not ACTLR.FW)                     |
| The branch prediction stays off after the reset             | CPU1 runs slowly. The AMP pipe has one quarter of its speed | Set SCTLR.Z in the early start code              |

Two more items differ from the upstream Zybo board. Linux sets the global
timer prescaler to 2, so the Zephyr timer clock is 166,666,665 Hz. And the
console shares the Linux console UART: Zephyr writes only the TX FIFO and
adds the prefix `[cpu1] ` to each line.

The board also prepares a later step. It connects shared interrupts per IRQ,
for the interrupt line from the project PL interrupt controller.

Memory map:

| Range                     | Size    | Use                                  |
| ------------------------- | ------- | ------------------------------------ |
| `0x1F000000`–`0x1FDFFFFF` | 14 MB   | Zephyr image, data, heap, and stacks |
| `0x1FE00000`–`0x1FEFFFFF` | 1 MB    | AMP pipe (section 8.6)               |
| `0x1FF00000`–`0x1FF03FFF` | 16 KB   | RAM console (trace option)           |
| `0x1FF04000`–`0x1FFFFFFF` | 1008 KB | Free (vrings, RPMsg)                 |

### 8.6 AMP pipe: `amp-pipe`

The AMP pipe moves data between Linux and Zephyr through shared memory. It
gives a data channel for programs and a network link to the Zephyr network
stack.

| Part          | Linux                                | Zephyr (`zephyr-common`)                        |
| ------------- | ------------------------------------ | ----------------------------------------------- |
| Core driver   | Module `amp_pipe.ko` (`amp-pipe.bb`) | `drivers/amp_pipe`, `CONFIG_AMP_PIPE`           |
| Data channel  | `/dev/amp_pipe0`                     | `amp_pipe_read()`, `amp_pipe_write()`           |
| Network link  | Interface `amp0`, `192.168.3.1/24`   | `drivers/net/eth_amppipe`, `CONFIG_ETH_AMPPIPE` |
| Doorbell      | SGI 15 (section 8.2)                 | SGI 15                                          |
| Shared header | `files/amp_pipe_shm.h` (copy)        | `drivers/amp_pipe/amp_pipe_shm.h` (master)      |

Details of the device, the interface, and the test results:
`meta-pluto-platform/recipes-kernel/amp-pipe/README.md`.

#### Shared memory

| Offset    | Size       | Content                                    |
| --------- | ---------- | ------------------------------------------ |
| `0x00000` | 4 KB       | States of the two systems and ring indexes |
| `0x02000` | 2 x 256 KB | Network rings, one for each direction      |
| `0x82000` | 2 x 128 KB | Data rings, one for each direction         |

Linux clears the rings before each start of CPU1. The link comes up when
Zephyr is ready. It goes down when CPU1 stops.

#### Shared header: two copies

The header `amp_pipe_shm.h` defines the shared memory. Yocto does not read the
Zephyr workspace, so the layer has a **copy** of the header. The two files must
be identical. To change the header:

1. Change the master in `zephyr-common`.
2. If the layout or the protocol changes, increment `AMP_ABI_VERSION`.
3. Run the test `tests/amp_pipe` in `zephyr-common`.
4. Copy the master to `meta-pluto-platform/recipes-kernel/amp-pipe/files/`.
5. Run `scripts/check-amp-pipe-abi.sh`.

The link stays down if the two systems have different ABI versions.

#### Network

```
client -- usb0 192.168.2.1:13001 -- iptables DNAT -- amp0 192.168.3.1 ==== Zephyr 192.168.3.2:3001
```

`amp0` is a routed interface with its own subnet. The platform sets its address
at boot. The Zephyr application sets its own address and the gateway
`192.168.3.1`. The `usb0` configuration does not change.

A personality forwards ports of the Pluto to Zephyr (section 9.2). The Zephyr
server sees the address of the client, because the DNAT rule changes only the
destination.

| Client           | Address                                     |
| ---------------- | ------------------------------------------- |
| Program on Linux | `192.168.3.2:<Zephyr port>`                 |
| Host PC on USB   | `192.168.2.1:<forwarded port>`              |
| Different LAN PC | A tunnel through the host PC (section 14.6) |

## 9. FPGA personality model

### 9.1 Responsibilities

The platform supplies the personality infrastructure. The platform does not
know the function of a personality.

| Item              | Platform (this workspace)                                      | Project                                  |
| ----------------- | -------------------------------------------------------------- | ---------------------------------------- |
| Bitstream         | Supplies the script functions. Supplies the default bitstream. | Makes it in the project HDL flow.        |
| Zephyr ELF        | Supplies the script functions.                                 | Makes it with the `west` build.          |
| Linux overlay     | Supplies the script functions.                                 | Makes it, if Linux uses a PL peripheral. |
| Manifest          | Reads it.                                                      | Writes it.                               |
| Scripts           | Runs them in name order (`personality`).                       | Writes them.                             |
| Package (`.ipk`)  | Supplies `opkg`.                                               | Makes it in `pluto-personalities`.       |
| Platform contract | Defines it. Publishes a version.                               | Obeys it.                                |

A project does not need a Yocto layer. A project needs a Yocto layer only to
add Linux software, for example Linux applications or Linux drivers.

### 9.2 Personality contents

A personality has ordered scripts and firmware files. The scripts define the
start sequence and the stop sequence.

| Target path                                  | Required | Content                                                          |
| -------------------------------------------- | -------- | ---------------------------------------------------------------- |
| `/opt/personalities/<name>/personality.conf` | Yes      | Name, version, contract version, description (section 9.3).      |
| `/opt/personalities/<name>/NN_<word>.sh`     | Yes      | Ordered scripts. A personality has one script or more.           |
| `/lib/firmware/<name>/fpga.bin`              | No       | Bitstream in `.bit.bin` format (Vivado `bootgen`).               |
| `/lib/firmware/<name>/zephyr.elf`            | No       | CPU1 program. It contains the compiled Zephyr device tree.       |
| `/lib/firmware/<name>/<overlay>.dtbo`        | No       | Linux device tree overlay. The kernel needs `CONFIG_OF_OVERLAY`. |

The FPGA manager and remoteproc read firmware paths relative to
`/lib/firmware`.

#### Script rules

- The name has the form `NN_<word>.sh`. `NN` is two digits. The tool ignores other files.
- The tool gives each script one argument: `start` or `stop`.
- `start` runs the scripts in ascending name order. `stop` runs them in descending name order.
- A script returns 0 on success. Any other value is an error.
- `stop` must accept a partially complete `start` of the same script.

The tool sets these variables for each script:

| Variable             | Value                       |
| -------------------- | --------------------------- |
| `PERSONALITY_NAME`   | `<name>`                    |
| `PERSONALITY_DIR`    | `/opt/personalities/<name>` |
| `PERSONALITY_FW`     | `<name>`                    |
| `PERSONALITY_FW_DIR` | `/lib/firmware/<name>`      |

Example, `20_load_fpga.sh`:

```
. /usr/lib/personality/functions.sh

case $1 in
    start) fpga_load "$PERSONALITY_FW/fpga.bin" ;;
    stop)  fpga_load_default ;;
esac
```

#### Script functions

`/usr/lib/personality/functions.sh` supplies these functions. File names are
relative to `/lib/firmware`.

| Function                                              | Operation                                                               |
| ----------------------------------------------------- | ----------------------------------------------------------------------- |
| `fpga_load <file>`                                    | Loads a bitstream. Makes sure that the state is `operating`.            |
| `fpga_load_default`                                   | Loads `pluto-default.bit.bin`.                                          |
| `cpu1_start <file>`                                   | Stops CPU1 if it runs. Then starts CPU1 with the ELF.                   |
| `cpu1_stop`                                           | Stops CPU1 if it runs.                                                  |
| `drv_unbind <bus> <driver> <device>`                  | Removes a device from its driver.                                       |
| `drv_bind <bus> <driver> <device>`                    | Attaches a device to its driver.                                        |
| `port_forward_add <port> <address>:<port> [tcp\|udp]` | Forwards a port of the Pluto, for example to Zephyr. Sets `ip_forward`. |
| `port_forward_remove`                                 | Removes all port forwards. Restores `ip_forward`.                       |
| `overlay_apply <file>`                                | Applies an overlay through configfs. Not tested on hardware.            |
| `overlay_remove`                                      | Removes the overlay. Not tested on hardware.                            |
| `log <message>`                                       | Writes a message to stderr and syslog.                                  |

The port forwards are DNAT rules in the `nat` chain `personality`. The chain
exists only while a personality has port forwards. These functions need the
contract version 1.2.

### 9.3 Manifest: `personality.conf`

```
NAME="pluto-demo"
VERSION="0.1.0"
CONTRACT="1.0"
DESCRIPTION="pluto_demo PL design with pluto_hello_fpga on CPU1"
```

| Field         | Value                                                                     |
| ------------- | ------------------------------------------------------------------------- |
| `NAME`        | Lowercase letters, digits, and `-`. Do not use `runtime`.                 |
| `VERSION`     | Version of the personality.                                               |
| `CONTRACT`    | Contract version that the personality obeys, `MAJOR.MINOR` (section 9.9). |
| `DESCRIPTION` | One line.                                                                 |

`make ipk` generates this file from the project parameters (section 9.5).
The target tool reads it only for `list` and `status`. It does not execute
the file.

### 9.4 Package format

File name: `personality-<name>_<version>_all.ipk`

| Member           | Content                                                     |
| ---------------- | ----------------------------------------------------------- |
| `debian-binary`  | The text `2.0`.                                             |
| `control.tar.gz` | `control` file and the `prerm` script.                      |
| `data.tar.gz`    | `./opt/personalities/<name>/` and `./lib/firmware/<name>/`. |

The `.ipk` file is an `ar` archive of these three members, in this sequence.

Important fields of the `control` file:

```
Package: personality-<name>
Version: <VERSION>
Architecture: all
Depends: personality-runtime (>= <MAJOR.MINOR>), personality-runtime (<< <MAJOR+1>.0)
```

| Field               | Function                                                                     |
| ------------------- | ---------------------------------------------------------------------------- |
| `Architecture: all` | `opkg` installs the package on any architecture.                             |
| `Depends`           | `opkg` refuses the package if the platform contract version is out of range. |

`prerm` script: if the personality is active, it runs `personality stop`.
Thus `opkg` stops the personality before it removes or replaces the files.

Do not put the `./` entry into the archives. `opkg` reads it as a file with
an empty name and shows errors at an upgrade.

### 9.5 Make a package: `pluto-personalities`

The repository [pluto-personalities](https://github.com/cweave72/pluto-personalities)
contains the personalities and the packer. It does not need Yocto. Each
personality is one directory with a parameter file and the `init/` scripts.

```
cd pluto-personalities/<name>
make ipk
```

The repository README gives the full procedure: the source repositories,
the parameters, the package installation, and the steps for a new
personality.

### 9.6 Target tool: `personality`

| Command                                     | Operation                                                                                              |
| ------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| `opkg install <file.ipk>`                   | Installs or upgrades a personality. Does not start it.                                                 |
| `opkg install --force-reinstall <file.ipk>` | Installs the same version again.                                                                       |
| `opkg remove personality-<name>`            | Stops the personality if it is active. Removes it.                                                     |
| `personality start <name>`                  | Stops the active personality. Then starts `<name>`.                                                    |
| `personality stop`                          | Stops the active personality.                                                                          |
| `personality restart`                       | Stops and starts the active personality.                                                               |
| `personality status`                        | Shows the active and the default personality, the FPGA state, and the CPU1 state.                      |
| `personality list`                          | Shows the installed and the stored personalities. `*` identifies the active one.                       |
| `personality store <file.ipk>`              | Installs the package and keeps it in flash. Replaces the stored version.                               |
| `personality unstore <name>`                | Removes the package from flash. Clears the default if it is `<name>`. The personality stays installed. |
| `personality default <name>`                | Starts `<name>` at each boot. The personality must be in flash.                                        |
| `personality default none`                  | Clears the default.                                                                                    |
| `personality default`                       | Shows the default.                                                                                     |
| `personality format-persist`                | Erases all stored packages and the default. Asks for `yes`.                                            |

The `personality-runtime` recipe in `meta-pluto-platform` supplies the tool
and `functions.sh`. `packagegroup-pluto-platform` adds it to all images.
The `package-management` image feature adds `opkg` and the package database.
Without the database, `opkg` cannot find `personality-runtime`.

### 9.7 Start and stop sequences

#### 9.7.1 Start

1. Get the lock `/run/personality/lock`. Stop with an error if a different command has it.
2. If a personality is active, do the stop sequence.
3. Run each script with `start`, in ascending order.
4. Write the name to `/run/personality/active`.

If a script fails, the tool goes back:

1. It runs `stop` for the failed script and all scripts before it, in descending order.
2. It returns 1. No personality is active.

#### 9.7.2 Stop

1. Run each script with `stop`, in descending order. If a script fails, continue with the next script.
2. Remove `/run/personality/active`.

The tool returns 1 if a script failed.

#### 9.7.3 Example: `pluto-demo`

The scripts are in `pluto-demo/init/` in `pluto-personalities`.

| Script             | `start`                                    | `stop`                                   |
| ------------------ | ------------------------------------------ | ---------------------------------------- |
| `10_adi_unbind.sh` | Unbinds the 6 ADI PL devices.              | Binds them again.                        |
| `20_load_fpga.sh`  | Stops CPU1. Loads `fpga.bin`.              | Stops CPU1. Loads the default bitstream. |
| `30_start_cpu1.sh` | Starts `zephyr.elf` on CPU1.               | Stops CPU1.                              |
| `40_iptables.sh`   | Forwards port 13001 to `192.168.3.2:3001`. | Removes the port forwards.               |

`pluto_hello_fpga` has no network. The port forward is for Zephyr applications
with an RPC server, for example `pluto_ad9361`.

The base device tree still has the ADI PL nodes (section 8.4). Thus this
personality must unbind the ADI drivers before it loads its bitstream.

A driver probe reads the ADI cores. If the default bitstream is not in the
PL, the read can cause an external abort in the kernel. `20_load_fpga.sh`
makes the file `/run/personality/pluto-demo.pl` while its bitstream is in the
PL. If the file exists, `10_adi_unbind.sh` does not bind the drivers.

#### 9.7.4 Example: `pluto-net`

The scripts are in `pluto-net/init/` in `pluto-personalities`. The personality
has no bitstream.

| Script             | `start`                                    | `stop`                     |
| ------------------ | ------------------------------------------ | -------------------------- |
| `30_start_cpu1.sh` | Starts `zephyr.elf` on CPU1.               | Stops CPU1.                |
| `40_iptables.sh`   | Forwards port 13001 to `192.168.3.2:3001`. | Removes the port forwards. |

### 9.8 Storage

#### 9.8.1 RAM

The stock u-boot starts the kernel with `rootfstype=ramfs root=/dev/ram0 rw`.
The root filesystem is in RAM and is writable. `opkg install` writes the
personality files and the `opkg` database to RAM. A reboot removes all
installed personalities. To keep a personality, store it in flash.

#### 9.8.2 Flash persistence

The Rev.B AMP device tree divides the stock `qspi-linux` partition into
two partitions (section 3.1):

| Label          | Offset      | Size  | Content                                 |
| -------------- | ----------- | ----- | --------------------------------------- |
| `qspi-linux`   | `0x200000`  | 14 MB | FIT firmware image                      |
| `qspi-persist` | `0x1000000` | 16 MB | JFFS2 filesystem, mounted at `/persist` |

`/persist` contents:

| Path                                | Content                                              |
| ----------------------------------- | ---------------------------------------------------- |
| `/persist/personalities/<name>.ipk` | Stored packages                                      |
| `/persist/default`                  | Name of the default personality                      |
| `/persist/starting`                 | Exists only while the boot script starts the default |

`qspi-persist` stores packages, not installed files. This decreases flash
writes. The `opkg` database in RAM always agrees with the installed files.

The file name does not contain the version. A new version replaces the old
package in one rename. If the power stops during `personality store`, the
old or the new package is complete. The tool reads the name and the version
from the package.

`/persist` is read-only. The tool makes it writable only for a write.

An erased partition is an empty JFFS2 filesystem. It needs no format. If the
partition contains other data and the mount fails, use
`personality format-persist`.

##### Boot script

`/etc/init.d/personality` runs `personality boot` in the background. It
starts after the network and ssh. A bad personality cannot block the boot,
the console, or ssh. The messages go to `/var/log/messages`.

1. Mount `qspi-persist` at `/persist`. If this fails, stop.
2. Install each package in `/persist/personalities/`.
3. If there is no default, stop.
4. If `/persist/starting` exists, do not start the default. Stop.
5. Make `/persist/starting`. Start the default.
6. Wait 10 seconds. Then remove `/persist/starting`.

If the default stops Linux, `/persist/starting` stays in flash. The next boot
does not start the default. `personality status` then shows:

```
default: <name> (start at boot not complete)
```

A power-off before the end of step 6 gives the same result. To use the
default again, run `personality default <name>`.

##### Flash bank and resets

The flash (N25Q256A, 32 MB) uses 3-byte addresses. A bank register in the
flash selects the lower or the upper 16 MB. `qspi-persist` is in the upper
16 MB. The kernel selects the lower bank at a normal shutdown, but not at a
crash. If the upper bank is active at a reset, the BootROM reads the wrong
data. The board then does not boot until a power cycle.

Thus the tool reads from `qspi-linux` after each use of `/persist`. This read
selects the lower bank. A different program that reads `/persist` can leave
the upper bank active. Use only the `personality` tool for `/persist`.

##### Stock u-boot

The stock u-boot does not change. It reads only `fit_size` bytes from
`0x200000` (`include/configs/zynq_pluto_sdr.h`, ADI u-boot
`adi-xlnx-u-boot-2025.1-y`):

```
sf read ${fit_load_address} 0x200000 ${fit_size}
```

A DFU firmware write sets `fit_size` to the file size. If the FIT check fails,
u-boot reads the full 30 MB. This is slower but safe.

The DFU entry `firmware.dfu` permits a 30 MB write. A file larger than 14 MB
overwrites `qspi-persist`. The `pluto-fit` recipe stops the build at 14 MB.
As an added safety, change the `firmware.dfu` size in the u-boot variable
`dfu_sf_info` to `0xE00000`.

##### Capacity and wear

The `pluto-demo` package uses 0.35 MB. An empty partition has 15.5 MB
available.

QSPI NOR flash has a limited number of erase cycles per sector. The tool
writes to flash only for `store`, `unstore`, `default <name>`, and
`format-persist`. A boot with a default writes and removes one empty file.

##### Hardware checks

| Check                                                                  | Result     |
| ---------------------------------------------------------------------- | ---------- |
| A DFU write of a 9.3 MB FIT image does not change `qspi-persist`       | Passed     |
| A stored default starts after a power cycle                            | Passed     |
| A default that resets the board does not start at the next boot        | Passed     |
| A power-off during repeated `store` commands leaves a complete package | Passed     |
| A FIT image of almost 14 MB boots                                      | Not tested |
| The board boots without `fit_size` in the u-boot environment           | Not tested |

#### 9.8.3 Preinstall at build time (planned)

A release image can contain personalities. Set the package paths in
`local.conf`:

```
PLUTO_PREINSTALL_IPKS = "/path/to/personality-a_1.0_all.ipk /path/to/personality-b_2.1_all.ipk"
```

The image recipe installs them into the root filesystem with `opkg-native`.
Preinstalled personalities use space in the 14 MB `qspi-linux` partition.

### 9.9 Platform contract

The platform contract is the set of fixed items that each project HDL design
and each Zephyr board must obey. The platform publishes it in
`docs/platform_contract.md` (phase P2).

| Item                  | Content                                                                                                              |
| --------------------- | -------------------------------------------------------------------------------------------------------------------- |
| CPU1 memory           | Address and size of the Zephyr carve-out.                                                                            |
| Shared memory         | Address, size, and layout of the AMP pipe (section 8.6).                                                             |
| Doorbell              | SGI 15 in each direction (section 8.2).                                                                              |
| Resource table        | Format and location that the remoteproc driver expects.                                                              |
| PS7 configuration     | DDR, MIO, and default PL clock settings. The FSBL sets them. Each project HDL design must use the same PS7 settings. |
| Reserved PL addresses | AXI address ranges that the platform uses. Projects must not use them.                                               |
| AD9363 rules          | Section 10.                                                                                                          |
| Package format        | Sections 9.2 to 9.4.                                                                                                 |

Contract versions use `MAJOR.MINOR`:

| Change              | Version change | Effect on installed personalities |
| ------------------- | -------------- | --------------------------------- |
| Compatible addition | `MINOR` + 1    | They continue to operate.         |
| Incompatible change | `MAJOR` + 1    | `opkg` refuses them.              |

The `personality-runtime` package version is the contract version. Version 1.2
adds `port_forward_add` and `port_forward_remove`.

### 9.10 Limits

- Only one personality is active at a time.
- The FSBL sets the PL clock rates at boot. A bitstream load does not change them. A personality that needs other rates must supply an overlay that sets `assigned-clock-rates`.
- A Linux RF personality must use an overlay when the base device tree has no ADI PL nodes. Overlay removal unbinds the Linux AD9363 drivers.
- Only Rev.B has the `qspi-persist` partition.
- Installed personalities use RAM. The Zephyr carve-out also uses RAM.

## 10. AD9363 ownership

### 10.1 Driver compatibility

The AD9363 uses the AD9361 driver in Linux and in no-OS.

| Driver    | Location                         | AD9363 selection                                      |
| --------- | -------------------------------- | ----------------------------------------------------- |
| ADI Linux | `drivers/iio/adc/ad9361.c`       | `compatible = "adi,ad9363a"` (device ID `ID_AD9363A`) |
| ADI no-OS | `drivers/rf-transceiver/ad9361/` | `dev_sel = ID_AD9363A` in the init parameters         |

The drivers apply these AD9363 limits:

| Parameter                  | AD9363                    | AD9361                                  |
| -------------------------- | ------------------------- | --------------------------------------- |
| Carrier frequency          | 325 MHz to 3.8 GHz        | 70 MHz (RX) or 46.875 MHz (TX) to 6 GHz |
| RF bandwidth               | 20 MHz maximum            | 56 MHz maximum                          |
| Multi-chip synchronization | Not supported (`-ENODEV`) | Supported                               |

### 10.2 Personality types

Each personality gives the AD9363 to one processor:

| Type      | AD9363 driver                | HDL interface logic             | Linux overlay contents                          |
| --------- | ---------------------------- | ------------------------------- | ----------------------------------------------- |
| Linux RF  | ADI Linux `ad9361`           | ADI `axi_ad9361` and `axi_dmac` | `spi0` enabled, AD9363 node, ADI AXI core nodes |
| Zephyr RF | ADI no-OS `ad9361` in Zephyr | Project HDL                     | No AD9363 node. No `spi0` change.               |

The Linux RF type gives a generic build. The top-level FPGA design includes the
ADI interface logic. Linux tools, for example `libiio`, then operate the AD9363.

### 10.3 SPI controller

The AD9363 connects to the PS SPI controller `spi0`. Only one processor can
own `spi0`.

| Type      | `spi0` owner | Device tree setting                                                                                         |
| --------- | ------------ | ----------------------------------------------------------------------------------------------------------- |
| Linux RF  | Linux        | The Linux RF overlay sets `status = "okay"` and adds the AD9363 node.                                       |
| Zephyr RF | Zephyr       | The Linux base device tree keeps `status = "disabled"`. The Zephyr device tree enables its `cdns,spi` node. |

As an alternative, the project HDL can add an AXI Quad SPI controller for
Zephyr. Zephyr supports it (`xlnx,xps-spi-2.00.a`). The HDL then routes the
AD9363 SPI pins to the PL controller.

### 10.4 Control GPIOs

The stock Pluto device tree connects two AD9363 control pins to PS GPIO:

| AD9363 pin | Stock connection  |
| ---------- | ----------------- |
| `RESETB`   | `gpio0` 67 (EMIO) |
| `EN_AGC`   | `gpio0` 66 (EMIO) |

Linux owns the PS GPIO controller. Linux also uses it for other pins, for
example the USB PHY reset (`gpio0` 52).

Rule: Zephyr controls FPGA I/O through project PL peripherals only. Zephyr
does not access the PS GPIO controller. This rule applies to the AD9363
control pins and to all other FPGA I/O.

| Personality type | AD9363 control pin connection                                |
| ---------------- | ------------------------------------------------------------ |
| Linux RF         | PS GPIO EMIO, as in the stock design. Linux drives the pins. |
| Zephyr RF        | Project PL peripheral. Zephyr drives the pins.               |

### 10.5 Project PL peripheral for Zephyr I/O

The project HDL adds a PL peripheral for each group of FPGA I/O that Zephyr
controls. The peripheral can be a project design or a standard IP, for
example Xilinx `axi_gpio`. Zephyr owns these peripherals. Linux does not know
about them.

HDL procedure:

1. Add the peripheral to the block design.
2. Connect its AXI slave port to `M_AXI_GP0` through the AXI interconnect.
3. Give it an address that no other AXI peripheral uses.
4. In the top level, connect the peripheral outputs to the AD9363 `RESETB` and `EN_AGC` pins.
5. Remove the EMIO connections to these pins.
6. Add other control pins, for example `ENABLE` and `TXNRX`, if no-OS needs them.

Linux procedure:

1. Do not put the peripheral in the Linux overlay.
2. Do not put `reset-gpios` or `en_agc-gpios` for the AD9363 in the Linux device tree.

Zephyr procedure:

1. Add a node for the peripheral to the Zephyr board device tree.
2. Set `reg` to the address from HDL step 3.
3. Select the driver:
   - For a project peripheral, write a Zephyr driver and a device tree binding in the Zephyr application or a Zephyr module.
   - For Xilinx `axi_gpio`, use `compatible = "xlnx,xps-gpio-1.00.a"`. This enables `CONFIG_GPIO_XLNX_AXI` by default.
4. Connect the no-OS GPIO abstraction (`no_os_gpio`) to the Zephyr driver.
5. Give the no-OS init parameters the pin numbers for `RESETB` and `EN_AGC`.

Results:

- Zephyr and Linux share no GPIO registers.
- Linux can reset or reload the FPGA without a change to PS GPIO state.
- Each Zephyr driver initializes only its own PL peripheral.

## 11. JTAG with the HS3

### 11.1 Cable

| Side           | Connector                 |
| -------------- | ------------------------- |
| ADALM-UARTJTAG | 10-pin ribbon             |
| JTAG-HS3       | Xilinx 14-pin, 2 mm pitch |

Make an adapter cable. Check the pinout and VREF before you apply power.

### 11.2 Tools

| Tool                                | Use                                                                                              |
| ----------------------------------- | ------------------------------------------------------------------------------------------------ |
| Vivado/Vitis `hw_server` and `xsdb` | Native HS3 support. Bootloader recovery. CPU1 debug.                                             |
| OpenOCD                             | `interface/ftdi/digilent-hs3.cfg` and a Zynq-7000 target configuration. GDB access to each core. |

### 11.3 Procedures

- RAM boot of Linux: section 14.4.
- Bootloader recovery: run `scripts/jtag/pluto-jtag-boot.sh --uboot`. The script loads `u-boot.elf` into DDR.
- CPU1 debug: attach to Cortex-A9 core 1. Linux continues on core 0.

### 11.4 Observed behavior with the ADALM-UARTJTAG

The adapter has a JTAG BOOT jumper. The jumper connects `MIO5` to GND. `MIO5`
has two functions: it selects the boot mode at power-on, and it is the QSPI
data line `IO3`. The Pluto Rev.B schematic shows the connection.

| Jumper    | Boot at power-on | QSPI flash    | Serial console         |
| --------- | ---------------- | ------------- | ---------------------- |
| Installed | JTAG             | Not available | Only after a JTAG boot |
| Removed   | QSPI flash       | Available     | Available              |

For a JTAG boot, install the jumper and connect the power. The schematic then
tells you to remove the jumper. This makes the flash available again.

The table below gives the observations with the jumper installed.

| Item                               | Observation                                                                                                        |
| ---------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| JTAG chain                         | `arm_dap` (idcode `4ba00477`), `xc7z010` (idcode `13722093`).                                                      |
| Boot mode (`BOOT_MODE` 0xF800025C) | 0 (JTAG). The BootROM runs no code from QSPI. CPU0 waits for the debugger with the MMU and the caches off.         |
| QSPI flash                         | u-boot and Linux read JEDEC ID `00 00 00`. The flash is available again after you remove the jumper.               |
| Flash after a JTAG boot            | Remove the jumper. Then run `echo spi1.0 > /sys/bus/spi/drivers/spi-nor/bind`.                                     |
| Hardware revision                  | u-boot `adi_hwref` gives `config@9` (XADC VP/VN 899). `config@9` uses `fdt@2`, `zynq-pluto-sdr-revb-amp.dtb`.      |
| Cable drivers                      | Run `install_drivers` from `<Vivado>/data/xicom/cable_drivers/lin64/install_script/install_drivers/` as root once. |

`adi_hwref` reads the XADC VP/VN channel. The result in units of 1/1000 of
full scale, divided by 100 and rounded, gives `config@N`. A JEDEC ID check
identifies Rev.A before the XADC read.

## 12. Phases

| Phase                    | Work                                                                                                                                       | Exit criterion                                                                                                                                              |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| P0 Workspace             | Submodules, `init_build.sh`, `.gitignore`, `meta-pluto-platform` skeleton, templates                                                       | `bitbake-layers show-layers` lists all layers. `bitbake -p` parses without errors.                                                                          |
| P1 Linux                 | Machine, distro, kernel, device tree, initramfs, FIT                                                                                       | DFU RAM boot gives a login prompt on `ttyPS0`. QSPI boot from `pluto.frm` gives a login prompt.                                                             |
| P2 Personalities         | Platform default bitstream, `personality` tool and boot script, `pluto-personalities` packages, `qspi-persist`, platform contract document | A package made outside Yocto installs, starts, and stops. A stored package starts after a power cycle. A DFU firmware write does not change `qspi-persist`. |
| P3 AMP                   | `zynq-remoteproc` module, Zephyr `pluto_cpu1` board, `amp-pipe` module                                                                     | Zephyr starts on CPU1. Stop and restart operate correctly. The AMP pipe moves data and network traffic in both directions.                                  |
| P4 Boot chain (optional) | FSBL or u-boot SPL from project HDL `ps7_init`, `boot.bin`, `meta-arm`, `meta-xilinx-core`                                                 | JTAG recovery operates. QSPI boot operates with the new `boot.bin`.                                                                                         |

During P1, use any bitstream that agrees with the device tree. Replace it with
the project HDL default bitstream in P2.

## 13. Risks

| Risk                                                                                                       | Mitigation                                                                                                                             |
| ---------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| GCC 15 on Wrynose causes warnings or errors in ADI 6.12 drivers.                                           | Add kernel patches in `meta-pluto-platform`. Disable `-Werror` for specific drivers.                                                   |
| The two copies of `amp_pipe_shm.h` become different.                                                       | Run `scripts/check-amp-pipe-abi.sh`. The link stays down if the ABI versions are different.                                            |
| Zephyr changes GIC, L2, or SCU state and stops Linux.                                                      | Apply the rules in 8.5. The `pluto_cpu1` board prevents the known upstream behaviors (8.5). Test with JTAG attached.                   |
| Zephyr and Linux write the shared console UART at the same time.                                           | Zephyr lines can appear inside Linux lines. Linux can lose a character in a large burst. Use the shared console for debug output only. |
| Zephyr and Linux change the same `GICD_ICFGRn` register at the same time.                                  | Connect the Zephyr shared interrupts when Zephyr starts. Assign each SPI to one system only.                                           |
| Zephyr stops after a fatal error, but Linux shows `running`.                                               | Look at the console. Restart CPU1. Add a crash notification with the AMP pipe doorbell.                                                |
| The FIT image exceeds 14 MB and overwrites `qspi-persist`.                                                 | `pluto-fit` stops the build at 14 MB. Limit `firmware.dfu` to 14 MB in the u-boot environment.                                         |
| A DFU firmware write erases `qspi-persist`.                                                                | Tested with a 9.3 MB image: the write does not change `qspi-persist` (section 9.8.2).                                                  |
| A crash leaves the flash in the upper bank. The board then does not boot until a power cycle.              | The `personality` tool selects the lower bank after each use of `/persist` (section 9.8.2).                                            |
| A project HDL design uses different PS7 settings.                                                          | The platform contract fixes the PS7 settings (section 9.9).                                                                            |
| A client sends unwanted data to a forwarded port. The RPC server has no authentication.                    | Forward only the necessary ports. Use the Pluto only on a trusted network.                                                             |
| A personality obeys a different contract version.                                                          | The `opkg` dependencies refuse it.                                                                                                     |
| An incorrect HS3 adapter cable damages the board.                                                          | Check pinout and VREF before power-up.                                                                                                 |
| Linux and Zephyr both access `spi0` or the AD9363 control pins.                                            | Apply the ownership rules in section 10.                                                                                               |
| Zephyr accesses the PS GPIO controller and changes Linux pins.                                             | Zephyr uses project PL peripherals only (section 10.5). Do not enable `xlnx,ps-gpio` in Zephyr.                                        |
| The bitstream, Linux overlay, and Zephyr device tree do not agree.                                         | Review the three items for each personality (section 8.5).                                                                             |
| A QSPI write replaces the ADI firmware and its mass-storage update.                                        | Keep the stock u-boot. Use u-boot DFU mode for recovery.                                                                               |
| The FIT image is 10,085,438 bytes (limit 14,680,064 bytes). The rootfs has no zImage and no X11 libraries. | Check the size after package additions. Remove packages or compress the bitstream data.                                                |
| CPU1 is not guaranteed on the `XC7Z010-1CLG225C4334` part.                                                 | Test CPU1 on each board. Keep a single-core Linux boot.                                                                                |

## 14. Target procedures

### 14.1 DFU RAM boot (no QSPI write)

Remove the JTAG BOOT jumper from the ADALM-UARTJTAG (section 11.4).

1. On the Pluto, start the RAM DFU mode:

   | Running firmware   | Command                                              |
   | ------------------ | ---------------------------------------------------- |
   | Platform Linux     | `echo 7 > /sys/kernel/debug/zynq_rst/code && reboot` |
   | Stock ADI firmware | `device_reboot ram`                                  |

2. On the host, run `dfu-util -l`. Make sure that the list contains `dummy.dfu`. This entry shows the RAM mode.
3. On the host, run `dfu-util -a firmware.dfu -D build/deploy/images/pluto/pluto.dfu`.
4. On the host, run `dfu-util -a firmware.dfu -e`. The Pluto boots the image.

The next reboot starts the firmware in flash.

`dfu-util` needs write access to the USB device. Do this one time on the host:

```
echo 'SUBSYSTEM=="usb", ATTRS{idVendor}=="0456", MODE="0660", GROUP="plugdev"' | sudo tee /etc/udev/rules.d/53-adi-pluto.rules
sudo udevadm control --reload-rules
```

Your user must be in the `plugdev` group.

### 14.2 QSPI write

This procedure replaces the firmware in `qspi-linux`. It does not change
`qspi-persist`. Remove the JTAG BOOT jumper from the ADALM-UARTJTAG (section 11.4).

1. On the Pluto, start the flash DFU mode:

   | Running firmware   | Command                                              |
   | ------------------ | ---------------------------------------------------- |
   | Platform Linux     | `echo 3 > /sys/kernel/debug/zynq_rst/code && reboot` |
   | Stock ADI firmware | `device_reboot sf`                                   |

2. On the host, run `dfu-util -l`. Make sure that the list contains `boot.dfu`. This entry shows the flash mode.
3. On the host, run `dfu-util -a firmware.dfu -D build/deploy/images/pluto/pluto.dfu`. The write takes approximately 50 seconds.
4. On the host, run `dfu-util -a firmware.dfu -e`. The Pluto boots from flash.

Use only the `firmware.dfu` entry. `boot.dfu` contains the bootloader.

If the firmware does not boot, u-boot starts the flash DFU mode. Then start
at step 2. You can also hold the Pluto button at power-on to start this mode.

### 14.3 Serial console

```
minicom -D /dev/serial/by-id/usb-Silicon_Labs_CP2104_USB_to_UART_Bridge_Controller_<serial>-if00-port0 -b 115200
```

The CP2104 on the ADALM-UARTJTAG gives a `/dev/ttyUSB*` device on the host.
The JTAG-HS3 also gives a `/dev/ttyUSB*` device. Use the `/dev/serial/by-id/`
name to select the CP2104.

### 14.4 JTAG RAM boot (no QSPI write)

Requirements:

- The JTAG-HS3 and the ADALM-UARTJTAG connect the host to the Pluto (section 11).
- The cable drivers are installed (section 11.4).
- The JTAG BOOT jumper is on the ADALM-UARTJTAG at power-on (section 11.4).
- `bitbake core-image-minimal` is complete. It deploys the ADI JTAG bootstrap files (section 7.7).

Procedure:

1. Open the serial console (section 14.3).
2. Run `scripts/jtag/pluto-jtag-boot.sh`. The default hardware revision is Rev.B.
3. Log in as `root` on the serial console. The image has no password.

`pluto-jtag-boot.sh` does these steps:

| Step | Action                                                                                                     |
| ---- | ---------------------------------------------------------------------------------------------------------- |
| 1    | Copies the DTB. Writes `linux,initrd-start`, `linux,initrd-end`, and `bootargs` into `/chosen` (`fdtput`). |
| 2    | Starts `xsdb` with `scripts/jtag/pluto-jtag-boot.tcl`.                                                     |
| 3    | `rst -system`, then stops CPU0.                                                                            |
| 4    | Programs the PL with `system_top.bit` (`fpga -file`).                                                      |
| 5    | Runs `ps7_init` and `ps7_post_config`.                                                                     |
| 6    | Clears the SCTLR M, C, and I bits.                                                                         |
| 7    | Loads the zImage, the DTB, and the initramfs into DDR (`dow -data`).                                       |
| 8    | Sets r0 = 0, r1 = 0xffffffff, r2 = DTB address, CPSR = 0x1d3 (SVC, IRQ and FIQ masked), pc = zImage.       |
| 9    | Starts CPU0. CPU0 starts CPU1 during the kernel SMP start.                                                 |

| Image     | DDR address  |
| --------- | ------------ |
| zImage    | `0x01000000` |
| DTB       | `0x02000000` |
| initramfs | `0x04000000` |

The kernel decompresses itself to `0x8000`. No u-boot runs, so the script
writes the initramfs location and the command line into the DTB.

The stock `ps7_init.tcl` and `system_top.bit` agree with the ADI device tree.
The device tree has nodes for PL peripherals. Linux reads PL registers during
the driver probes. Do not boot this device tree without a bitstream. Use
`--bit=none` only with a device tree that has no PL nodes.

| Option              | Use                                                                         |
| ------------------- | --------------------------------------------------------------------------- |
| `--rev=REV`         | Hardware revision `a`, `b`, or `c` (default: `b`). Selects the default DTB. |
| `--dtb=FILE`        | Device tree blob.                                                           |
| `--kernel=FILE`     | zImage.                                                                     |
| `--initrd=FILE`     | cpio.gz initramfs.                                                          |
| `--bit=FILE`        | Bitstream. `--bit=none`: do not program the PL.                             |
| `--ps7-init=FILE`   | `ps7_init.tcl` from the HDL project.                                        |
| `--bootargs=STRING` | Kernel command line.                                                        |
| `--uboot[=FILE]`    | Start `u-boot.elf` instead of Linux.                                        |
| `--url=HOST:PORT`   | Remote `hw_server`.                                                         |

Set `XSDB=<path>` if `xsdb` is not in `PATH`. The script also finds
`/opt/Xilinx/<version>/Vivado/bin/xsdb`.

### 14.5 SSH over USB

The image configures the USB OTG port as a USB network device. The Pluto
has the address `192.168.2.1`. The host gets `192.168.2.10` from the Pluto
DHCP server. Dropbear accepts SSH logins.

| Item                                       | Content                                                                 |
| ------------------------------------------ | ----------------------------------------------------------------------- |
| `/etc/init.d/pluto-usb-gadget`             | Makes a configfs gadget with one network function. Binds it to the UDC. |
| `/etc/default/pluto-usb-gadget`            | USB IDs, function (`ecm` or `ncm`), MAC addresses.                      |
| `/etc/network/interfaces`                  | `usb0` static `192.168.2.1/24`.                                         |
| `/etc/udhcpd.conf`                         | One lease, `192.168.2.10`. No router option, no DNS option.             |
| `dropbear` (`packagegroup-pluto-platform`) | SSH server on port 22. `-B` permits the empty root password.            |

| Setting   | Value                                                |
| --------- | ---------------------------------------------------- |
| USB ID    | `1d6b:0104` (Linux Foundation composite gadget)      |
| Function  | CDC ECM. Set `USB_FUNCTION="ncm"` for Windows hosts. |
| Pluto MAC | `02:50:4c:00:00:01`                                  |
| Host MAC  | `02:50:4c:00:00:02`                                  |

The host MAC address is fixed. The host gives the interface the same name
(`enx02504c000002`) and the same network configuration after each boot.

Procedure:

1. Connect the Pluto USB data port to the host. Do not use the power-only port.
2. Boot the Pluto (section 14.4).
3. On the host, make sure that the interface has `192.168.2.10`: `ip addr show enx02504c000002`.
4. Run `ssh root@192.168.2.1`.

Dropbear makes new host keys at each boot, because the root file system is
in RAM. SSH then reports a changed host key. Add this entry to
`~/.ssh/config` on the host:

```
Host pluto 192.168.2.1
    HostName 192.168.2.1
    User root
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
    LogLevel ERROR
```

The two patterns apply the entry to `ssh pluto` and to `ssh root@192.168.2.1`.
To remove an old key entry, run `ssh-keygen -R 192.168.2.1`.

Then run `ssh pluto` and `scp <file> pluto:/tmp/`. Use this entry only for a
development board. The host keys are in RAM. A flash location for the keys can
remove the need for this entry.

The stock ADI firmware also uses `192.168.2.1`. Do not connect a stock Pluto
and a platform Pluto to the same host at the same time.

Boot messages with no effect on operation:

| Message                                                    | Cause                                                                                                          |
| ---------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `modprobe: can't change directory to '/lib/modules'`       | The image contains no kernel modules. All drivers are built in.                                                |
| `hwclock: can't open '/dev/misc/rtc'`                      | The Pluto has no RTC. The clock starts at the `/etc/timestamp` date.                                           |
| `grep: /var/volatile/tmp/tmp_volatile.<pid>: No such file` | `populate-volatile.sh` makes `/var/volatile/tmp` after it uses it. The directories are correct after the boot. |
| `Generating 2048 bit rsa key, this may take a while...`    | Dropbear makes a new host key at each boot (about 2 s).                                                        |

### 14.6 Network access to Zephyr

The Zephyr application must have the network driver (section 8.6). Example:
the personality `pluto-net`, which has an RPC server.

From the host PC:

1. On the Pluto, run `personality start pluto-net`.
2. On the host, run `rtosutils-cli --ip 192.168.2.1 get-tasks`.

From a different PC on the LAN, use an SSH tunnel through the host PC. The
Pluto is only on the USB link, so the LAN cannot reach it. The tunnel does not
change the firewall of the host.

1. On the host PC, run `ssh -N -g -L 13001:192.168.3.2:3001 root@192.168.2.1`.
2. On the LAN PC, connect to port 13001 of the host PC.

`-g` opens the port for all PCs on the LAN. The RPC server has no
authentication. Without `-g`, only the host PC can use the tunnel. The tunnel
does not use the port forward of the personality.

On the Pluto, these commands show the state:

| Command                                       | Expected output                             |
| --------------------------------------------- | ------------------------------------------- |
| `cat /sys/bus/platform/devices/amp-pipe/link` | `up` while a program with the AMP pipe runs |
| `cat /sys/class/net/amp0/carrier`             | `1` while the Zephyr network driver runs    |
| `ping 192.168.3.2`                            | A reply from Zephyr                         |
| `iptables -t nat -S personality`              | The port forwards of the active personality |

## 15. Yocto how-to

Procedures for common Yocto tasks in this workspace. Run the commands in the
build environment (`. init_build.sh`).

### 15.1 First build

1. Run `git submodule update --init`.
2. Run `. init_build.sh --init --dl_dir=<path> --sstate=<path> --tmpdir=<path>`.
3. Run `bitbake-layers show-layers`. Make sure that all layers show.
4. Run `bitbake core-image-minimal`.
5. Run `bitbake pluto-fit`.
6. Find the output in `build/deploy/images/pluto/`.

### 15.2 Change a recipe from a different layer

Do not edit files in a submodule layer. Use a `.bbappend` in `meta-pluto-platform`:

1. Find the recipe file: `bitbake-layers show-recipes <recipe>`.
2. Make `meta-pluto-platform/recipes-<category>/<recipe>/<recipe>_%.bbappend`.
3. Add the changes, for example `SRC_URI:append = " file://fix.patch"`.
4. Add `FILESEXTRAPATHS:prepend := "${THISDIR}/files:"` if the append adds files.
5. Run `bitbake-layers show-appends`. Make sure that the append shows.

The `%` in the file name matches all recipe versions.

### 15.3 Change source code with `devtool`

1. Run `devtool modify <recipe>`. Devtool clones the source into `build/workspace/sources/<recipe>/`.
2. Edit the source and make git commits.
3. Run `devtool build <recipe>`.
4. Run `devtool finish <recipe> ../meta-pluto-platform`. Devtool writes the commits as patches into the layer.

### 15.4 Add a new recipe with `devtool`

1. Run `devtool add <name> <source-url>`.
2. Edit the recipe in `build/workspace/recipes/<name>/`.
3. Run `devtool build <name>`.
4. Run `devtool finish <name> ../meta-pluto-platform`.

### 15.5 Add a package to the image

1. Find the package name: `oe-pkgdata-util find-path <file>` or `bitbake-layers show-recipes`.
2. For all images, add the package to `RDEPENDS:${PN}` in `meta-pluto-platform/recipes-core/packagegroups/packagegroup-pluto-platform.bb`.
3. For one image only, add `IMAGE_INSTALL:append = " <package>"` to `meta-pluto-platform/recipes-core/images/<image>.bbappend`.
4. Run `bitbake core-image-minimal`.
5. Check the package list in `build/deploy/images/pluto/*.manifest`.

### 15.6 Find a build failure

1. Read the error message. It gives the recipe, the task, and the log path.
2. Read the log: `${TMPDIR}/work/<arch>/<recipe>/<version>/temp/log.do_<task>`.
3. Read the script that BitBake ran: `.../temp/run.do_<task>`.
4. Open a shell in the build environment of the recipe: `bitbake -c devshell <recipe>`.
5. Run the task again: `bitbake -c <task> -f <recipe>`.

### 15.7 Find the value of a variable

1. Run `bitbake-getvar -r <recipe> <VARIABLE>`.
2. For the full history of the variable, run `bitbake -e <recipe> | less`. Search for `# $<VARIABLE>`.

The history shows each file and line that sets or changes the variable.

### 15.8 Examine the root file system

The image recipe assembles the root file system in `IMAGE_ROOTFS`:

```
~/yocto/pluto_tmp/work/pluto-poky-linux-gnueabi/core-image-minimal/1.0/rootfs/
```

1. Make sure that `local.conf` has `RM_WORK_EXCLUDE += "core-image-minimal"`. Without it, `rm_work` removes the directory after the build.
2. If the directory is missing, run `bitbake -C rootfs core-image-minimal`. BitBake assembles the root file system again.
3. Find the path: `bitbake-getvar -r core-image-minimal --value IMAGE_ROOTFS`.

The files show your user as owner. The pseudo database in the work directory
keeps the target owners and permissions. The cpio archive has the target
owners.

Other views of the image:

```
# Packages and versions in the image
cat build/deploy/images/pluto/core-image-minimal-pluto.rootfs.manifest
# Files in the cpio archive, with the target owners
zcat build/deploy/images/pluto/core-image-minimal-pluto.rootfs.cpio.gz | cpio -tv
```

`bitbake -C rootfs` marks `do_rootfs` as "tainted from a forced run". The
warning has no effect on the output.

### 15.9 Find where a name comes from

Configuration files refer to recipes, packages, and variables by name only.
Example: `EXTRA_IMAGEDEPENDS = "pluto-jtag-bootstrap"` in
`meta-pluto-platform/conf/machine/pluto.conf`. The name does not tell where
the recipe is or where its source comes from. Follow this chain.

#### Name to recipe file

BitBake finds recipe files with two settings:

| Setting    | File                            | Content                                                    |
| ---------- | ------------------------------- | ---------------------------------------------------------- |
| `BBLAYERS` | `build/conf/bblayers.conf`      | The layer directories.                                     |
| `BBFILES`  | `conf/layer.conf` in each layer | File patterns for recipes, for example `recipes-*/*/*.bb`. |

The file name gives the recipe name (`PN`) and the version (`PV`):
`pluto-jtag-bootstrap_0.39.bb` is recipe `pluto-jtag-bootstrap`, version
`0.39`.

1. Run `bitbake-layers show-recipes pluto-jtag-bootstrap`. The output gives the layer and the version.
2. Run `bitbake-getvar -r pluto-jtag-bootstrap --value FILE`. The output gives the full path of the `.bb` file.
3. Run `bitbake-layers show-appends`. Find the recipe in the list. Each `.bbappend` under it changes the recipe.

#### Recipe to source location

`SRC_URI` in the recipe gives the source location. `SRC_URI[sha256sum]` or
`SRCREV` pins the version.

1. Run `bitbake-getvar -r pluto-jtag-bootstrap SRC_URI`.
2. Read the history in the output. It gives each file and line that sets or changes `SRC_URI`, then the final value.

`bitbake-getvar` without `--value` shows this history for each variable.

#### Recipe to files on the build host

| Item              | Location                                                  | Command                                               |
| ----------------- | --------------------------------------------------------- | ----------------------------------------------------- |
| Downloaded source | `DL_DIR`, for example `plutosdr-jtag-bootstrap-v0.39.zip` | `bitbake-getvar --value DL_DIR`                       |
| Work directory    | `${TMPDIR}/work/<arch>/<recipe>/<version>/`               | `bitbake-getvar -r <recipe> --value WORKDIR`          |
| Unpacked source   | `S` in the work directory                                 | `bitbake-getvar -r <recipe> --value S`                |
| Task logs         | `${WORKDIR}/temp/log.do_<task>`                           | `bitbake-getvar -r <recipe> --value T`                |
| Deployed output   | `build/deploy/images/pluto/`                              | `bitbake-getvar -r <recipe> --value DEPLOY_DIR_IMAGE` |

`rm_work` removes the work directory after a successful build (section 5.6).
Add the recipe to `RM_WORK_EXCLUDE` to keep it.

#### Other searches

| Question                                        | Command                                                                                                 |
| ----------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| Which package installs this file on the target? | `oe-pkgdata-util find-path /usr/sbin/dropbear`                                                          |
| Which recipe makes this package?                | `oe-pkgdata-util lookup-recipe <package>`                                                               |
| Which files does this package contain?          | `oe-pkgdata-util list-pkg-files <package>`                                                              |
| Why does the image contain this recipe?         | `bitbake -g core-image-minimal`, then `oe-depends-dot -k <recipe> -w task-depends.dot`                  |
| Which recipe provides `virtual/kernel`?         | `bitbake-getvar --value PREFERRED_PROVIDER_virtual/kernel`                                              |
| Which recipes contain a word?                   | `bitbake-layers show-recipes '*<word>*'`                                                                |
| Which layer files set this variable?            | `grep -rn '<VARIABLE>' meta-pluto-platform openembedded-core/meta meta-yocto meta-openembedded/meta-oe` |

`oe-pkgdata-util` reads package data from completed builds. It finds no
package that BitBake did not build.

### 15.10 Add an application from an external repository

Example: the `fpga-reg` recipe builds the `fpga_reg` tool from the
[common-linux](https://github.com/cweave72/common-linux) repository.

File: `meta-pluto-platform/recipes-apps/fpga-reg/fpga-reg_git.bb`

```
SUMMARY = "FPGA register read and write tool"
DESCRIPTION = "fpga_reg command line tool from the common-linux repository. \
It reads and writes 32-bit registers through /dev/mem (similar to devmem)."
HOMEPAGE = "https://github.com/cweave72/common-linux"

LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://LICENSE;md5=c68ac057b89976a329b99acf3c4eb9d6"

SRC_URI = "git://github.com/cweave72/common-linux.git;protocol=https;branch=main"
SRCREV = "3268e68e48561091609e784a705217aae38731b4"
PV = "0.1+git"

inherit cmake

EXTRA_OECMAKE = "-DFPGA_REG_BUILD_TOOL=ON"
```

| Item               | Function                                                                                         |
| ------------------ | ------------------------------------------------------------------------------------------------ |
| File name          | `<name>_<version>.bb`. The name cannot contain `_`. `_git` sets the version from the git commit. |
| `LIC_FILES_CHKSUM` | MD5 of the license file in the source. A change in the file stops the build.                     |
| `SRC_URI`          | Fetch location. GitHub needs `protocol=https`. `branch` must contain `SRCREV`.                   |
| `SRCREV`           | Full hash of the commit to build. A push to the repository has no effect until `SRCREV` changes. |
| `PV`               | Version prefix. BitBake adds the commit: `0.1+git0+3268e68e48`.                                  |
| `inherit cmake`    | Adds the configure, compile, and install tasks with the cross toolchain file.                    |
| `EXTRA_OECMAKE`    | Extra `cmake` arguments.                                                                         |
| No `S` setting     | The git fetcher unpacks into `${UNPACKDIR}/${BP}`. `S` has the same default value.               |

#### Requirements for the external repository

| Requirement                | Reason                                                                                   |
| -------------------------- | ---------------------------------------------------------------------------------------- |
| License file               | `LIC_FILES_CHKSUM` needs a file in the source.                                           |
| `install()` rule           | `do_install` runs `cmake --install` into `${D}`. Without the rule, the package is empty. |
| No fixed compiler or paths | The `cmake` class sets the compiler, sysroot, and install directories.                   |
| Commit on the remote       | BitBake fetches `SRCREV` from the remote, not from the local clone.                      |

#### Procedure

1. Push the source commit to the remote repository.
2. Make the directory `meta-pluto-platform/recipes-<category>/<name>/`.
3. Write `<name>_git.bb`.
4. Get the license checksum: `md5sum LICENSE`.
5. Get the full commit hash: `git rev-parse HEAD`.
6. Run `bitbake <name>`.
7. Check the package contents: `oe-pkgdata-util list-pkg-files <name>`.
8. Add the package to the image (section 15.5).
9. Run `bitbake core-image-minimal pluto-fit`.
10. Check the image manifest: `grep <name> build/deploy/images/pluto/*.manifest`.

#### Task sequence

| Task                         | Function                                                                    |
| ---------------------------- | --------------------------------------------------------------------------- |
| `do_fetch`                   | Clones the repository into `DL_DIR`.                                        |
| `do_unpack`                  | Checks out `SRCREV` into `S`.                                               |
| `do_prepare_recipe_sysroot`  | Copies the cross compiler and the target libraries into the work directory. |
| `do_generate_toolchain_file` | Writes `toolchain.cmake` (compiler, sysroot, flags).                        |
| `do_configure`               | Runs `cmake` with `toolchain.cmake` and the GNUInstallDirs settings.        |
| `do_compile`                 | Runs `cmake --build` in `B`.                                                |
| `do_install`                 | Runs `cmake --install` into `D`.                                            |
| `do_package`                 | Splits `D` into packages. Strips binaries. Finds library dependencies.      |
| `do_package_qa`              | Checks the packages (architecture, empty packages, missing files).          |
| `do_package_write_ipk`       | Writes the `.ipk` files to `build/deploy/ipk/`.                             |

#### Examine the build

| Item                                     | Command or location                                                                 |
| ---------------------------------------- | ----------------------------------------------------------------------------------- |
| Work, source, build, install directories | `bitbake-getvar -r <name> --value WORKDIR` (also `S`, `B`, `D`)                     |
| Task logs                                | `${WORKDIR}/temp/log.do_<task>`                                                     |
| Commands of a task                       | `${WORKDIR}/temp/run.do_<task>`, for example the `cmake` line in `run.do_configure` |
| Packages of the recipe                   | `oe-pkgdata-util list-pkgs -p <name>`                                               |
| Files in a package                       | `oe-pkgdata-util list-pkg-files <name>`                                             |
| Package file                             | `build/deploy/ipk/<arch>/<name>_<version>_<arch>.ipk`                               |
| Contents of the `.ipk`                   | `ar x <file>.ipk`, then `tar xf data.tar.*` and `file usr/bin/<binary>`             |
| Package metadata                         | `tar xOf control.tar.* ./control`                                                   |

`rm_work` removes all of the work directory except `temp/`. Add
`RM_WORK_EXCLUDE += "<name>"` to `local.conf` to keep it.

#### Use new source code

1. Push the new commit to the remote repository.
2. Change `SRCREV` in the recipe to the new commit hash.
3. Run `bitbake <name>`.

#### Develop without a push for each change

`devtool modify` replaces `SRC_URI` with a local clone. Use it for
changes that need many builds.

1. Run `devtool modify <name>`. Devtool clones the repository into `build/workspace/sources/<name>/`.
2. Edit the source in that clone.
3. Run `devtool build <name>`.
4. Copy the result to the running Pluto: `devtool deploy-target <name> root@192.168.2.1`.
5. Repeat steps 2 to 4.
6. Commit in the clone. Push to the remote repository.
7. Run `devtool finish <name> ../meta-pluto-platform`.

If the remote branch contains the commit, `devtool finish` changes
`SRCREV` in the recipe. Else, it writes patch files into the layer.
`devtool deploy-target` writes into the RAM root file system. A reboot
removes the files.

### 15.11 Start a program on CPU1 and load a bitstream from Linux

These items do the work:

| Item                                  | Recipe                                        | Target file                                         |
| ------------------------------------- | --------------------------------------------- | --------------------------------------------------- |
| Remoteproc core (`CONFIG_REMOTEPROC`) | `linux-pluto` (`amp.cfg`)                     | in the kernel                                       |
| AMP device tree                       | `linux-pluto` (`zynq-pluto-sdr-revb-amp.dts`) | `deploy/images/pluto/zynq-pluto-sdr-revb-amp.dtb`   |
| Remoteproc module                     | `zynq-remoteproc`                             | `/lib/modules/<version>/updates/zynq_remoteproc.ko` |
| CPU1 test program                     | `cpu1-hello`                                  | `/lib/firmware/cpu1-hello.elf`                      |
| Default bitstream for Linux           | `pluto-bitstream`                             | `/lib/firmware/pluto-default.bit.bin`               |
| Register tool                         | `fpga-reg`                                    | `/usr/bin/fpga_reg`                                 |

`packagegroup-pluto-platform` adds the packages to all images.

#### Boot with the AMP device tree

On Rev.B, the FIT image contains the AMP device tree. A boot from flash
(section 14.2) or a DFU RAM boot (section 14.1) uses it. For a JTAG boot:

1. Run `bitbake core-image-minimal`.
2. Run `scripts/jtag/pluto-jtag-boot.sh --dtb=build/deploy/images/pluto/zynq-pluto-sdr-revb-amp.dtb`.

After the boot, run `dmesg | grep remoteproc` on the target. Make sure that the
output contains `remoteproc-cpu1 is available`.

#### Start and stop the CPU1 program

```
R=/sys/class/remoteproc/remoteproc0
echo cpu1-hello.elf > $R/firmware
echo start > $R/state
fpga_reg -n 4 0x1ffff000
fpga_reg 0x1ffff008 0x12345678
fpga_reg 0x1ffff00c
echo stop > $R/state
```

| Step                       | Result                                                                           |
| -------------------------- | -------------------------------------------------------------------------------- |
| `echo start`               | `state` is `running`. `nproc` is 1. Linux gave CPU1 to the program.              |
| `fpga_reg -n 4 0x1ffff000` | Word 0 is `0x43505531` ("CPU1"). Word 1 (counter) increases 8 times each second. |
| `fpga_reg 0x1ffff008 ...`  | After 1 s, word 3 (`0x1ffff00c`) is the inverse: `0xedcba987`.                   |
| `echo stop`                | `state` is `offline`. `nproc` is 2. The counter stops.                           |

`cpu1-hello` runs with the caches off. It does not use a UART or interrupts.
Linux reads the status block through `/dev/mem`.

To change the program without an image build:

1. In `meta-pluto-platform/recipes-bsp/cpu1-hello/files/`, run `make` (host `arm-none-eabi-gcc`).
2. Copy the ELF to the target: `scp cpu1-hello.elf root@192.168.2.1:/lib/firmware/`.
3. Stop and start the program on the target.

#### Load a bitstream

```
F=/sys/class/fpga_manager/fpga0
echo pluto-default.bit.bin > $F/firmware
cat $F/state
```

The Zynq FPGA manager reads the file from `/lib/firmware`. The file must be
a `.bin` file: the `.bit` data without the header, with the bytes of each
32-bit word swapped. `pluto-bitstream` makes this file with `bit2bin.py`.

To make sure that the PL loaded again, write the scratch register of the ADI
`cf-ad9361` core before the load, and read it after the load:

| Command                          | Before the load | After the load |
| -------------------------------- | --------------- | -------------- |
| `fpga_reg 0x79020008 0xa5a5a5a5` | write           |                |
| `fpga_reg 0x79020008`            | `0xa5a5a5a5`    | `0x00000000`   |
| `fpga_reg 0x79020000` (version)  | `0x000a0300`    | `0x000a0300`   |

A load resets the PL registers. The AD9361 drivers stay bound, but the RF
data path does not operate until the next boot. A load does not stop the
CPU1 program.

### 15.12 Start Zephyr on CPU1

Yocto does not build Zephyr. The Zephyr workspace builds the ELF with
`west`. Linux then starts the ELF in the same way as `cpu1-hello`
(section 15.11). The board manual `boards/adi/pluto_cpu1/README.md` in
`zephyr-common` gives the full procedure and the troubleshooting.

1. Boot Linux with the AMP device tree (section 15.11).
2. In the Zephyr workspace, go to `applications/pluto_hello`.
3. Build: `make BOARD=pluto_cpu1 PRISTINE=y build`.
4. Copy the ELF to the Pluto and start CPU1: `make deploy`. The target uses
   ssh to the host `pluto` (`PLUTO_HOST`).
5. Look at the serial console. The Zephyr lines start with `[cpu1] `.

Expected output:

```
[cpu1] *** Booting Zephyr OS build v4.0.0 ***
[cpu1] Hello from Zephyr 4.0.0 on pluto_cpu1
[cpu1] MPIDR 0x80000001, timer 166666665 Hz
[cpu1] [00:00:00.000,000] <inf> pluto_hello: count 0, uptime 0 ms
```

Without a serial cable, build with the trace console. Add
`CMAKE_OPTS="-DCONFIG_PLUTO_CPU1_TRACE_CONSOLE=y -DCONFIG_UART_CONSOLE=n"` to
the build command. Then read the output on the Pluto with
`cat /sys/kernel/debug/remoteproc/remoteproc0/trace0`.

## 16. Metadata syntax reference

### 16.1 Assignment operators

| Operator   | Example            | Result                                                                 |
| ---------- | ------------------ | ---------------------------------------------------------------------- |
| `=`        | `A = "x"`          | Sets the value. BitBake expands references when it uses the value.     |
| `?=`       | `A ?= "x"`         | Sets the value only if `A` has no value. The first `?=` wins.          |
| `??=`      | `A ??= "x"`        | Sets a default. Any other assignment replaces it. The last `??=` wins. |
| `:=`       | `A := "${B}"`      | Expands references immediately.                                        |
| `+=`       | `A += "x"`         | Appends with a space.                                                  |
| `=+`       | `A =+ "x"`         | Prepends with a space.                                                 |
| `.=`       | `A .= "x"`         | Appends without a space.                                               |
| `=.`       | `A =. "x"`         | Prepends without a space.                                              |
| `:append`  | `A:append = " x"`  | Appends after all other assignments. Include the space.                |
| `:prepend` | `A:prepend = "x "` | Prepends after all other assignments. Include the space.               |
| `:remove`  | `A:remove = "x"`   | Removes all `x` words after all other assignments.                     |

Use `:append` in `.bbappend` files and in `local.conf`. `+=` in these files can
fail because a later `?=` in the recipe does not apply.

### 16.2 Overrides

| Syntax                        | Meaning                                        |
| ----------------------------- | ---------------------------------------------- |
| `VAR:pluto = "x"`             | Use `x` when `MACHINE` is `pluto`.             |
| `VAR:append:pluto = " x"`     | Append `x` only when `MACHINE` is `pluto`.     |
| `VAR:${PN} = "x"`             | Use `x` for the main package of the recipe.    |
| `do_install:append() { ... }` | Add shell commands to the end of `do_install`. |

`OVERRIDES` lists the active override names. It includes the machine name,
the distro name, the architecture, and `class-target` or `class-native`.

### 16.3 Important recipe variables

| Variable             | Meaning                                                                 |
| -------------------- | ----------------------------------------------------------------------- |
| `PN`                 | Recipe name.                                                            |
| `PV`                 | Recipe version.                                                         |
| `PR`                 | Recipe revision.                                                        |
| `SRC_URI`            | Source and file list.                                                   |
| `SRCREV`             | Git commit for `git://` entries.                                        |
| `S`                  | Source directory.                                                       |
| `B`                  | Build directory.                                                        |
| `D`                  | Install destination directory.                                          |
| `WORKDIR`            | Work directory of the recipe.                                           |
| `UNPACKDIR`          | Directory where `do_unpack` puts the `SRC_URI` files.                   |
| `DEPENDS`            | Build-time dependencies (recipes).                                      |
| `RDEPENDS:${PN}`     | Runtime dependencies (packages).                                        |
| `FILES:${PN}`        | Files in the main package.                                              |
| `LICENSE`            | License identifier (SPDX).                                              |
| `LIC_FILES_CHKSUM`   | Checksums of license files. A change in a license file stops the build. |
| `COMPATIBLE_MACHINE` | Regular expression of supported machines.                               |
| `DEPLOY_DIR_IMAGE`   | Output directory for images, kernels, and DTBs.                         |

## 17. Command reference

### 17.1 Workspace

| Command                         | Use                                                     |
| ------------------------------- | ------------------------------------------------------- |
| `. init_build.sh --init`        | Make the build directory from the template.             |
| `. init_build.sh`               | Start the build environment.                            |
| `git submodule update --init`   | Get all submodules after a clone.                       |
| `git submodule update --remote` | Move submodules to the newest commit on their branches. |

### 17.2 BitBake

Run the commands in the build environment (`. init_build.sh`). `<recipe>`
is a recipe name, for example `linux-pluto`, or a provider, for example
`virtual/kernel`. `<target>` is a recipe that BitBake builds with all its
dependencies, for example `core-image-minimal`.

#### Build

| Command                                | Use                                                                |
| -------------------------------------- | ------------------------------------------------------------------ |
| `bitbake core-image-minimal`           | Build the initramfs, the kernel, and the JTAG bootstrap files.     |
| `bitbake pluto-fit`                    | Build `pluto.itb`, `pluto.frm`, `pluto.dfu`.                       |
| `bitbake core-image-minimal pluto-fit` | Build two targets in one run.                                      |
| `bitbake -k <target>`                  | Continue after a failure. Build as much as possible.               |
| `bitbake -n <target>`                  | Dry run. Show the task count. Run no tasks.                        |
| `bitbake -p`                           | Parse all metadata. Do not build. Shows syntax errors.             |
| `bitbake --runall=fetch <target>`      | Download all sources for a target. Then the build can run offline. |

#### Tasks

| Command                             | Use                                                                  |
| ----------------------------------- | -------------------------------------------------------------------- |
| `bitbake -c listtasks <recipe>`     | Show the tasks of a recipe.                                          |
| `bitbake -c <task> <recipe>`        | Run one task and the tasks before it.                                |
| `bitbake -f -c <task> <recipe>`     | Run one task again. Ignore the stamp. The tasks after it do not run. |
| `bitbake -C <task> <recipe>`        | Run one task again and all tasks after it. Example: `-C rootfs`.     |
| `bitbake --runonly=<task> <target>` | Run only one task type for all recipes of a target.                  |
| `bitbake -c devshell <recipe>`      | Open a shell in the build environment of a recipe.                   |
| `bitbake -c clean <recipe>`         | Remove the build output of a recipe.                                 |
| `bitbake -c cleansstate <recipe>`   | Remove the build output and the sstate of a recipe.                  |
| `bitbake -c cleanall <recipe>`      | Remove the build output, sstate, and downloads of a recipe.          |

#### Kernel

| Command                                           | Use                                                                   |
| ------------------------------------------------- | --------------------------------------------------------------------- |
| `bitbake -c menuconfig virtual/kernel`            | Change the kernel configuration.                                      |
| `bitbake -c diffconfig virtual/kernel`            | Write a configuration fragment from the `menuconfig` changes.         |
| `bitbake -c savedefconfig virtual/kernel`         | Write a minimal `defconfig` into the kernel build directory.          |
| `bitbake -c kernel_configcheck -f virtual/kernel` | Report fragment options that the final `.config` does not contain.    |
| `bitbake -C compile virtual/kernel`               | Compile the kernel again after a source change in the work directory. |

#### Inspect

| Command                                          | Use                                                              |
| ------------------------------------------------ | ---------------------------------------------------------------- |
| `bitbake-getvar -r <recipe> <VAR>`               | Show one variable for a recipe, with its assignment history.     |
| `bitbake-getvar -r <recipe> --value <VAR>`       | Show only the value of one variable for a recipe.                |
| `bitbake-getvar --value <VAR>`                   | Show the global value of one variable.                           |
| `bitbake -e <recipe>`                            | Show the full recipe environment. Search the output for `^VAR=`. |
| `bitbake -s`                                     | Show the selected and preferred version of each recipe.          |
| `bitbake -g <target>`                            | Write the dependency graph (`task-depends.dot`).                 |
| `oe-depends-dot -k <recipe> -w task-depends.dot` | Show why a target includes a recipe.                             |
| `oe-depends-dot -k <recipe> -d task-depends.dot` | Show the dependencies of a recipe.                               |

#### Signatures and sstate

| Command                               | Use                                                                             |
| ------------------------------------- | ------------------------------------------------------------------------------- |
| `bitbake -S printdiff <target>`       | Show why tasks do not come from sstate. Compares with the closest sstate match. |
| `bitbake-diffsigs -t <recipe> <task>` | Compare the last two signatures of a task. Shows the changed variables.         |
| `bitbake-dumpsig -t <recipe> <task>`  | Show the variables and files in the signature of a task.                        |
| `bitbake --setscene-only <target>`    | Restore tasks from sstate only. Run no real tasks.                              |
| `bitbake --no-setscene <target>`      | Ignore sstate. Run all tasks.                                                   |

#### Server and logs

| Command or file                                               | Use                                                          |
| ------------------------------------------------------------- | ------------------------------------------------------------ |
| `bitbake -m`                                                  | Stop the BitBake server. Use it after "bitbake.lock" errors. |
| `bitbake -v -D <target>`                                      | Show shell commands (`set -x`) and debug messages.           |
| `${TMPDIR}/log/cooker/pluto/console-latest.log`               | Console output of the last BitBake run.                      |
| `${TMPDIR}/work/<arch>/<recipe>/<version>/temp/log.do_<task>` | Log of one task.                                             |
| `${TMPDIR}/work/<arch>/<recipe>/<version>/temp/run.do_<task>` | Script of one task. Shows the exact commands of the task.    |

### 17.3 Layers and recipes

| Command                              | Use                                                 |
| ------------------------------------ | --------------------------------------------------- |
| `bitbake-layers show-layers`         | Show the layers and priorities.                     |
| `bitbake-layers show-recipes <name>` | Show the recipe and its layer.                      |
| `bitbake-layers show-appends`        | Show the `.bbappend` files.                         |
| `bitbake-layers show-overlayed`      | Show recipes that a higher-priority layer replaces. |
| `bitbake-layers create-layer <path>` | Make a layer skeleton.                              |
| `bitbake-layers add-layer <path>`    | Add a layer to `bblayers.conf`.                     |

### 17.4 Devtool and package data

| Command                                       | Use                                         |
| --------------------------------------------- | ------------------------------------------- |
| `devtool modify <recipe>`                     | Get the source of a recipe for editing.     |
| `devtool add <name> <url>`                    | Make a new recipe from a source URL.        |
| `devtool build <recipe>`                      | Build a recipe from the devtool workspace.  |
| `devtool finish <recipe> <layer>`             | Write patches and the recipe into a layer.  |
| `devtool reset <recipe>`                      | Remove a recipe from the devtool workspace. |
| `devtool deploy-target <recipe> <ssh-target>` | Copy the build output to a running target.  |
| `oe-pkgdata-util list-pkgs -p <recipe>`       | Show the packages of a recipe.              |
| `oe-pkgdata-util find-path <file>`            | Find the package that installs a file.      |
| `oe-pkgdata-util list-pkg-files <pkg>`        | Show the files in a package.                |

### 17.5 JTAG

| Command                                   | Use                                    |
| ----------------------------------------- | -------------------------------------- |
| `scripts/jtag/pluto-jtag-boot.sh`         | Boot Linux from RAM over JTAG.         |
| `scripts/jtag/pluto-jtag-boot.sh --uboot` | Start u-boot from RAM over JTAG.       |
| `xsdb` then `connect`, `targets`          | Show the JTAG targets.                 |
| `xsdb` then `mrd 0xF800025C`              | Read `BOOT_MODE`. 0 is JTAG boot mode. |

### 17.6 Remoteproc and FPGA manager

For the personality commands, see section 9.6.

| Command                                                        | Use                                     |
| -------------------------------------------------------------- | --------------------------------------- |
| `echo <file>.elf > /sys/class/remoteproc/remoteproc0/firmware` | Select the CPU1 program.                |
| `echo start > /sys/class/remoteproc/remoteproc0/state`         | Start the CPU1 program.                 |
| `echo stop > /sys/class/remoteproc/remoteproc0/state`          | Stop the program. Linux gets CPU1.      |
| `cat /sys/class/remoteproc/remoteproc0/state`                  | Show `offline` or `running`.            |
| `echo <file>.bin > /sys/class/fpga_manager/fpga0/firmware`     | Load a bitstream into the PL.           |
| `cat /sys/class/fpga_manager/fpga0/state`                      | Show the FPGA manager state.            |
| `cat /sys/kernel/debug/remoteproc/remoteproc0/trace0`          | Show the CPU1 trace console.            |
| `make BOARD=pluto_cpu1 PRISTINE=y build` (Zephyr workspace)    | Build a Zephyr application for CPU1.    |
| `make deploy` (Zephyr workspace)                               | Copy the ELF and restart CPU1.          |
| `cat /sys/bus/platform/devices/amp-pipe/link`                  | Show the AMP pipe link, `up` or `down`. |

## 18. External references

| Document                    | URL                                                       |
| --------------------------- | --------------------------------------------------------- |
| Yocto Project documentation | `https://docs.yoctoproject.org`                           |
| BitBake user manual         | `https://docs.yoctoproject.org/bitbake/`                  |
| Yocto variables glossary    | `https://docs.yoctoproject.org/ref-manual/variables.html` |
| Kernel development manual   | `https://docs.yoctoproject.org/kernel-dev/index.html`     |
| Yocto release list          | `https://wiki.yoctoproject.org/wiki/Releases`             |
| ADI PlutoSDR firmware       | `https://github.com/analogdevicesinc/plutosdr-fw`         |
| ADI Linux kernel            | `https://github.com/analogdevicesinc/linux`               |
