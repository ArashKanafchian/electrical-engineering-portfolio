IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys

RTL := rtl/alu_behavioral.sv rtl/alu_structural.sv
TB := tests/tb_alu.sv
NETLISTS := build/alu_behavioral.v build/alu_structural.v

.PHONY: test synth test-netlist clean

test: build/tb_alu
	$(VVP) $<

synth: $(NETLISTS)

test-netlist: build/tb_alu_netlist
	$(VVP) $< +quick

build/tb_alu: $(RTL) $(TB) | build
	$(IVERILOG) -g2012 -s tb_alu -o $@ $^

build/tb_alu_netlist: $(NETLISTS) $(TB) | build
	$(IVERILOG) -g2012 -s tb_alu -o $@ $^

build/%.v: rtl/%.sv | build
	$(YOSYS) -Q -l build/$*.log -p 'read_verilog -sv $<; synth -top $* -flatten; check -assert; stat; write_verilog -noattr $@'

build:
	mkdir -p $@

clean:
	rm -rf build
