CROSS   := riscv64-linux-gnu-
AS      := $(CROSS)as
LD      := $(CROSS)ld
OBJCOPY := $(CROSS)objcopy
OBJDUMP := $(CROSS)objdump
ASFLAGS := -march=rv32i -mabi=ilp32
LDFLAGS := -melf32lriscv -T sw/link.ld

IVERILOG := iverilog
VVP      := vvp
GTKWAVE  := gtkwave

RTL := rtl/pc.v rtl/imem.v rtl/regfile.v rtl/imm_gen.v rtl/alu.v \
       rtl/alu_ctrl.v rtl/main_decoder.v rtl/branch_cmp.v rtl/dmem.v \
       rtl/riscv_top.v
TB  := tb/tb_riscv.v

BUILD := build

.PHONY: all sim waves dump clean

all: sim

prog.hex: sw/prog.S sw/link.ld sw/bin2hex.py
	@mkdir -p $(BUILD)
	$(AS) $(ASFLAGS) sw/prog.S -o $(BUILD)/prog.o
	$(LD) $(LDFLAGS) $(BUILD)/prog.o -o $(BUILD)/prog.elf
	$(OBJCOPY) -O binary $(BUILD)/prog.elf $(BUILD)/prog.bin
	python3 sw/bin2hex.py $(BUILD)/prog.bin prog.hex

sim: prog.hex $(RTL) $(TB)
	@mkdir -p $(BUILD)
	$(IVERILOG) -g2005 -I rtl -o $(BUILD)/sim $(RTL) $(TB)
	$(VVP) $(BUILD)/sim

waves: sim
	$(GTKWAVE) waves.vcd &

dump: prog.hex
	$(OBJDUMP) -d $(BUILD)/prog.elf

clean:
	rm -rf $(BUILD) prog.hex waves.vcd
