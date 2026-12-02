# Repository Metadata

* **Repository Name:** `mixed-signal-sigma-delta-pwm-virtuoso`
* **Alternative Name:** `14bit-hrpwm-sigma-delta-mixed-signal`
* **GitHub Short Description (About):** `14-bit effective Mixed-Signal High-Resolution PWM Engine using an 8-bit coarse counter + 1st-order Sigma-Delta dither, non-overlapping dead-time control, and custom Cadence Virtuoso analog driver layout.`
* **Topics / Tags:** `verilog` `systemverilog` `cadence-virtuoso` `mixed-signal` `analog-layout` `sigma-delta` `pwm` `vlsi` `asic-design` `sva`

---

# 14-Bit Mixed-Signal High-Resolution PWM Engine with $\Sigma\Delta$ Dither

A mixed-signal high-resolution Pulse-Width Modulation (HRPWM) architecture achieving **14-bit effective duty-cycle resolution** at a **$390\text{ kHz}$ PWM frame rate** without requiring a multi-gigahertz system clock. 

By pairing an **8-bit coarse counter** ($\approx 99.84\text{ MHz}$) with a **1st-order digital $\Sigma\Delta$ modulator** operating on the 6 fractional LSBs, this design achieves a **$64\times$ reduction in internal clock demand** compared to a conventional $6.39\text{ GHz}$ native 14-bit counter, while pushing quantization noise out of the baseband at **$+20\text{ dB/decade}$**. The digital RTL core is integrated with a custom transistor-level analog gate-driver and level-shifting stage in **Cadence Virtuoso** for full mixed-signal co-simulation and physical layout signoff.

---

## Key Architectural Highlights

* **Hybrid Resolution Architecture:** Splits the 14-bit duty-cycle command `D[13:0]` into 8 integer MSBs (`D[13:6]`) and 6 fractional LSBs (`D[5:0]`), reducing switching power and timing closure pressure.
* **1st-Order $\Sigma\Delta$ Noise Shaping:** Modulates the LSB of the 8-bit PWM comparator every PWM cycle ($390\text{ kHz}$), shifting low-frequency quantization spurs to higher frequencies for clean analog demodulation.
* **Parameterized Dead-Time & Shoot-Through Protection:** Generates complementary non-overlapping outputs (`PWM_H`, `PWM_L`) with programmable Rising-Edge Delay (RED) and Falling-Edge Delay (FED), verified via **SystemVerilog Assertions (SVA)** to guarantee zero shoot-through across $50\text{ ns}$ margins.
* **Custom Analog Driver & Physical Isolation (Cadence Virtuoso):**
  * Cross-coupled differential level shifters translating core logic levels ($V_{DD,\text{core}}$) to power-stage drive levels ($V_{DD,\text{drv}}$).
  * Tapered CMOS inverter buffer chains sized for sharp switching edges and minimal propagation skew.
  * Physical layout featuring double guard rings (`P+`/`N+`) for substrate noise isolation, matched `PWM_H`/`PWM_L` routing to preserve dead-time symmetry, and wide top-metal rails for electromigration reliability.

---

## System Block Diagram

```text
                       +---------------------------------------+
                       |       Digital RTL Core (SV / SVA)     |
                       |                                       |
  D[5:0] (Fractional) ---> [ 1st-Order Sigma-Delta Modulator ] |
                       |                  | (1-bit dither)     |
                       |                  v                    |
  D[13:6] (Coarse) ------> [ 8-Bit Coarse Counter & Comp ]     |
  CLK (~99.84 MHz) ------>                |                    |
                       |                  v                    |
                       |   [ Dead-Time Gen (RED / FED) ]       |
                       +--------|-------------------|----------+
                                | PWM_H             | PWM_L
  ==============================|===================|===================
  Mixed-Signal Boundary (Cadence AMS Designer / Connect Rules)
  ==============================|===================|===================
                                v                   v
                       +---------------------------------------+
                       |   Custom Analog Stage (Virtuoso)      |
                       |                                       |
                       |   [ Cross-Coupled Level Shifters ]    |
                       |                  |                    |
                       |                  v                    |
                       |   [ Tapered CMOS Gate Drivers ]       |
                       |                  |                    |
                       |                  v                    |
                       |   [ Output Stage & LPF Demodulator ]  |
                       +---------------------------------------+
```

---

## Repository Structure

```text
├── rtl/
│   ├── sigma_delta_1st.sv       # 1st-order 6-bit fractional error-feedback modulator
│   ├── pwm_coarse_core.sv       # 8-bit high-speed counter and comparator
│   ├── deadtime_gen.sv          # Parameterized RED/FED non-overlapping pulse generator
│   └── pwm_sd_top.sv            # Top-level synthesizable digital PWM engine
├── tb/
│   ├── pwm_sva_props.sv         # SystemVerilog Assertions for 50 ns dead-time & shoot-through
│   └── tb_pwm_sd_top.sv         # Self-checking RTL testbench
├── model/
│   ├── sd_pwm_golden.py         # Bit-accurate Python model & FFT noise-shaping analyzer
│   └── requirements.txt         # NumPy, SciPy, Matplotlib
├── virtuoso/
│   ├── schematics/              # Level shifter, tapered driver, and top AMS testbench docs
│   ├── layout/                  # Guard-ring floorplan, matched routing notes, DRC/LVS logs
│   └── ams_setup/               # Cadence AMS Designer connect-rule & simulation setup notes
└── docs/
    └── waveforms/               # Transient dead-time, shoot-through, and ViVA DFT plots
```

---

## Verification & Simulation Flow

### 1. Bit-Accurate Python Golden Model & Spectral Analysis
Run the Python reference model to generate golden stimulus vectors and verify the $+20\text{ dB/decade}$ first-order noise-shaping slope:
```bash
cd model
pip install -r requirements.txt
python sd_pwm_golden.py
```

### 2. Digital RTL & SVA Verification
Simulate the SystemVerilog design and formally verify zero shoot-through violations across $50\text{ ns}$ dead-time margins:
```bash
iverilog -g2012 -o sim_pwm rtl/*.sv tb/tb_pwm_sd_top.sv
vvp sim_pwm
```

### 3. Mixed-Signal Co-Simulation & Physical Layout (Cadence Virtuoso)
1. **RTL Import:** Import `pwm_sd_top.sv` into Virtuoso Library Manager via `ihdl` to generate the `functional` and `symbol` views.
2. **AMS Co-Simulation:** Configure **ADE Explorer** with the **`ams` simulator** and PDK-matched **Connect Rules (`vsup`)** to co-simulate the digital RTL core alongside transistor-level level shifters and gate drivers.
3. **Post-Layout Signoff:** Run **DRC**, **LVS**, and **Parasitic Extraction (PEX)** on the analog driver layout to verify that routing parasitics do not degrade the $50\text{ ns}$ non-overlapping margin.

---

## Target Performance Specifications

| Parameter | Target / Achieved | Verification Method |
| :--- | :--- | :--- |
| **Effective Resolution** | $14\text{ bits}$ ($16,384$ steps) | Python FFT & ViVA DFT |
| **PWM Carrier Frequency** | $390\text{ kHz}$ | RTL & AMS Transient |
| **System Clock Frequency** | $99.84\text{ MHz}$ ($64\times$ reduction) | SVA & Timing Analysis |
| **Noise-Shaping Slope** | $+20\text{ dB/decade}$ (1st-Order) | Python & Spectre/AMS DFT |
| **Dead-Time Margin (RED/FED)** | $\ge 50\text{ ns}$ ($0$ shoot-through) | SVA & Post-Layout PEX |

---

## Author
**Vishal Kamath** — B.Tech in Electronics Engineering (VLSI Design and Technology), VIT Chennai  
[LinkedIn](https://linkedin.com/in/vishal-kamath) • [GitHub](https://github.com/VishKamath)