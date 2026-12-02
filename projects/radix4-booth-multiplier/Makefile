IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys

RTL := rtl/controller.sv rtl/datapath.sv rtl/top_module.sv
TB := tests/tb_booth.sv

.PHONY: test synth test-netlist clean

test: build/tb_booth
	$(VVP) $<

synth: build/top_module.v

test-netlist: build/tb_booth_netlist
	$(VVP) $< +quick

build/tb_booth: $(RTL) $(TB) | build
	$(IVERILOG) -g2012 -s tb_booth -o $@ $^

build/tb_booth_netlist: build/top_module.v $(TB) | build
	$(IVERILOG) -g2012 -s tb_booth -o $@ $^

build/top_module.v: $(RTL) | build
	$(YOSYS) -Q -l build/synthesis.log -p 'read_verilog -sv $^; synth -top top_module -flatten; check -assert; stat; write_verilog -noattr $@'

build:
	mkdir -p $@

clean:
	rm -rf build
