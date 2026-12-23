# Make the pluto-demo personality package.
#
#   make          build/personality-pluto-demo_<version>_all.ipk
#   make BIT=<file.bit> ELF=<zephyr.elf>
#   make clean

WKS := $(abspath $(CURDIR)/../..)
BIT ?= $(WKS)/../pluto-hdl/export/pluto_demo/pluto_demo_top.bit
ELF ?= $(HOME)/zephyr-workspace/applications/pluto_hello_fpga/build/zephyr/zephyr.elf

BIT2BIN := $(WKS)/meta-pluto-platform/recipes-bsp/pluto-bitstream/files/bit2bin.py
PACK    := $(WKS)/scripts/pluto-personality-pack
STAGE   := build/stage

.PHONY: all clean
all:
	rm -rf $(STAGE)
	mkdir -p $(STAGE)/firmware
	cp -r personality.conf scripts $(STAGE)/
	python3 $(BIT2BIN) $(BIT) $(STAGE)/firmware/fpga.bin
	cp $(ELF) $(STAGE)/firmware/zephyr.elf
	$(PACK) $(STAGE) build

clean:
	rm -rf build
