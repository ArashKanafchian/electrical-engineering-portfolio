IVERILOG ?= iverilog
VVP ?= vvp

RTL := $(wildcard rtl/*.sv)

.PHONY: test timing clean

test: build/tb_zero_counters
	$(VVP) $<

timing: build/tb_three_input_timing
	$(VVP) $<

build/tb_three_input_timing: $(RTL) tests/tb_three_input_timing.sv | build
	$(IVERILOG) -g2012 -s tb_three_input_timing -o $@ $^

build/tb_zero_counters: $(RTL) tests/tb_zero_counters.sv | build
	$(IVERILOG) -g2012 -s tb_zero_counters -o $@ $^

build:
	mkdir -p $@

clean:
	rm -rf build
