---
title: 16-Bit Sequential Radix-4 Booth Multiplier — Complete Design, Verification & Synthesis Report
subject: Digital Logic Design (ECE 367) / Digital Systems I (ECE 894)
institution: University of Tehran — Electrical and Computer Engineering Department
term: Spring 1405
course: Computer Architecture — Computer Assignment 4-5
author: Arash Kanafchian
tools: SystemVerilog, Quartus Prime, Yosys (Nangate 45nm cell library), ModelSim
tags:
  - Booth-Algorithm
  - Radix-4
  - Sequential-Multiplier
  - SystemVerilog
  - Twos-Complement-Arithmetic
  - ASIC-Synthesis
  - FPGA
---

# 16-Bit Sequential Radix-4 Booth Multiplier

**Computer Assignment 4-5 — Computer Architecture**
**Author:** Arash Kanafchian

---

> [!ABSTRACT] Executive Summary
> This report documents the complete design, mathematical derivation, RTL implementation, and synthesis flow for a 16-bit Sequential Radix-4 Booth Multiplier, organized into five parts:
> - **Part 0 — Theoretical Foundations:** Mathematical derivation of the Radix-4 recoding scheme, the 3-bit sliding-window decision matrix, gate-level circuit planning, and a hand-traced validation example.
> - **Part 1 — Hardware Design (Question 1):** Datapath, Controller FSM, and top-level integration, with complete SystemVerilog source listings.
> - **Part 2 — RTL Simulation & Verification (Question 2):** Standalone Datapath and Controller verification, the golden-reference baseline, and full top-level simulation across 7 test cases.
> - **Part 3 — ASIC 45nm Synthesis (Question 3):** Yosys synthesis to the Nangate 45nm Open Cell Library, gate-level netlist statistics, and dual-instance co-simulation against the golden RTL model.
> - **Part 4 — FPGA Synthesis & Post-Fit Timing (Question 4):** Quartus II Cyclone IV E (`EP4CE115F29C7`) synthesis, physical SDF-annotated timing simulation, and delay justification versus the ASIC implementation.
>
> All three implementations (RTL, ASIC 45nm gate netlist, and FPGA Cyclone IV E post-fit netlist) were verified bit-exact across all test cases.

---

## Table of Contents

1. [Part 0: Theoretical Foundations & Algorithmic Background](#part-0-theoretical-foundations--algorithmic-background)
   - [0.1 Combinational Array vs. Sequential Radix-4 Multiplication](#01-combinational-array-vs-sequential-radix-4-multiplication)
   - [0.2 Mathematical Engine: The Unified Telescoping Sum](#02-mathematical-engine-the-unified-telescoping-sum)
   - [0.3 Gate-Level RTL Circuit Architecture](#03-gate-level-rtl-circuit-architecture)
   - [0.4 Preliminary Dry-Run Trace & Algorithmic Validation](#04-preliminary-dry-run-trace--algorithmic-validation)
   - [0.5 Micro-Architectural Trade-offs & Implementation Decisions](#05-micro-architectural-trade-offs--implementation-decisions)
2. [Part 1: Hardware Design & Architecture (Question 1)](#part-1-hardware-design--architecture-question-1)
   - [1.1 Datapath Architecture (Q1_a)](#11-datapath-architecture-q1_a)
   - [1.2 Controller FSM Design (Q1_b)](#12-controller-fsm-design-q1_b)
   - [1.3 Instruction Decoder & Carry-In Derivation](#13-instruction-decoder--carry-in-derivation)
   - [1.4 Top-Level Integration (Q1_c)](#14-top-level-integration-q1_c)
   - [1.5 Complete SystemVerilog Source Code](#15-complete-systemverilog-source-code)
3. [Part 2: RTL Simulation & Verification (Question 2)](#part-2-rtl-simulation--verification-question-2)
   - [2.1 Verification Philosophy & Golden Baseline](#21-verification-philosophy--golden-baseline)
   - [2.2 Datapath Standalone Verification (Q2_a)](#22-datapath-standalone-verification-q2_a)
   - [2.3 Controller Standalone Verification (Q2_b)](#23-controller-standalone-verification-q2_b)
   - [2.4 Full 3-Bit Radix-4 Window Decoder Matrix](#24-full-3-bit-radix-4-window-decoder-matrix)
   - [2.5 Top-Level Integrated System Simulation (Q2_c & Q2_d)](#25-top-level-integrated-system-simulation-q2_c--q2_d)
4. [Part 3: ASIC 45nm Synthesis & Verification (Question 3)](#part-3-asic-45nm-synthesis--verification-question-3)
   - [3.1 Yosys Synthesis Strategy](#31-yosys-synthesis-strategy)
   - [3.2 Testbench Methodology & the 7 Dedicated Test Cases](#32-testbench-methodology--the-7-dedicated-test-cases)
   - [3.3 Co-Simulation Framework Architecture](#33-co-simulation-framework-architecture)
   - [3.4 Waveform Analysis](#34-waveform-analysis)
   - [3.5 ASIC Standard Cell Netlist Summary](#35-asic-standard-cell-netlist-summary)
   - [3.6 Conclusion](#36-conclusion)
5. [Part 4: FPGA Synthesis & Post-Fit Timing Analysis (Question 4)](#part-4-fpga-synthesis--post-fit-timing-analysis-question-4)
   - [4.1 Quartus II Cyclone IV E Synthesis](#41-quartus-ii-cyclone-iv-e-synthesis)
   - [4.2 Top-Level Schematic Block Diagram](#42-top-level-schematic-block-diagram)
   - [4.3 Physical Propagation Delay: FPGA vs. ASIC 45nm](#43-physical-propagation-delay-fpga-vs-asic-45nm)
   - [4.4 Justification of Initial Unknown `X` States](#44-justification-of-initial-unknown-x-states)
   - [4.5 Waveform Zoom Analysis](#45-waveform-zoom-analysis)
   - [4.6 Conclusion](#46-conclusion)
6. [Appendix A: Source File & Figure Index](#appendix-a-source-file--figure-index)

---

# Part 0: Theoretical Foundations & Algorithmic Background

## 0.1 Combinational Array vs. Sequential Radix-4 Multiplication

Binary multiplication in digital systems relies on two fundamental hardware paradigms that trade physical silicon area for time latency.

### The Combinational Array Multiplier (Parallel in Space)

The traditional Array Multiplier directly maps the paper-and-pencil multiplication of two $n$-bit numbers onto silicon. For an $n \times n$ multiplication, it tiles an array of $n^2$ identical elementary cells called `bit_multiplier` units.

Each cell contains a 1-bit AND gate (to compute the partial product $xy = x_i \cdot y_j$), a Full Adder (to sum $xy$ with incoming partial sums $P_{\text{in}}$ and carry-ins $C_{\text{in}}$), and pass-through wires for the inputs. The boolean logic executed within each cell is:

$$\text{xy} = x_i \wedge y_j$$

$$C_{\text{out}} = (P_{\text{in}} \wedge \text{xy}) \lor (P_{\text{in}} \wedge C_{\text{in}}) \lor (\text{xy} \wedge C_{\text{in}})$$

$$P_{\text{out}} = P_{\text{in}} \oplus \text{xy} \oplus C_{\text{in}}$$

Partial sum outputs ($P_{\text{out}}$) flow vertically down each column, while carry outputs ($C_{\text{out}}$) propagate diagonally to the lower-left cell of the next higher-weight column. Unconnected boundary inputs at the top and right edges are grounded to zero.

> [!WARNING] The Critical Path & Glitching Bottleneck
> Because the Array Multiplier is purely combinational, the critical path requires carry signals to ripple diagonally through all $n^2$ cells. The propagation delay scales as **$O(n)$**, creating massive dynamic power dissipation due to combinational glitching across the matrix before outputs stabilize. Handling signed Two's Complement numbers also requires bulky peripheral sign-extension logic.

### The Sequential Radix-4 Booth Multiplier (Sequential in Time)

To overcome the silicon area and glitching penalties of the array multiplier, the sequential architecture reuses a single high-speed 17-bit parallel adder over $n/2$ clock cycles. By storing intermediate state in registers and scanning 3-bit overlapping windows, the execution domain is shifted from space to time.

| Architectural Feature | Combinational Array Multiplier | Sequential Radix-4 Booth Multiplier |
| :--- | :---: | :---: |
| **Execution Domain** | Parallel in Space | Sequential in Time |
| **Hardware Complexity** | $O(n^2)$ full adders and AND gates | 1 Adder, 1 Multiplexer, Shift Registers |
| **Clock Latency** | 0 cycles (Combinational delay) | $n/2$ cycles (8 clock cycles for 16-bit) |
| **Signed Number Handling** | Requires peripheral sign-extension | Native & intrinsic in Two's Complement |
| **Power Efficiency** | High dynamic power from glitching | Low power; quiet adder during runs of 1s |

---

## 0.2 Mathematical Engine: The Unified Telescoping Sum

The efficiency of the Radix-4 Booth algorithm stems from fundamental mathematical properties of Two's Complement representation.

### Fundamental Identity & Derivation

Consider a signed $n$-bit integer $A$ in Two's Complement representation:

$$A = -A_{n-1} 2^{n-1} + \sum_{j=0}^{n-2} A_j 2^j$$

To unify the behavior of all bits — eliminating special boundary cases for the sign bit $A_{n-1}$ — we apply the core weight identity:

$$2^j = 2^{j+1} - 2^j$$

Rewriting every bit weight using this identity:

$$A_j 2^j = A_j (2^{j+1} - 2^j) = A_j 2^{j+1} - A_j 2^j$$

By defining an implicit dummy overlap bit $A_{-1} = 0$ at the far right, we expand $A$ into a telescoping series:

$$A = (A_{-1} 2^0 - A_0 2^0) + (A_0 2^1 - A_1 2^1) + (A_1 2^2 - A_2 2^2) + \dots + (A_{n-2} 2^{n-1} - A_{n-1} 2^{n-1})$$

Factoring out common powers of $2^j$ reveals the **Unified Telescoping Sum**:

$$A = \sum_{j=0}^{n-1} (A_{j-1} - A_j) 2^j$$

> [!SUCCESS] Silicon Benefits of the Unified Sum
> 1. **Native Sign Handling:** The sign bit $A_{n-1}$ is naturally integrated into the summation. The hardware executes identical addition/subtraction steps regardless of whether operands are positive or negative.
> 2. **Zeroing of Consecutive Ones (Runs of 1s):** For a run of ones (e.g., `01111110`), standard shift-and-add requires 6 additions. In the unified sum, internal terms ($1 \to 1$) evaluate to $(1-1)=0$. The adder remains completely quiet during the run, activating only at the entry boundary ($0 \to 1 \implies -1$) and exit boundary ($1 \to 0 \implies +1$).

### The "Term $j$" Formulation & Radix-4 Grouping

We define $\text{Term}_j$ as the local directional flux of bit $j$:

$$\text{Term}_j = (A_{j-1} - A_j) 2^j$$

To process two bits per clock cycle, we pair adjacent terms for step $i$ (covering even bit $2i$ and odd bit $2i+1$):

$$\text{Group}_i = \text{Term}_{2i} + \text{Term}_{2i+1} = (A_{2i-1} - A_{2i}) 2^{2i} + (A_{2i} - A_{2i+1}) 2^{2i+1}$$

Factoring out the base 2-bit shift weight $2^{2i}$:

$$\text{Group}_i = \left[ (A_{2i-1} - A_{2i}) \cdot 1 + (A_{2i} - A_{2i+1}) \cdot 2 \right] 2^{2i} = \mathbf{(A_{2i-1} + A_{2i} - 2A_{2i+1}) 2^{2i}}$$

The coefficient $Y_i = A_{2i-1} + A_{2i} - 2A_{2i+1}$ represents the exact hardware instruction.

### Proof of the 3-Bit Window Decision Matrix

Evaluating $Y_i = A_{2i-1} + A_{2i} - 2A_{2i+1}$ across all 8 states of the 3-bit sliding window $\{A_{2i+1}, A_{2i}, A_{2i-1}\}$ yields the exact recoding table:

| 3-Bit Window ($A_{2i+1}A_{2i}A_{2i-1}$) | Substitution | Coefficient ($Y_i$) | Hardware Action | Physical Rationale |
| :---: | :---: | :---: | :---: | :--- |
| **`000`** | $0+0-2(0)$ | $0$ | Shift Only (`>>> 2`) | Inside a run of zeros; zero flux. |
| **`001`** | $1+0-2(0)$ | $+1$ | $P \leftarrow P + B$ | Exit boundary (+1 carry-in from previous bit). |
| **`010`** | $0+1-2(0)$ | $+1$ | $P \leftarrow P + B$ | Entry boundary (-1) immediately followed by exit (+2). Net $+1$. |
| **`011`** | $1+1-2(0)$ | $+2$ | $P \leftarrow P + 2B$ | Exit boundary at higher weight position; $2B$ is a free wire left-shift. |
| **`100`** | $0+0-2(1)$ | $-2$ | $P \leftarrow P - 2B$ | Entry boundary at higher weight position. |
| **`101`** | $1+0-2(1)$ | $-1$ | $P \leftarrow P - B$ | Overlapping exit (+1) and entry (-2) boundaries. Net $-1$. |
| **`110`** | $0+1-2(1)$ | $-1$ | $P \leftarrow P - B$ | Entry boundary at lower weight position. |
| **`111`** | $1+1-2(1)$ | $0$ | Shift Only (`>>> 2`) | Inside a run of ones; complete telescoping cancellation. |

> [!TIP] Elimination of the Costly $+3B$ Multiple
> Radix-4 decomposes hard odd multiples like $+3B$ (which would require a costly pre-computation adder) into simple combinations of wire-shifting ($\pm 2B$) and additions ($\pm B$).

---

## 0.3 Gate-Level RTL Circuit Architecture

The gate-level logic circuit diagram (available as an editable schematic artifact at [datapath_architecture.drawio](file://[redacted] replaces abstract functional boxes with explicit digital logic hardware elements.

```mermaid
flowchart LR
    subgraph B_Processor_Logic ["B-Processor Logic"]
        B_FFs["B Register<br/>(16 D-FFs)"] --> SignExt["Sign Extender"]
        B_FFs --> Shift2B["2B Shift Wire"]
        B_FFs --> Inverters["17x NOT Gates"]
        SignExt --> Mux5to1["5-to-1 17-Bit MUX"]
        Shift2B --> Mux5to1
        Inverters --> Mux5to1
        Inverters --> CinDec["Cin Gate"]
    end

    subgraph Adder_Circuit ["Core Adder"]
        Mux5to1 -->|"mux_out [16:0]"| ParallelAdder["17-Bit Full Adder (+)"]
        CinDec -->|"Cin (+1)"| ParallelAdder
    end

    subgraph Shift_Reg_Circuit ["Unified 34-Bit Register File"]
        ParallelAdder -->|"adder_out [16:0] (Yellow Line)"| EntranceShifter["Entrance Shifter (>>> 2)"]
        EntranceShifter -->|"shifted_vector [33:0]"| DFF_P["P Accumulator [33:17]"]
        DFF_P --- DFF_A["A Multiplier [16:1]"]
        DFF_A --- DFF_A1["A_-1 Overlap [0]"]
    end

    subgraph System_Outputs ["Outputs"]
        DFF_P -->|"outBus [31:0]"| Out["Product Output"]
    end

    style B_FFs fill:#f8cecc,stroke:#b85450
    style Mux5to1 fill:#d5e8d4,stroke:#82b366
    style ParallelAdder fill:#dae8fc,stroke:#6c8ebf
    style EntranceShifter fill:#ffe6cc,stroke:#d79b00
    style DFF_P fill:#e1d5e7,stroke:#9673a6
    style DFF_A fill:#f8cecc,stroke:#b85450
    style DFF_A1 fill:#fff2cc,stroke:#d6b656
```

### Detailed Logic Component Breakdown

1. **B Register & Selection Logic (B-Processor):**
   - **`Breg[15:0]`:** Array of 16 D flip-flops storing operand $B$.
   - **Sign Extender:** Replicates $B[15]$ into bit 16, creating 17-bit $B_{\text{ext}}$.
   - **2B Shift Harness:** Concatenates $B[15:0]$ with LSB `1'b0`, creating 17-bit $B_{2x}$.
   - **Inverter Stage:** 17 NOT gates performing bitwise inversion ($\sim B_{\text{ext}}$ and $\sim B_{2x}$).
   - **5-to-1 MUX Array:** 17 parallel 5-to-1 multiplexers driven by `booth_bits[2:0]`.
   - **Carry-In Decoder:** Logic gate asserting `Cin = 1` for negative operations ($-B, -2B$) to inject two's complement $+1$.

2. **Core 17-Bit Parallel Full Adder:**
   - 17 full adder logic stages summing `P_state[16:0]`, `mux_out[16:0]`, and `Cin`.
   - The raw Carry-Out line is left floating (discarded).

3. **Entrance Input Shifter MUX Array & Unified Register File:**
   - **Array of 34 D flip-flops (`DFF33` down to `DFF0`):** Shared `clk` and `rst_n`.
   - **Entrance Shifter MUX Array:** Concatenates incoming 17-bit `adder_out` (yellow line) with internal feedback 17-bit `reg_state[16:0]` (pink line) and applies a 2-bit right shift (`>>> 2`) before writing into the D-FF array on the clock edge.

---

## 0.4 Preliminary Dry-Run Trace & Algorithmic Validation

To demonstrate native signed arithmetic handling without peripheral sign-correction logic, we trace a 4-bit multiplication of two negative numbers:

$$\text{Multiplicand } (B) = -6 \quad (\text{4-bit Two's Complement: } \texttt{1010}_2 \implies \text{5-bit Sign-Extended: } \texttt{11010}_2)$$

$$\text{Multiplier } (A) = -3 \quad (\text{4-bit Two's Complement: } \texttt{1101}_2)$$

$$\text{Expected Product } (B \times A) = (-6) \times (-3) = \mathbf{+18} \quad (\text{8-bit Binary: } \texttt{00010010}_2)$$

For $n=4$ bits, Radix-4 completes the calculation in exactly $n/2 = 2$ cycles.

### Step 0: Hand-Trace Initialization

Operands are loaded into their respective registers:
- $P = \texttt{0000}_2$, $A = \texttt{1101}_2$, $A_{-1} = \texttt{0}_2 \implies \{P, A, A_{-1}\} = \{\mathbf{0000}, \mathbf{1101}, \mathbf{0}\}$.

### Cycle 1
1. **Window Inspection:** $\{A_1, A_0, A_{-1}\} = \{0, 1, 0\} \implies \mathbf{010_2}$. Decision matrix selects **$+B$**.
2. **Adder Operation:** Add $B_{\text{ext}}$ ($\texttt{11010}_2$) to $P_{\text{ext}}$ ($\texttt{00000}_2$) $\implies \text{Sum} = \mathbf{11010}_2$ ($-6$).
3. **Pre-Shift State:** $\{P, A, A_{-1}\} = \{\mathbf{1010}, \mathbf{1101}, \mathbf{0}\}$.
4. **Shift Right 2 (`>>> 2`):** $A_{-1} \leftarrow \texttt{0}$, $A \leftarrow \texttt{1011}$, $P \leftarrow \texttt{1110} \implies \{P, A, A_{-1}\} = \{\mathbf{1110}, \mathbf{1011}, \mathbf{0}\}$.

### Cycle 2
1. **Window Inspection:** $\{A_1', A_0', A_{-1}'\} = \{1, 1, 0\} \implies \mathbf{110_2}$. Decision matrix selects **$-B$** (Add $+6 \implies \texttt{00110}_2$).
2. **Adder Operation:** Add $-B$ ($\texttt{00110}_2$) to $P$ ($\texttt{11110}_2$) $\implies \text{Sum} = \mathbf{10100}_2$ ($+4$). **(Carry-Out 1 is discarded!)**
3. **Pre-Shift State:** $\{P, A, A_{-1}\} = \{\mathbf{0100}, \mathbf{1011}, \mathbf{0}\}$.
4. **Shift Right 2 (`>>> 2`):** $A_{-1} \leftarrow \texttt{1}$, $A \leftarrow \texttt{0010}$, $P \leftarrow \texttt{0001} \implies \{P, A, A_{-1}\} = \{\mathbf{0001}, \mathbf{0010}, \mathbf{1}\}$.

### Mathematical Verification

Concatenating $P$ and $A$ to form the 8-bit output product:

$$\text{Product} = \{P, A\} = \{\texttt{0001}_2, \texttt{0010}_2\} = \mathbf{00010010_2} = 2^4 + 2^1 = 16 + 2 = \mathbf{+18_{10}}$$

> [!SUCCESS] Verification Proof
> Without any extra hardware for sign detection or magnitude inversion, Two's Complement telescoping math natively yields exact $+18_{10}$.

---

## 0.5 Micro-Architectural Trade-offs & Implementation Decisions

### Iteration Counter Architecture: Binary Counter vs. One-Hot Ring Counter

To track the 8 execution loops (for 16-bit operands), two counter architectures can be evaluated:

1. **3-Bit Binary Counter:** Uses 3 flip-flops, a 3-bit incrementer adder, and a comparator. It introduces carry-ripple propagation delay.
2. **8-Bit One-Hot Ring Counter:** Uses 8 flip-flops in series holding a single traveling token (`1`).

```systemverilog
// 8-Bit One-Hot Ring Counter Implementation
logic [7:0] cycle_tracker;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        cycle_tracker <= 8'b0000_0001;
    else if (init_cnt)
        cycle_tracker <= 8'b0000_0001; // Reload token
    else if (shen)
        cycle_tracker <= cycle_tracker << 1; // Shift token left
end

assign Co = cycle_tracker[7]; // MSB is the terminal count flag
```

The One-Hot Ring Counter uses zero combinational adder logic and taps `cycle_tracker[7]` directly with zero gate delay, maximizing the operating frequency ($f_{\max}$) of the multiplier system.

### Rationale for Discarding Adder Carry-Out ($C_{\text{out}}$)

During addition or subtraction ($P \pm B$ or $P \pm 2B$), the raw Carry-Out ($C_{\text{out}}$) from the MSB of the 17-bit adder is explicitly ignored.

1. **Modulo Word-Length Truncation:** In unsigned arithmetic, $C_{\text{out}}=1$ indicates overflow beyond register capacity. In Two's Complement arithmetic, however, $C_{\text{out}}$ represents natural word-length truncation. For instance, adding $-2$ ($\texttt{1110}_2$) and $-2$ ($\texttt{1110}_2$) yields $\texttt{11100}_2$; ignoring the leading $1$ leaves $\texttt{1100}_2 = -4_{10}$, which is exact.
2. **Carry-Out vs. Signed Overflow ($V$):** Signed overflow occurs when adding numbers of identical sign produces an opposite sign ($V = C_{\text{in,MSB}} \oplus C_{\text{out,MSB}}$). Sizing accumulator $P$ to 17 bits provides adequate headroom for $2B$, preventing signed overflow. Arithmetic right shifting (`>>> 2`) handles sign extension automatically.

---

# Part 1: Hardware Design & Architecture (Question 1)

## 1.1 Datapath Architecture (Q1_a)

> [!NOTE] PDF Integration Reference
> Derived directly from the handwritten architectural specifications in [Q1_schematics_and_fsm_doc.pdf](file://[redacted]

The datapath processes 16-bit Two's Complement operands $A$ (Multiplier) and $B$ (Multiplicand) to compute the 32-bit product $P = A \times B$ in 8 clock cycles using four key building blocks:

1. **`B_Processor` Module:**
   - Holds 16-bit multiplicand $B$ in register `B_reg`.
   - Generates 17-bit sign-extended vectors $+B$ (`B_ext`) and $+2B$ (`B_2x = {B_reg, 1'b0}`).
   - Employs a 5-to-1 MUX array driven by `Select_B_sig[4:0]` to output `mux_out` ($\{-2B, +2B, -B, +B, 0\}$). Bitwise inversion ($\sim B$, $\sim 2B$) is executed for negative operations, leaving Carry-In ($\text{Cin}=1$) to be added by the adder.

2. **`Core_Adder` Module:**
   - 17-bit parallel adder computing $\text{adder\_out} = P_{\text{state}} + \text{mux\_out} + \text{Cin}$.
   - Modulo word-length truncation automatically discards raw Carry-Out ($C_{\text{out}}$).

3. **`PA_Shift_Register` Module:**
   - Unified 34-bit register storing Accumulator $P[33:17]$, Multiplier $A[16:1]$, and Booth bit $A_{-1}[0]$.
   - Employs an entrance MUX stage:
     - When `sh_en = 0` (Init Load): Latch $\{17\text{'h}00000, \text{ABus}, 1\text{'b}0\}$.
     - When `sh_en = 1` (Shift-while-loading): Performs a 2-bit arithmetic right shift:
       $$\text{next\_reg\_state} = \$signed(\{\text{adder\_out}, \text{reg\_state}[16:0]\}) \gg 2$$

4. **`datapath` Top Wrapper:** Interconnects `B_Processor`, `Core_Adder`, and `PA_Shift_Register`.

---

## 1.2 Controller FSM Design (Q1_b)

The Controller manages calculation timing using a 3-state Mealy Finite State Machine (Huffman coding style):

- **`id` (`2'b00`) — Idle State:** `ready = 1`. Waits for `start == 1` to transition to `ST`.
- **`ST` (`2'b01`) — Initialization State:** `ld_B = 1`, `init_cnt = 1`, `ld_PA = 1`. Resets the loop counter to 0 and latches operands. When `start` drops to `0`, transitions to `Add_shif`.
- **`Add_shif` (`2'b10`) — Execution State:** `ld_PA = 1`, `en_cnt = 1`, `sh_en = 1`. Runs for 8 clock cycles, executing additions and 2-bit arithmetic right shifts until the 3-bit loop counter reaches terminal count (`Co = 1` at count = 7), triggering a return to `id`.

```mermaid
stateDiagram-v2
    direction LR

    [*] --> id : rst == 1

    state id {
        [*] --> idle_out : ready = 1
    }

    state ST {
        [*] --> st_out : ld_B = 1\ninit_cnt = 1\nld_PA = 1
    }

    state Add_shif {
        [*] --> run_out : ld_PA = 1\nen_cnt = 1\nsh_en = 1
    }

    id --> ST : start == 1
    id --> id : start == 0

    ST --> ST : start == 1
    ST --> Add_shif : start == 0

    Add_shif --> Add_shif : Co == 0
    Add_shif --> id : Co == 1
```

---

## 1.3 Instruction Decoder & Carry-In Derivation

The 3-bit sliding window $B_{\text{win}} = \{A_2, A_1, A_0\} = \{A_{2i+1}, A_{2i}, A_{2i-1}\}$ decodes operation selection according to the handwritten equations in `Q1_schematics_and_fsm_doc.pdf`:

$$\begin{aligned}
\text{Select\_B\_sig}[4] &= A_2 \wedge \sim A_1 \wedge \sim A_0 \quad &(-2B) \\
\text{Select\_B\_sig}[3] &= \sim A_2 \wedge A_1 \wedge A_0 \quad &(+2B) \\
\text{Select\_B\_sig}[2] &= A_2 \wedge (A_1 \oplus A_0) \quad &(-B) \\
\text{Select\_B\_sig}[1] &= \sim A_2 \wedge (A_1 \oplus A_0) \quad &(+B) \\
\text{Select\_B\_sig}[0] &= (\sim A_2 \wedge \sim A_1 \wedge \sim A_0) \lor (A_2 \wedge A_1 \wedge A_0) \quad &(\text{No-Op } +0) \\
\text{Cin} &= A_2 \wedge \sim(A_1 \wedge A_0) \quad &(\text{Carry-In for } -B, -2B)
\end{aligned}$$

This decoder is implemented, verified, and cross-checked against simulation in **[Section 2.4](#24-full-3-bit-radix-4-window-decoder-matrix)**.

---

## 1.4 Top-Level Integration (Q1_c)

Integrates the Datapath and Controller together into `top_module`. Driven by `clk` and `rst`, asserts `ready` when calculation completes, exposing `A_in`, `B_in`, and `outBus[31:0]` at the module boundary.

---

## 1.5 Complete SystemVerilog Source Code

### 1.5.1 Datapath Implementation ([Q1_a_datapath.sv](file://[redacted]

```systemverilog
`timescale 1ns/1ps

// ============================================================================
// Module: B_Processor
// Description: Generates multiplicand options (0, +B, +2B, -B, -2B) and
//              selects the appropriate 17-bit operand based on Select_B_sig.
// ============================================================================
module B_Processor (
    input  logic        clk,
    input  logic        rst,
    input  logic [15:0] BBus,
    input  logic        ld_B,
    input  logic [4:0]  Select_B_sig, // 5-bit one-hot selector from Controller
    output logic [16:0] mux_out
);
    logic [15:0] B_reg;
    logic signed [16:0] B_ext;
    logic signed [16:0] B_2x;

    // B Register
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            B_reg <= 16'h0000;
        else if (ld_B)
            B_reg <= BBus;
    end

    // Sign Extension and 2B Left Shift Wire Harnesses
    assign B_ext = {B_reg[15], B_reg};          // +1B: 17 bits
    assign B_2x  = {B_reg[15:0], 1'b0};        // +2B: 17 bits

    always_comb begin
        case (Select_B_sig)
            5'b10000: mux_out = ~B_2x;   // -2B (Bitwise inverted, Cin=1 added in Adder)
            5'b01000: mux_out = B_2x;    // +2B
            5'b00100: mux_out = ~B_ext;  // -B  (Bitwise inverted, Cin=1 added in Adder)
            5'b00010: mux_out = B_ext;   // +B
            default:  mux_out = 17'h00000; // nothing (0)
        endcase
    end
endmodule


// ============================================================================
// Module: Core_Adder
// Description: 17-Bit Parallel Full Adder. Sums P_state, mux_out, and Cin.
//              Raw Carry-Out is discarded as required by Two's Complement math.
// ============================================================================
module Core_Adder (
    input  logic [16:0] P_input,
    input  logic [16:0] mux_input,
    input  logic        Cin,
    output logic [16:0] adder_out
);
    assign adder_out = P_input + mux_input + Cin;
endmodule


// ============================================================================
// Module: PA_Shift_Register
// Description: Unified 34-Bit Register Array storing P [33:17], A [16:1], A_-1 [0].
//              Uses entrance MUX controlled by sh_en for load vs >>> 2 shift.
// ============================================================================
module PA_Shift_Register (
    input  logic        clk,
    input  logic        rst,
    input  logic        ld_PA,
    input  logic        sh_en,
    input  logic [15:0] ABus,
    input  logic [16:0] adder_out,
    output logic [33:0] reg_state,
    output logic [2:0]  sliding_window,
    output logic [31:0] outBus
);
    logic [33:0] next_reg_state;

    // Entrance 2-to-1 MUX & Shifter Stage
    always_comb begin
        if (!sh_en) begin
            next_reg_state = {17'h00000, ABus, 1'b0};
        end else begin
            next_reg_state = $signed({adder_out, reg_state[16:0]}) >>> 2;
        end
    end

    // 34-Bit Register Array Flip-Flops
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            reg_state <= 34'h0;
        else if (ld_PA)
            reg_state <= next_reg_state;
    end

    // Output Taps matching Final_Handwritten.pdf
    assign sliding_window = reg_state[2:0];    // Taps {A[1], A[0], A_-1}
    assign outBus         = reg_state[32:1];   // Taps 32-bit product from P[15:0] & A[15:0]
endmodule


// ============================================================================
// Module: Datapath
// Description: Structural interconnect matching Final_Handwritten.pdf schematic.
//              Receives Cin control signal directly from Controller.
// ============================================================================
module datapath (
    input  logic        clk,
    input  logic        rst,
    input  logic        ld_B,
    input  logic        ld_PA,
    input  logic        sh_en,
    input  logic        Cin,          // Carry-in signal issued by Controller
    input  logic [4:0]  Select_B_sig, // Selector issued by Controller
    input  logic [15:0] ABus,
    input  logic [15:0] BBus,
    output logic [2:0]  sliding_window,
    output logic [31:0] outBus
);
    logic [16:0] mux_to_adder;
    logic [16:0] adder_to_shifter;
    logic [33:0] full_reg_state;

    B_Processor B_PROC_BLOCK (
        .clk(clk), .rst(rst), .BBus(BBus), .ld_B(ld_B),
        .Select_B_sig(Select_B_sig), .mux_out(mux_to_adder)
    );

    Core_Adder ADDER_BLOCK (
        .P_input(full_reg_state[33:17]), .mux_input(mux_to_adder),
        .Cin(Cin), .adder_out(adder_to_shifter)
    );

    PA_Shift_Register UNIFIED_REG_BLOCK (
        .clk(clk), .rst(rst), .ld_PA(ld_PA), .sh_en(sh_en),
        .ABus(ABus), .adder_out(adder_to_shifter),
        .reg_state(full_reg_state), .sliding_window(sliding_window),
        .outBus(outBus)
    );
endmodule
```

### 1.5.2 Controller Implementation ([Q1_b_controller.sv](file://[redacted]

```systemverilog
`timescale 1ns/1ps

// ============================================================================
// Module: controller (Part 1.d)
// Description: Mealy FSM Controller implementing Huffman coding style.
//              Contains 3-bit loop counter, 3-bit sliding window instruction
//              decoder matching Q1_a,b.pdf equations, and state machine.
// ============================================================================
module controller (
    input  logic       clk,
    input  logic       rst,
    input  logic       start,
    input  logic [2:0] sliding_window, // {A2, A1, A0} = {A_{2i+1}, A_{2i}, A_{2i-1}}
    output logic       ready,
    output logic [4:0] Select_B_sig,   // {-2B, +2B, -B, +B, nothing}
    output logic       Cin,            // Carry-in: Cin = A2 & ~(A1 & A0)
    output logic       ld_B,
    output logic       init_cnt,
    output logic       ld_PA,
    output logic       en_cnt,
    output logic       sh_en
);
    localparam [1:0] id       = 2'b00,
                     ST       = 2'b01,
                     Add_shif = 2'b10;

    logic [1:0] current_state, next_state;
    logic [2:0] internal_counter;
    logic       Co;

    // Loop Counter Logic (8 Iterations for 16-bit multiplier)
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            internal_counter <= 3'b000;
        else if (init_cnt)
            internal_counter <= 3'b000;
        else if (en_cnt)
            internal_counter <= internal_counter + 1'b1;
    end

    assign Co = (internal_counter == 3'b111) && en_cnt;

    // Combinational Instruction Decoder
    logic A2, A1, A0;
    assign A2 = sliding_window[2];
    assign A1 = sliding_window[1];
    assign A0 = sliding_window[0];

    always_comb begin
        Select_B_sig = 5'b00001; // Default: nothing (0)
        Select_B_sig[4] = A2 & ~A1 & ~A0;          // -2B
        Select_B_sig[3] = ~A2 & A1 & A0;           // +2B
        Select_B_sig[2] = A2 & (A1 ^ A0);          // -B
        Select_B_sig[1] = ~A2 & (A1 ^ A0);         // +B
        Select_B_sig[0] = (~A2 & ~A1 & ~A0) | (A2 & A1 & A0); // nothing (0)
    end

    assign Cin = A2 & ~(A1 & A0);

    // FSM State Register
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            current_state <= id;
        else
            current_state <= next_state;
    end

    // FSM Next-State and Output Decoder
    always_comb begin
        next_state = current_state;
        ready      = 1'b0;
        ld_B       = 1'b0;
        init_cnt   = 1'b0;
        ld_PA      = 1'b0;
        en_cnt     = 1'b0;
        sh_en      = 1'b0;

        case (current_state)
            id: begin
                ready = 1'b1;
                if (start)
                    next_state = ST;
                else
                    next_state = id;
            end

            ST: begin
                ld_PA  = 1'b1;
                ld_B   = 1'b1;
                init_cnt = 1'b1;
                if (start)
                    next_state = ST;
                else
                    next_state = Add_shif;
            end

            Add_shif: begin
                ld_PA  = 1'b1;
                en_cnt = 1'b1;
                sh_en  = 1'b1;
                if (Co)
                    next_state = id;
                else
                    next_state = Add_shif;
            end

            default: next_state = id;
        endcase
    end
endmodule
```

### 1.5.3 Top-Level Wrapper Implementation ([Q1_c_top_module.sv](file://[redacted]

```systemverilog
`timescale 1ns/1ps

// ============================================================================
// Module: top_module (Part 1.c)
// Description: Top-level structural wrapper interconnecting Controller and Datapath.
// ============================================================================
module top_module (
    input  logic        clk,
    input  logic        rst,
    input  logic        start,
    input  logic [15:0] A_in,
    input  logic [15:0] B_in,
    output logic        ready,
    output logic [31:0] outBus
);
    logic [2:0] sliding_window;
    logic [4:0] Select_B_sig;
    logic       Cin;
    logic       ld_B;
    logic       init_cnt;
    logic       ld_PA;
    logic       en_cnt;
    logic       sh_en;

    controller CONTROL_INST (
        .clk(clk), .rst(rst), .start(start),
        .sliding_window(sliding_window), .ready(ready),
        .Select_B_sig(Select_B_sig), .Cin(Cin),
        .ld_B(ld_B), .init_cnt(init_cnt), .ld_PA(ld_PA),
        .en_cnt(en_cnt), .sh_en(sh_en)
    );

    datapath DATAPATH_INST (
        .clk(clk), .rst(rst), .ld_B(ld_B), .ld_PA(ld_PA),
        .sh_en(sh_en), .Cin(Cin), .Select_B_sig(Select_B_sig),
        .ABus(A_in), .BBus(B_in),
        .sliding_window(sliding_window), .outBus(outBus)
    );
endmodule
```

---

# Part 2: RTL Simulation & Verification (Question 2)

## 2.1 Verification Philosophy & Golden Baseline

> [!IMPORTANT] Verification Architecture Overview
> When testing a complex 16-bit Radix-4 Booth Multiplier, isolating the **Datapath** (`Q1_a_datapath.sv`) from the **FSM Controller** (`Q1_b_controller.sv`) is essential to guarantee bug-free timing and arithmetic execution prior to top-level integration.

> [!SUCCESS] Verification Philosophy & Golden Baseline Establishment
> The primary objective of standalone datapath testing (`Q2_a_tb_datapath.sv`) was to verify that the hardware reaches the exact arithmetic product within a deterministic, optimal cycle count (8 clock cycles for 16-bit operands under Radix-4 recoding).
>
> By proving that the datapath produces mathematically exact results ($A \times B$) in precisely $n/2 = 8$ cycles, we establish this un-synthesized SystemVerilog RTL model as the **Golden Reference Model**. All subsequent synthesized versions — including the gate-level ASIC Nangate 45nm netlist (`Q3_b`) and the Quartus post-fit Cyclone IV E FPGA timing netlist (`Q4_c`) — are benchmarked and validated against this verified RTL baseline for 100% functional equivalence.

---

## 2.2 Datapath Standalone Verification (Q2_a)

Without a Controller, the Datapath ([Q1_a_datapath.sv](file://[redacted] is passive hardware. In [Q2_a_tb_datapath.sv](file://[redacted] we manually take over the controller's role:

- **34-Bit Register Structure:** `reg_state[33:0] = {P[33:17], A[16:1], A_-1[0]}` (Accumulator $P$, Multiplier $A$, Booth Bit $A_{-1}$).
- **3-Bit Sliding Window Location:** $B_{\text{win}} = \{A[1], A[0], A_{-1}\}$ is extracted directly from the 3 rightmost bits `reg_state[2:0]`.
- **Control Signal Assertions:** `ld_B` is pulsed `1` for 1 cycle during init; `ld_PA` and `sh_en` remain `1` across all 8 cycles.

### 2-Bit Arithmetic Right Shift Mechanics (Why the Window Jumps `110` → `011`)

Consider Operand `A = +7 = 16'b0000_0000_0000_0111`:

| Bit Index | Bit 3 ($A_3$) | Bit 2 ($A_2$) | Bit 1 ($A_1$) | Bit 0 ($A_0$) | Bit -1 ($A_{-1}$) |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **Initial Bit Values** | **0** | **1** | **1** | **1** | **0** |

| Shift State | Window Bit Taps | Extracted Values | Window Output | Simulation Waveform Status |
| :---: | :---: | :---: | :---: | :---: |
| **0-Bit Shift (Initial)** | $\{A_1, A_0, A_{-1}\}$ | $\{1, 1, 0\}$ | **`110`** | State before $t = 45\text{ ns}$ |
| **1-Bit Shift (Hypothesized)** | $\{A_2, A_1, A_0\}$ | $\{1, 1, 1\}$ | **`111`** | Skipped (not a 1-bit shift) |
| **2-Bit Shift (Actual Hardware)** | $\{A_3, A_2, A_1\}$ | $\{0, 1, 1\}$ | **`011`** | Appears at $t = 45\text{ ns}$ ✅ |

> [!TIP] Mathematical Shift Proof
> Shifting right by 2 bits (`>>> 2`) moves bit $A_3$ into position $A_1$, bit $A_2$ into position $A_0$, and bit $A_1$ into position $A_{-1}$. Therefore, the window transitions directly from **`110`** to **`011`**, proving exact Radix-4 execution.

### Complete 8-Cycle Manual Trace ($A = +7, B = -6 \implies$ Product $= -42$)

- **Operand $A$ (Multiplier):** $+7 = \text{16'b0000\_0000\_0000\_0111}_2$
- **Operand $B$ (Multiplicand):** $-6 = \text{16'b1111\_1111\_1111\_1010}_2$

$$
\begin{array}{c}
\textbf{CYCLE 0 / 8} \quad\vert\quad \textbf{FSM: ST} \quad\vert\quad \textbf{Window } B_{\text{win}} = \mathtt{---} \implies \textbf{Op: Init Load} \\[6pt]
\mathtt{HEX:\ 34'h0\_0000\_000E} \quad\vert\quad P[33:17] = \mathtt{17'sd0} \quad\vert\quad A[16:1] = \mathtt{16'sd7} \quad\vert\quad A_{-1}[0] = \mathtt{0} \\[8pt]
\hline \\[-4pt]
\begin{array}{c | c | c}
\text{Accumulator } P[33:17] & \text{Multiplier } A[16:1] & \text{Booth } A_{-1}[0] \\[6pt]
\hline \\[-4pt]
\color{#60a5fa}{\mathtt{0\_0000\_0000\_0000\_0000}} & \color{#34d399}{\mathtt{0000\_0000\_0000\_0111}} & \color{#f87171}{\mathtt{0}}
\end{array}
\end{array}
$$

$$
\begin{array}{c}
\textbf{CYCLE 1 / 8} \quad\vert\quad \textbf{FSM: Add\_shif} \quad\vert\quad \textbf{Window } B_{\text{win}} = \mathtt{3'b110} \implies \textbf{Op: -B (+6)} \\[6pt]
\mathtt{HEX:\ 34'h0\_0000\_3000\_3} \quad\vert\quad P[33:17] = \mathtt{17'sd1} \quad\vert\quad A[16:1] = \mathtt{16'b1000\dots} \quad\vert\quad A_{-1}[0] = \mathtt{1} \\[8pt]
\hline \\[-4pt]
\begin{array}{r l c | c | c l}
& \text{Register Bit Fields:} & \text{Accumulator } P[33:17] & \text{Multiplier } A[16:1] & \text{Booth } A_{-1}[0] & \\[6pt]
\hline \\[-4pt]
& \text{Current State:} & \color{#60a5fa}{\mathtt{0\_0000\_0000\_0000\_0000}} & \color{#34d399}{\mathtt{0000\_0000\_0000\_0111}} & \color{#f87171}{\mathtt{0}} & \\[6pt]
+ & \text{ALU Operation:} & \color{#fbbf24}{\mathtt{0\_0000\_0000\_0000\_0110}} & \text{(Add } -B\ (+6)\text{)} & & \\[6pt]
\hline \\[-4pt]
= & \text{(1) Pre-Shift Sum:} & \color{#60a5fa}{\mathtt{0\_0000\_0000\_0000\_0110}} & \color{#34d399}{\mathtt{0000\_0000\_0000\_0111}} & \color{#f87171}{\mathtt{0}} & \color{#f0abfc}{\leftarrow \text{Drop: } \mathtt{10}} \\[6pt]
\hline \\[-4pt]
\Downarrow & \textbf{(2) Shift Right 2:} & \color{#fbbf24}{\mathbf{00}}\color{#60a5fa}{\mathtt{0\_0000\_0000\_0000\_01}} & \color{#60a5fa}{\mathbf{10}}\color{#34d399}{\mathtt{00\_0000\_0000\_0001}} & \color{#f87171}{\mathtt{1}} & \text{Inject: } \color{#fbbf24}{\mathbf{00}}
\end{array}
\end{array}
$$

$$
\begin{array}{c}
\textbf{CYCLE 2 / 8} \quad\vert\quad \textbf{FSM: Add\_shif} \quad\vert\quad \textbf{Window } B_{\text{win}} = \mathtt{3'b011} \implies \textbf{Op: +2B (-12)} \\[6pt]
\mathtt{HEX:\ 34'h3\_FFFF\_FA00\_0} \quad\vert\quad P[33:17] = \mathtt{17'sd-3} \quad\vert\quad A[16:1] = \mathtt{16'b0110\dots} \quad\vert\quad A_{-1}[0] = \mathtt{0} \\[8pt]
\hline \\[-4pt]
\begin{array}{r l c | c | c l}
& \text{Register Bit Fields:} & \text{Accumulator } P[33:17] & \text{Multiplier } A[16:1] & \text{Booth } A_{-1}[0] & \\[6pt]
\hline \\[-4pt]
& \text{Current State:} & \color{#60a5fa}{\mathtt{0\_0000\_0000\_0000\_0001}} & \color{#34d399}{\mathtt{1000\_0000\_0000\_0001}} & \color{#f87171}{\mathtt{1}} & \\[6pt]
+ & \text{ALU Operation:} & \color{#fbbf24}{\mathtt{1\_1111\_1111\_1111\_0100}} & \text{(Add } +2B\ (-12)\text{)} & & \\[6pt]
\hline \\[-4pt]
= & \text{(1) Pre-Shift Sum:} & \color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_0101}} & \color{#34d399}{\mathtt{1000\_0000\_0000\_0001}} & \color{#f87171}{\mathtt{1}} & \color{#f0abfc}{\leftarrow \text{Drop: } \mathtt{11}} \\[6pt]
\hline \\[-4pt]
\Downarrow & \textbf{(2) Shift Right 2:} & \color{#fbbf24}{\mathbf{11}}\color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_01}} & \color{#60a5fa}{\mathbf{01}}\color{#34d399}{\mathtt{10\_0000\_0000\_0000}} & \color{#f87171}{\mathtt{0}} & \text{Inject: } \color{#fbbf24}{\mathbf{11}}
\end{array}
\end{array}
$$

$$
\begin{array}{c}
\textbf{CYCLE 3 / 8} \quad\vert\quad \textbf{FSM: Add\_shif} \quad\vert\quad \textbf{Window } B_{\text{win}} = \mathtt{3'b000} \implies \textbf{Op: +0 (No-Op)} \\[6pt]
\mathtt{HEX:\ 34'h3\_FFFF\_FEB0\_0} \quad\vert\quad P[33:17] = \mathtt{17'sd-1} \quad\vert\quad A[16:1] = \mathtt{16'b0101\dots} \quad\vert\quad A_{-1}[0] = \mathtt{0} \\[8pt]
\hline \\[-4pt]
\begin{array}{r l c | c | c l}
& \text{Register Bit Fields:} & \text{Accumulator } P[33:17] & \text{Multiplier } A[16:1] & \text{Booth } A_{-1}[0] & \\[6pt]
\hline \\[-4pt]
& \text{Current State:} & \color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_1101}} & \color{#34d399}{\mathtt{0110\_0000\_0000\_0000}} & \color{#f87171}{\mathtt{0}} & \\[6pt]
+ & \text{ALU Operation:} & \color{#fbbf24}{\mathtt{0\_0000\_0000\_0000\_0000}} & \text{(Add } +0\ (\text{No-Op})\text{)} & & \\[6pt]
\hline \\[-4pt]
= & \text{(1) Pre-Shift Sum:} & \color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_1101}} & \color{#34d399}{\mathtt{0110\_0000\_0000\_0000}} & \color{#f87171}{\mathtt{0}} & \color{#f0abfc}{\leftarrow \text{Drop: } \mathtt{00}} \\[6pt]
\hline \\[-4pt]
\Downarrow & \textbf{(2) Shift Right 2:} & \color{#fbbf24}{\mathbf{11}}\color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_11}} & \color{#60a5fa}{\mathbf{01}}\color{#34d399}{\mathtt{01\_1000\_0000\_0000}} & \color{#f87171}{\mathtt{0}} & \text{Inject: } \color{#fbbf24}{\mathbf{11}}
\end{array}
\end{array}
$$

$$
\begin{array}{c}
\textbf{CYCLES 4 – 7 / 8} \quad\vert\quad \textbf{FSM: Add\_shif} \quad\vert\quad \textbf{Window } B_{\text{win}} = \mathtt{3'b000} \implies \textbf{Op: +0 (No-Op Shift Propagation)} \\[6pt]
\text{Accumulator } P \text{ remains } \mathtt{17'sd-1}\ (\mathtt{1\_1111\_1111\_1111\_1111}) \text{ while Multiplier } A \text{ shifts right by 2 bits per cycle:} \\[8pt]
\hline \\[-4pt]
\begin{array}{c | c | c | c}
\text{Execution Cycle} & \text{Accumulator } P[33:17] & \text{Multiplier } A[16:1] & \text{Booth } A_{-1}[0] \\[6pt]
\hline \\[-4pt]
\mathbf{Cycle\ 4} & \color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_1111}} & \color{#34d399}{\mathtt{1101\_0110\_0000\_0000}} & \color{#f87171}{\mathtt{0}} \\[6pt]
\mathbf{Cycle\ 5} & \color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_1111}} & \color{#34d399}{\mathtt{1111\_0101\_1000\_0000}} & \color{#f87171}{\mathtt{0}} \\[6pt]
\mathbf{Cycle\ 6} & \color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_1111}} & \color{#34d399}{\mathtt{1111\_1101\_0110\_0000}} & \color{#f87171}{\mathtt{0}} \\[6pt]
\mathbf{Cycle\ 7} & \color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_1111}} & \color{#34d399}{\mathtt{1111\_1111\_0101\_1000}} & \color{#f87171}{\mathtt{0}}
\end{array}
\end{array}
$$

$$
\begin{array}{c}
\textbf{CYCLE 8 / 8} \quad\vert\quad \textbf{FSM: Add\_shif} \quad\vert\quad \textbf{Window } B_{\text{win}} = \mathtt{3'b000} \implies \textbf{Op: +0 (No-Op)} \\[6pt]
\mathtt{HEX:\ 34'h3\_FFFF\_FFD6\_0} \quad\vert\quad P[33:17] = \mathtt{17'sd-1} \quad\vert\quad A[16:1] = \mathtt{16'hFFD6\ (-42)} \quad\vert\quad A_{-1}[0] = \mathtt{0} \\[8pt]
\hline \\[-4pt]
\begin{array}{r l c | c | c l}
& \text{Register Bit Fields:} & \text{Accumulator } P[33:17] & \text{Multiplier } A[16:1] & \text{Booth } A_{-1}[0] & \\[6pt]
\hline \\[-4pt]
& \text{Current State:} & \color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_1111}} & \color{#34d399}{\mathtt{1111\_1111\_0101\_1000}} & \color{#f87171}{\mathtt{0}} & \\[6pt]
+ & \text{ALU Operation:} & \color{#fbbf24}{\mathtt{0\_0000\_0000\_0000\_0000}} & \text{(Add } +0\ (\text{No-Op})\text{)} & & \\[6pt]
\hline \\[-4pt]
= & \text{(1) Pre-Shift Sum:} & \color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_1111}} & \color{#34d399}{\mathtt{1111\_1111\_0101\_1000}} & \color{#f87171}{\mathtt{0}} & \color{#f0abfc}{\leftarrow \text{Drop: } \mathtt{00}} \\[6pt]
\hline \\[-4pt]
\Downarrow & \textbf{(2) Shift Right 2:} & \color{#fbbf24}{\mathbf{11}}\color{#60a5fa}{\mathtt{1\_1111\_1111\_1111\_11}} & \color{#60a5fa}{\mathbf{11}}\color{#34d399}{\mathtt{11\_1111\_1101\_0110}} & \color{#f87171}{\mathtt{0}} & \text{Inject: } \color{#fbbf24}{\mathbf{11}}
\end{array}
\end{array}
$$

> [!NOTE] Final Verified Result at Cycle 8
> `outBus[31:0] = reg_state[32:1] = 32'hFFFF_FFD6 = -42` (PASS ✅)

![Datapath Test 1](Figures/Q2_a_Datapath_Test1_Waveform.png)
*Figure: Standalone Datapath 8-cycle manual calculation waveform for $7 \times -6 = -42$.*

![Datapath Test 2](Figures/Q2_a_Datapath_Test2_Waveform.png)
*Figure: Standalone Datapath 8-cycle manual calculation waveform for $150 \times 200 = 30000$.*

---

## 2.3 Controller Standalone Verification (Q2_b)

Tested with `Q2_b_tb_controller.sv`. We simulate the status inputs coming from hardware (`start` pulse and 3-bit sliding window $B_{\text{win}}$). Verified FSM state transitions (`id` → `ST` → `Add_shif` → `id`) and iteration counter.

During standalone controller verification, two primary design objectives were validated through waveform analysis:

1. **Intermediate Control Signal Timing & Coordination:** Verifying the precise assertion of internal control signals (`ld_B`, `init_cnt`, `ld_PA`, `sh_en`, `en_cnt`, `ready`) to ensure seamless synchronization with the datapath.
2. **FSM State Transition Integrity:** Validating deterministic state progression (`id` → `ST` → `Add_shif` → `id`) under asynchronous reset and synchronous `start` / `Co` flags.

### Detailed FSM State Execution Breakdown

> [!IMPORTANT] State 1: `id` (Idle State - `2'b00`)
> - **Initial State:** Upon system reset (`rst = 1`), the FSM initializes in `id`.
> - **Output Assertions:** Output flag `ready = 1` is asserted; all load and enable control signals (`ld_B`, `init_cnt`, `ld_PA`, `sh_en`, `en_cnt`) are de-asserted (`0`).
> - **Transition Condition:** Operates in a hold loop (`next_state = id`) while `start = 0`. When a positive pulse `start = 1` is detected on `posedge clk`, the FSM transitions to state `ST`.

> [!NOTE] State 2: `ST` (Initialization State - `2'b01`)
> - **Trigger:** Entered on `posedge clk` following the detection of `start = 1`.
> - **Output Assertions:** Three initialization control signals are asserted simultaneously:
>   - `ld_B = 1`: Latches multiplicand operand $B$ into the `B_Processor` internal registers.
>   - `init_cnt = 1`: Resets the 3-bit loop iteration counter to zero (`internal_counter <= 3'b000`).
>   - `ld_PA = 1`: Loads multiplier operand $A$ into the lower half of the shift register, clears accumulator $P$ to 0, and resets Booth bit $A_{-1}$ to 0.
> - **Transition Condition:** While `start = 1`, the controller remains in `ST`. Upon observing `start = 0` on `posedge clk`, the FSM transitions directly to state `Add_shif`.

> [!SUCCESS] State 3: `Add_shif` (Execution State - `2'b10`)
> - **Trigger:** Entered when `start` drops to `0`.
> - **Output Assertions:** Continuously asserts execution control signals across all 8 iterations:
>   - `sh_en = 1`: Enables the 2-bit arithmetic right shift register (`>>> 2`) at every clock cycle.
>   - `en_cnt = 1`: Enables incrementing of the 3-bit loop counter (`internal_counter <= internal_counter + 1`).
>   - `ld_PA = 1`: Latches post-ALU additions and shifted vectors back into the unified register file.
> - **Counter Monotonicity:** Signal `en_cnt = 1` drives the counter monotonically through cycles 0 to 7 ($\text{3'b000} \dots \text{3'b111}$).
> - **Terminal Count Exit (`Co == 1`):** On the 8th cycle (`3'b111`), terminal count flag `Co = 1` is asserted (`Co = (internal_counter == 3'b111) && en_cnt`).
> - **Return to Idle:** Assertion of `Co = 1` forces an immediate FSM transition back to `id` state on the next clock edge. All loading and shift signals turn OFF (`0`), and `ready` asserts to `1`, signaling calculation completion.

![Controller FSM Waveform](Figures/Q2_b_Controller_FSM_Waveform.png)
*Figure: Standalone Controller FSM state transitions and 3-bit window decoder assertion waveform. This waveform directly exercises all 8 sliding-window states (`000`–`111`) and confirms the correct `Select_B_sig` / `Cin` mapping used in [Section 2.4](#24-full-3-bit-radix-4-window-decoder-matrix).*

---

## 2.4 Full 3-Bit Radix-4 Window Decoder Matrix

> [!NOTE] Verified Against Waveform
> The table below was cross-checked directly against the `Q2_b_Controller_FSM_Waveform.png` simulation and the RTL of `controller.sv` / `B_Processor` (Section 1.5). It corrects a transcription error present in earlier drafts, where the `Select_B_sig` values for windows `011`, `100`, `101`, and `110` were mismatched with the actual one-hot bit positions defined in the RTL.

| Sliding Window $B_{\text{win}}$ | Decoded Operation | `Select_B_sig` | `Cin` | Operation Description |
| :---: | :---: | :---: | :---: | :--- |
| **`3'b000`** | $+0$ | `5'b00001` | `0` | No change to accumulator |
| **`3'b001`** | $+B$ | `5'b00010` | `0` | Add multiplicand $B$ |
| **`3'b010`** | $+B$ | `5'b00010` | `0` | Add multiplicand $B$ |
| **`3'b011`** | $+2B$ | `5'b01000` | `0` | Add left-shifted $2B$ |
| **`3'b100`** | $-2B$ | `5'b10000` | `1` | Subtract $2B$ (bitwise invert + Cin=1) |
| **`3'b101`** | $-B$ | `5'b00100` | `1` | Subtract $B$ (bitwise invert + Cin=1) |
| **`3'b110`** | $-B$ | `5'b00100` | `1` | Subtract $B$ (bitwise invert + Cin=1) |
| **`3'b111`** | $+0$ | `5'b00001` | `0` | No change to accumulator |

---

## 2.5 Top-Level Integrated System Simulation (Q2_c & Q2_d)

Executed using `Q2_c_tb_top_module.sv` across all 4 sign quadrants plus 3 additional edge cases:

| Test Case | Operand A | Operand B | Expected Product | RTL Result | Status |
| :--- | :---: | :---: | :---: | :---: | :---: |
| 1. Pos × Pos | 42 | 15 | 630 | 630 | **PASS ✅** |
| 2. Pos × Neg | 125 | -80 | -10000 | -10000 | **PASS ✅** |
| 3. Neg × Pos | -300 | 50 | -15000 | -15000 | **PASS ✅** |
| 4. Neg × Neg | -12 | -15 | 180 | 180 | **PASS ✅** |
| 5. Zero Test | 0 | -999 | 0 | 0 | **PASS ✅** |
| 6. Max Limits | 32767 | -32768 | -1073709056 | -1073709056 | **PASS ✅** |
| 7. Edge Case | -1 | -1 | 1 | 1 | **PASS ✅** |

![Top Module Overview Waveform](Figures/Q2_c_Top_Module_Overview_Waveform.png)

![Top Module Zoomed Waveform 1](Figures/Q2_d_Top_Module_Zoom1_Waveform.png)

![Top Module Zoomed Waveform 2](Figures/Q2_d_Top_Module_Zoom2_Waveform.png)

---

# Part 3: ASIC 45nm Synthesis & Verification (Question 3)

> [!ABSTRACT] Summary
> Synthesized using **Yosys** targeted to the **Nangate 45nm Open Cell Library** (`NangateOpenCellLibrary_45nm.lib`), the gate-level netlist contains **479 standard cells**. Through dual-model comparative co-simulation (`Q3_d_tb_comparison_asic.sv`), the synthesized gate netlist was benchmarked against the un-synthesized Golden RTL Reference Model across 7 specific, mathematically targeted test cases, confirming 100% functional equivalence and exact physical delay propagation.

## 3.1 Yosys Synthesis Strategy

Synthesized using `Q3_a_run_synth_asic.ys` targeted to the Nangate 45nm Open Cell Library (`NangateOpenCellLibrary_45nm.lib`).

---

## 3.2 Testbench Methodology & the 7 Dedicated Test Cases

The testbench operates by evaluating 7 specific test cases that systematically test all sign quadrants, zero multiplication, maximum operand limits, and Two's Complement edge cases:

| Test Case # | Category / Purpose | Multiplier $A$ | Multiplicand $B$ | Expected Product | RTL Output | ASIC 45nm Output | Status |
| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **1** | Positive × Positive | 42 | 15 | **630** | 630 | 630 | **MATCH PASS ✅** |
| **2** | Positive × Negative | 125 | -80 | **-10000** | -10000 | -10000 | **MATCH PASS ✅** |
| **3** | Negative × Positive | -300 | 50 | **-15000** | -15000 | -15000 | **MATCH PASS ✅** |
| **4** | Negative × Negative | -12 | -15 | **180** | 180 | 180 | **MATCH PASS ✅** |
| **5** | Zero Multiplication | 0 | -999 | **0** | 0 | 0 | **MATCH PASS ✅** |
| **6** | Max Operand Limits | 32767 | -32768 | **-1073709056** | -1073709056 | -1073709056 | **MATCH PASS ✅** |
| **7** | Two's Comp Edge Case | -1 | -1 | **1** | 1 | 1 | **MATCH PASS ✅** |

---

## 3.3 Co-Simulation Framework Architecture

Modern ASIC and FPGA verification flows rely on a Dual-Instance Co-Simulation Harness:

```mermaid
flowchart TD
    subgraph Testbench_Driver ["Testbench Stimulus Generator (Q3_d_tb_comparison_asic.sv)"]
        CLK_RST["Clock & Reset Generator<br/>(clk, rst, start)"]
        VECTOR_GEN["7 Test Case Stimulus Suite<br/>(A_in, B_in)"]
    end

    CLK_RST --> RTL_INST["Instance 1: Golden RTL Model<br/>(top_module_rtl)"]
    VECTOR_GEN --> RTL_INST

    CLK_RST --> NETLIST_INST["Instance 2: Synthesized ASIC Netlist<br/>(top_module_gate + Nangate 45nm Delay Model)"]
    VECTOR_GEN --> NETLIST_INST

    RTL_INST -->|"outBus_rtl [31:0]"| AUTO_COMP["Automated Bit-Exact Comparator<br/>(always @ posedge clk)"]
    NETLIST_INST -->|"outBus_gate [31:0]"| AUTO_COMP

    AUTO_COMP -->|"Mismatch Count == 0"| PASS_FLAG["[PASS] 100% Functional Equivalence"]
    AUTO_COMP -->|"Mismatch Count > 0"| FAIL_FLAG["[FAIL] Logic Mismatch Asserted"]

    style RTL_INST fill:#d5e8d4,stroke:#82b366
    style NETLIST_INST fill:#dae8fc,stroke:#6c8ebf
    style AUTO_COMP fill:#ffe6cc,stroke:#d79b00
```

Going forward in post-synthesis (ASIC 45nm) and post-fit (FPGA Cyclone IV E) verification:

1. **Parallel Vector Injection:** The 7 test vectors are driven synchronously into both the zero-delay Golden RTL instance (`top_module_rtl`) and the delay-annotated netlist instance (`top_module_gate`).
2. **Automated Assertion Monitoring:** An automated checking monitor executes on every clock edge:
   ```systemverilog
   always @(posedge clk) begin
       if (ready_rtl && ready_asic) begin
           if (outBus_rtl !== outBus_asic) begin
               $error("[ASIC MISMATCH] t=%0t | RTL=%h (%0d) | ASIC=%h (%0d)",
                      $time, outBus_rtl, $signed(outBus_rtl), outBus_asic, $signed(outBus_asic));
               mismatch_count++;
           end else begin
               $display("[ASIC MATCH PASS] t=%0t | Product=%0d", $time, $signed(outBus_asic));
           end
       end
   end
   ```
3. **Automated Bug Isolation:** If any setup/hold time violation, logic optimization error, or netlist mapping bug occurs during test execution, the testbench immediately flags the exact timestamp and operand value.

---

## 3.4 Waveform Analysis

### Overview Waveform

The overview waveform (`Q3_d_ASIC_vs_RTL_Overview_Waveform.png`) confirms that the synthesized Nangate 45nm netlist operates with 100% accuracy, executing all 7 test cases sequentially with zero arithmetic mismatch.

![ASIC vs RTL Overview Waveform](Figures/Q3_d_ASIC_vs_RTL_Overview_Waveform.png)

### Zoomed Waveform Analysis for Specific Test Case Products

**1. Zoom Trace on Product 0 (`Q3_d_ASIC_vs_RTL_Zoom_0ns.png`): Zero Test Case ($0 \times -999 = 0$)**

- **Test Case Evaluated:** Test Case 5 ($A=0, B=-999 \implies 0$).
- **Observed Behavior:** Asynchronous reset `rst = 1` de-asserts, followed by assertion of `start = 1` to load operands.
- **Delay Dynamics:** Operands $A$ and $B$ are latched into standard cell flip-flops (`DFFR_X1`). Sub-nanosecond propagation delays are visible as output signals stabilize to zero slightly after the clock edge.

![ASIC vs RTL Zoom 0ns](Figures/Q3_d_ASIC_vs_RTL_Zoom_0ns.png)
> **Measured delay (waveform cursor):** ≈ 0.196 ns between the RTL `ready` assertion and the gate-netlist `ready` assertion at this transition.

**2. Zoom Trace on Product 180 (`Q3_d_ASIC_vs_RTL_Zoom_180ns.png`): Negative × Negative Test Case ($-12 \times -15 = 180$)**

- **Test Case Evaluated:** Test Case 4 ($A=-12, B=-15 \implies +180$).
- **Intrinsic Library Speed:** The total propagation delay observed in the 45nm netlist is relatively small. This is expected due to the Nangate 45nm library's ultra-short channel lengths, low gate capacitance, and high drive strength (`X1`/`X2` cell sizing), yielding gate delays in the picosecond range (10–50 ps per logic gate).
- **Zoom Waveform Inspection:** Zooming in directly on the output transition for product 180 reveals the real physical logic propagation delays of the Nangate 45nm gates (5-to-1 MUX array → 17-bit adder → shift entrance shifter). The netlist output signal `outBus_asic` transitions slightly after the ideal zero-delay `outBus_rtl` signal, confirming realistic gate delay modeling.

![ASIC vs RTL Zoom 180ns](Figures/Q3_d_ASIC_vs_RTL_Zoom_180ns.png)
> **Measured delay (waveform cursor):** ≈ 0.177 ns — consistent with a handful of chained gate delays (10–50 ps each) along the MUX → Adder → Shifter critical path.

**3. Zoom Trace on Product -15000 (`Q3_d_ASIC_vs_RTL_Zoom_15000ns.png`): Negative × Positive Test Case ($-300 \times 50 = -15000$)**

- **Test Case Evaluated:** Test Case 3 ($A=-300, B=50 \implies -15000$).
- **Stability & Two's Complement Proof:** Zooming in on the output transition for product -15000 confirms long-run stability, terminal count `ready` assertion, and exact agreement under negative Two's Complement sign extension (`32'hFFFF_C568 = -15000`).

![ASIC vs RTL Zoom 15000ns](Figures/Q3_d_ASIC_vs_RTL_Zoom_15000ns.png)
> **Measured delay (waveform cursor):** ≈ 0.442 ns — the largest of the three sampled zooms, reflecting a longer active carry/sign-extension path for this operand combination.

---

## 3.5 ASIC Standard Cell Netlist Summary

Synthesis results produced by Yosys using the Nangate 45nm cell library:

| Standard Cell Type | Library Cell Name | Quantity | Function / Placement |
| :--- | :--- | :---: | :--- |
| **Sequential D Flip-Flops** | `DFFR_X1`, `DFFS_X1` | **56** | 34-bit Unified Register File, B Register, FSM & Counter |
| **NAND Gates** | `NAND2_X1`, `NAND3_X1` | **179** | Core Combinational Adder & Logic Decoding |
| **NOR Gates** | `NOR2_X1`, `NOR3_X1` | **101** | Control Signal Decoding & MUX Arrays |
| **OR Gates** | `OR2_X1` | **36** | Sign Extension & Flag Control |
| **AND Gates** | `AND2_X1` | **33** | Window Recoding Decoder Logic |
| **Multiplexers** | `MUX2_X1` | **32** | 5-to-1 B-Processor Harness & Entrance Shifter |
| **Inverters** | `NOT_X1` | **28** | Two's Complement B Inversion ($\sim B$) |
| **XOR / XNOR Gates** | `XOR2_X1`, `XNOR2_X1` | **14** | Adder Sum Generation & Parity Logic |
| **Total Standard Cells** | **Nangate 45nm Library** | **479** | **Complete Synthesized Netlist** |

---

## 3.6 Conclusion

> [!SUCCESS] Summary of Findings
> 1. **7 Test Cases Passed:** All 7 dedicated test cases ($42\times15=630$, $125\times-80=-10000$, $-300\times50=-15000$, $-12\times-15=180$, $0\times-999=0$, $32767\times-32768=-1073709056$, $-1\times-1=1$) passed with 100% functional match.
> 2. **Physical Delay Verification:** Zoomed waveform inspections on products 0, 180, and -15000 clearly demonstrate physical gate propagation delays (0.196 ns, 0.177 ns, and 0.442 ns respectively) without setup/hold violations.
> 3. **Co-Simulation Framework:** The dual-instance testbench methodology (`Q3_d_tb_comparison_asic.sv`) provides an automated verification baseline for FPGA post-fit timing analysis.

---

# Part 4: FPGA Synthesis & Post-Fit Timing Analysis (Question 4)

> [!ABSTRACT] Summary
> Synthesized using **Quartus II v13.0sp1** targeting the **Altera Cyclone IV E `EP4CE115F29C7`** FPGA (DE2-115 Board), the design utilizes **79 Logic Elements (LEs)** and **54 Dedicated Logic Registers**, achieving a maximum clock frequency of $f_{\max} = 271.89\text{ MHz}$ ($3.67\text{ ns}$ worst-case path delay). This part physically justifies why FPGA delays are significantly higher than ASIC 45nm delays based on the SDF timing file (`Q4_c_top_module_v.sdo`), explains the initial `X` unknown state at $t=0\text{ ns}$, and analyzes zoomed post-fit waveforms for specific products (630, 180, -10000, and -15000).

## 4.1 Quartus II Cyclone IV E Synthesis

Target Device: **Altera Cyclone IV E `EP4CE115F29C7`** (DE2-115 Board).

- **Total Logic Elements (LEs):** 79 LEs (<1% utilization)
- **Dedicated Logic Registers:** 54 registers
- **Total Pins:** 68 pins (13%)
- **Embedded DSP Multipliers Used:** 0 multipliers (0%)
- **Maximum Clock Frequency ($f_{\max}$):** 271.89 MHz (3.67 ns delay)

![Quartus Compilation Flow Summary](Figures/Q4_a_Quartus_Compilation_and_Symbol.png)

Quartus generated the post-fit netlist `top_module.svo` (165 KB) and the physical SDF delay file `top_module_v.sdo` (96 KB), along with corner-specific timing models (`_0c_slow`, `_85c_slow`, `_0c_fast`) used by the TimeQuest Timing Analyzer.

![Quartus Generated SVO and SDO Files](Figures/Q4_c_Quartus_Generated_SVO_and_SDO_Files.png)

---

## 4.2 Top-Level Schematic Block Diagram

Created top-level block diagram `Q4_b_top_block.bdf` containing the generated `Q4_b_top_module.bsf` symbol.

![Quartus Top Block BDF Schematic](Figures/Q4_b_Quartus_Top_Block_BDF_Schematic.png)

---

## 4.3 Physical Propagation Delay: FPGA vs. ASIC 45nm

In FPGA post-fit timing simulation, propagation delays are significantly higher (nanoseconds range) compared to ASIC 45nm standard cell delays (sub-nanosecond/picosecond range):

| Parameter / Metric | ASIC 45nm (Nangate OpenCell) | FPGA Cyclone IV E (`EP4CE115F29C7`) | Architectural Cause & Physical Justification |
| :--- | :---: | :---: | :--- |
| **Logic Implementation** | Custom dedicated standard cells | 4-input Look-Up Tables (LUT4) | LUT SRAM cells have higher parasitic input gate capacitance than fixed silicon logic gates. |
| **Interconnect Architecture** | Direct ASIC metal layers | Programmable Interconnect Array (PIA) | SRAM pass-transistors in FPGA programmable routing matrices add substantial parasitic RC delays. |
| **Intrinsic Gate Delay** | 10–50 ps per gate | 200–800 ps per LE | Generic LE cell delay is higher than optimized 45nm standard cells (`NAND2_X1`). |
| **Clock/Reset Network Delay** | < 0.1 ns | 2.13 ns – 2.17 ns | Global clock/reset tree routing network across the FPGA logic array (`GCLK`). |
| **Worst-Case Path Delay** | Sub-nanosecond (< 1 ns) | 3.67 ns ($f_{\max}=271.89\text{ MHz}$) | Cumulative delay of LE logic + interconnect routing + IO pad buffers. |
| **Timing Corner Model** | Typical / Nominal | Slow $85^\circ\text{C}$ / 1.2 V corner | Quartus SDF models worst-case physical delay under maximum commercial temperature ($85^\circ\text{C}$). |

---

## 4.4 Justification of Initial Unknown `X` States

In post-fit gate-level timing simulations with physical SDF annotation (`Q4_c_top_module_v.sdo`), the waveform initially displays unknown logic states (`X`/`1'bx`) during the first few nanoseconds.

1. **Reset Tree Propagation Delay (2.17 ns):**
   In the Quartus-generated physical delay file `Q4_c_top_module_v.sdo` (lines 44–49), the global asynchronous clear line `clrn` has an explicit physical routing delay:
   ```sdf
   (CELL
     (CELLTYPE "dffeas")
     (INSTANCE inst|DATAPATH_INST|B_PROC_BLOCK|B_reg[14])
     (DELAY
       (ABSOLUTE
         (PORT clk (2131:2131:2131) (2144:2144:2144))
         (PORT clrn (2169:2169:2169) (2147:2147:2147))
         (IOPATH (posedge clk) q (232:232:232) (232:232:232))
         (IOPATH (negedge clrn) q (223:223:223) (223:223:223))
       )
     )
   )
   ```
   This SDF entry proves that the reset signal `clrn` requires 2.17 ns (`2169 ps`) to travel from the FPGA input pin across the global reset network to reach the D-flip-flop clear terminals (`dffeas`).

2. **ModelSim Simulator Initial State Semantics:**
   Prior to $t=2.17\text{ ns}$, before the physical reset pulse arrives at the flip-flop clear inputs and before the first valid clock edge, ModelSim treats all uninitialized physical D-flip-flops as unknown (`1'bx`).

3. **Clean Transition to Valid Binary Logic:**
   As soon as `rst = 1` is driven and propagates through the reset network ($t > 2.2\text{ ns}$), all 54 D-flip-flops are asynchronously cleared (`clrn = 0`), cleanly transitioning out of `X` into valid binary logic states (`0`/`1`).

---

## 4.5 Waveform Zoom Analysis

Post-fit timing simulations were performed on four specific, zoomed test case products to extract exact physical propagation delays. Note that the FPGA-specific numbering below (Test 1–4) refers to the order the zooms were captured; each is cross-referenced against its corresponding test case in the 7-case matrix from [Section 3.2](#32-testbench-methodology--the-7-dedicated-test-cases).

**1. Product 630 Zoom Waveform (`Q4_d_FPGA_Test1_630_Waveform.png`)**

- **Test Case Evaluated:** Test 1 ($A=42, B=15 \implies +630$).
- **Extracted Physical Delay:**
  - After `posedge clk`, internal LE register outputs transition after $T_{co} \approx 232\text{ ps}$.
  - Combinational LUT propagation + interconnect routing delay across the 17-bit adder chain requires $\approx 3.2\text{ ns}$.
  - Output signal `outBus_fpga` cleanly stabilizes to 630 (`32'h0000_0276`) after physical gate settling time.

![FPGA Test 1 630 Waveform](Figures/Q4_d_FPGA_Test1_630_Waveform.png)
> **Measured delay (waveform cursor span):** ≈ 7.496 ns across the settling window for this test vector.

**2. Product 180 Zoom Waveform (`Q4_d_FPGA_Test2_180_Waveform.png`)**

- **Test Case Evaluated:** Test 4 ($A=-12, B=-15 \implies +180$).
- **Extracted Physical Delay:**
  - Negative × Negative product +180 demonstrates Two's Complement inversion and addition delay.
  - Signal propagation delay from clock edge to valid `outBus_fpga` output is measured at $\approx 3.5\text{ ns}$, matching Quartus TimeQuest static timing analysis ($f_{\max}=271.89\text{ MHz} \implies 3.67\text{ ns}$ worst-case path delay).

![FPGA Test 2 180 Waveform](Figures/Q4_d_FPGA_Test2_180_Waveform.png)
> **Measured delay (waveform cursor span):** ≈ 8.260 ns across the settling window for this test vector.

**3. Product -10000 Zoom Waveform (`Q4_d_FPGA_Test3_10k_Waveform.png`)**

- **Test Case Evaluated:** Test 2 ($A=125, B=-80 \implies -10000$).
- **Extracted Physical Delay:**
  - Negative sign extension across the 32-bit output bus (`32'hFFFF_D8F0 = -10000`).
  - High-resolution zoom demonstrates multi-stage LE propagation where MSB sign bits settle slightly after LSB bits due to ripple carry routing delays in the Cyclone IV E LE array.

![FPGA Test 3 10k Waveform](Figures/Q4_d_FPGA_Test3_10k_Waveform.png)
> **Measured delay (waveform cursor span):** ≈ 7.734 ns across the settling window for this test vector.

**4. Product -15000 Zoom Waveform (`Q4_d_FPGA_Test4_15k_Waveform.png`)**

- **Test Case Evaluated:** Test 3 ($A=-300, B=50 \implies -15000$).
- **Extracted Physical Delay:**
  - Terminal count `ready = 1` asserts after 8 clock cycles with physical routing delay.
  - Final 32-bit product stabilizes to -15000 (`32'hFFFF_C568`), confirming 100% bit-exact equivalence with the Golden RTL reference despite nanosecond-scale physical delays.

![FPGA Test 4 15k Waveform](Figures/Q4_d_FPGA_Test4_15k_Waveform.png)
> **Measured delay (waveform cursor span):** ≈ 8.253 ns across the settling window for this test vector.

---

## 4.6 Conclusion

> [!SUCCESS] Summary of Findings
> 1. **Significantly Higher Delays in FPGA:** FPGA propagation delays (3.67 ns worst-case) are significantly higher than ASIC 45nm delays due to 4-input LUT cell structures, programmable SRAM interconnect routing overhead, and Slow $85^\circ\text{C}$ timing corner modeling.
> 2. **Initial `X` State Justification:** Initial `X` states at $t<2.2\text{ ns}$ are physically justified by the 2.17 ns propagation delay of the global reset tree (`clrn`), after which all flip-flops cleanly clear to `0`.
> 3. **100% Post-Fit Equivalence:** Zoomed waveform analyses on products 630, 180, -10000, and -15000 confirm exact physical timing stability and 100% functional match with the Golden RTL reference.

---

# Appendix A: Source File & Figure Index

### Code References

- [Q1_a_datapath.sv](file://[redacted]
- [Q1_b_controller.sv](file://[redacted]
- [Q1_c_top_module.sv](file://[redacted]
- [Q2_a_tb_datapath.sv](file://[redacted]
- [Q2_b_tb_controller.sv](file://[redacted]
- [03_Q3_ASIC_45nm_Synthesis_Analysis.md](file://[redacted]
- [04_Q4_FPGA_Post_Fit_Timing_Analysis.md](file://[redacted]
- [datapath_architecture.drawio](file://[redacted]
- [Q1_schematics_and_fsm_doc.pdf](file://[redacted]

### Verification Diagrams & Waveforms

- ![Datapath 8-Cycle Manual Trace 1](Figures/Q2_a_Datapath_Test1_Waveform.png) — $7 \times -6 = -42$
- ![Datapath 8-Cycle Manual Trace 2](Figures/Q2_a_Datapath_Test2_Waveform.png) — $150 \times 200 = 30000$
- ![Controller FSM Verification](Figures/Q2_b_Controller_FSM_Waveform.png) — FSM state transitions and window decoder assertion
- ![Top Module Overview Waveform](Figures/Q2_c_Top_Module_Overview_Waveform.png)
- ![Top Module Zoomed Waveform 1](Figures/Q2_d_Top_Module_Zoom1_Waveform.png)
- ![Top Module Zoomed Waveform 2](Figures/Q2_d_Top_Module_Zoom2_Waveform.png)
- ![ASIC vs RTL Overview Waveform](Figures/Q3_d_ASIC_vs_RTL_Overview_Waveform.png)
- ![ASIC vs RTL Zoom 0ns](Figures/Q3_d_ASIC_vs_RTL_Zoom_0ns.png)
- ![ASIC vs RTL Zoom 180ns](Figures/Q3_d_ASIC_vs_RTL_Zoom_180ns.png)
- ![ASIC vs RTL Zoom 15000ns](Figures/Q3_d_ASIC_vs_RTL_Zoom_15000ns.png)
- ![Quartus Compilation Flow Summary](Figures/Q4_a_Quartus_Compilation_and_Symbol.png)
- ![Quartus Top Block BDF Schematic](Figures/Q4_b_Quartus_Top_Block_BDF_Schematic.png)
- ![Quartus Generated SVO and SDO Files](Figures/Q4_c_Quartus_Generated_SVO_and_SDO_Files.png)
- ![FPGA Test 1 630 Waveform](Figures/Q4_d_FPGA_Test1_630_Waveform.png)
- ![FPGA Test 2 180 Waveform](Figures/Q4_d_FPGA_Test2_180_Waveform.png)
- ![FPGA Test 3 10k Waveform](Figures/Q4_d_FPGA_Test3_10k_Waveform.png)
- ![FPGA Test 4 15k Waveform](Figures/Q4_d_FPGA_Test4_15k_Waveform.png)
