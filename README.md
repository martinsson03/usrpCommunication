# usrpCommunication

**An SDR-based user equipment for 6G distributed MIMO research.** This repository holds the MATLAB code for a single-carrier QPSK link between two Ettus USRP B205mini-i radios. The link was later integrated as user equipment into the D-MIMO testbed at Chalmers University of Technology.

It was developed as a bachelor's thesis in Electrical Engineering at Chalmers (2026):

> **Software-Defined Radio Testbed for 6G Research – Experimental Integration of SDR-based User Equipment into a D-MIMO Testbed**
> Sajeel Ahmad, Niclas Collard, Martin Martinsson, Gabriel Mörck, Sammy Rahimi
> Supervisor: Kaan Okumus · Examiner: Erik Ström
> Division of Communications, Antennas, and Optical Networks
>
> 📄 Full report: [`Bachelor_Thesis_Final_Report.pdf`](Bachelor_Thesis_Final_Report.pdf)

---

## Background

In a traditional cellular network each user talks to one base station. In a **distributed MIMO (D-MIMO)** network many antennas spread over an area receive the same user together, which gives more even coverage and better link quality. Chalmers has a D-MIMO testbed with six remote radio heads (RRHs) at **2.35 GHz**. The RRHs share one local oscillator and connect over fiber to a central FPGA.

Until this project, user equipment in that testbed was emulated with expensive lab instruments such as function generators and oscilloscopes. This project replaces them with a low-cost **software-defined radio**: a USRP B205mini-i controlled from MATLAB. The radio needs no external 10 MHz or PPS reference and corrects its own frequency offset in software.

## Highlights

| Result | Value |
|---|---|
| Maximum usable signal bandwidth (99 % OBW, BER < 10⁻³) | **49.51 MHz** at a 61.44 MHz master clock |
| Maximum throughput (QPSK, α = 0.2) | **54.25 Mbit/s** |
| Indoor point-to-point link | **BER 0**, EVM down to **6.25 %** |
| Longest frame tested | 50 000 symbols (~15 ms), BER 0 |
| D-MIMO testbed, 6 RRHs combined with MRC | **BER 0**, EVM **4.64 %** (individual RRHs: 12.6–24.2 %) |

---

## How it works

The system follows a standard transmitter → channel → receiver model. All signal processing runs in MATLAB on the host. The USRPs only convert between baseband IQ samples and RF at 2.35 GHz.

```mermaid
flowchart LR
    subgraph TX["Transmitter (transmitter/tx.m)"]
        A["Random payload bits"] --> B["QPSK mapper<br/>Gray, π/4"]
        P1["Barker-13<br/>BPSK"] --> F
        P2["Zadoff-Chu<br/>N=839, u=129"] --> F
        B --> F["Frame<br/>sync / CFO / payload"]
        F --> G["Upsample ×4 +<br/>RRC pulse shaping"]
        G --> U1["USRP TX<br/>2.35 GHz"]
    end
    U1 -. air / cable .-> U2
    subgraph RX["Receiver (receiver/rx.m)"]
        U2["USRP RX"] --> H["Frame sync<br/>xcorr with Barker"]
        H --> I["RRC matched filter<br/>+ downsample"]
        I --> J["CFO estimation<br/>on Zadoff-Chu"]
        J --> K["Phase correction<br/>on Barker"]
        K --> L["QPSK decision"]
        L --> M["BER / EVM"]
    end
```

### Frame structure

Each transmitted frame has three parts:

```
┌──────────────┬────────────────────────────┬───────────────────────────────┐
│ Sync preamble│ CFO preamble               │ Payload                       │
│ Barker-13    │ Zadoff-Chu, 839 symbols    │ QPSK, DATA.length bits        │
│ (BPSK)       │                            │ (default 30 000 bits)         │
└──────────────┴────────────────────────────┴───────────────────────────────┘
```

* The **sync preamble** is short and has a sharp autocorrelation peak, so the receiver can find where the frame starts.
* The **CFO preamble** is a long known sequence used to measure the carrier frequency offset between the two radios' oscillators.
* The **payload** is pseudo-random bits. The transmitter saves them to `bits.mat`/`symbols.mat` so the receiver can compute BER and EVM against them.

### Transmitter

1. **Data generation:** `getTransmissionData` → `shared/getBits` produces the payload bits.
2. **Modulation:** `symbolMapper` maps bit pairs to Gray-coded QPSK symbols with a π/4 offset (`pskmod`). Preambles use BPSK (`getPreambleSamples`, `getZCsymbols`).
3. **Pulse shaping:** `txFilter` upsamples by `samplesPerSymbol` (4) and convolves with a root-raised-cosine filter (`rcosdesign`, roll-off `FILTER.rolloff`, span 10). This limits bandwidth and keeps intersymbol interference low.
4. **Radio:** `getUSRP("TX", …)` creates a `comm.SDRuTransmitter`. The frame is then sent in a loop so the receiver can pick it up whenever it starts listening.

### Channel

The radios see the signal model from the thesis:

$$ r[n] = x[n]\, e^{\,j\left(2\pi \frac{\Delta f}{f_s} n + \varphi\right)} + w[n] $$

Here Δf/fs is the fractional **CFO**, φ is a constant **phase offset**, and w[n] is **AWGN**. The same model is implemented in software in `tests/channel/` (`frequencyOffset`, `phaseOffset`, `noise`, `timeingOffset`). This makes it possible to develop and test the whole chain without hardware.

### Receiver

`receiver/rx.m` processes one captured buffer at a time:

1. **Capture:** `comm.SDRuReceiver` returns a buffer about 3× the frame length, so at least one full frame is inside it.
2. **Frame synchronization:** `timingRecovery` cross-correlates the buffer with the RRC-filtered Barker preamble. The correlation peak gives the start of the frame.
3. **Matched filtering:** `rxFilter` applies the same RRC filter. Together with the TX filter this gives a raised-cosine response with zero ISI. The filter delay is removed and the signal is downsampled to 1 sample/symbol, then normalized.
4. **CFO estimation and correction:** `cfo_est` multiplies the received Zadoff-Chu sequence by the conjugate of the known one. A CFO shows up as a phase that grows linearly over time, so a straight-line fit (`polyfit`) to the unwrapped phase gives the slope, which is the fractional CFO. The whole frame is then de-rotated by `exp(-j·2π·ε·n)`.
5. **Phase correction:** `phaseRecovery` estimates the remaining constant phase from the Barker preamble as φ̂ = arg(Σ r·p\*) and removes it.
6. **Decision and metrics:** `symbolDecision` demodulates the payload with `pskdemod` (minimum-distance / ML decision). BER and EVM are computed against the saved reference, and a constellation plot is shown.

> **Note:** The thesis describes the generic version of these blocks: a PN sequence for frame sync, and a CFO preamble made of two identical halves, with ε̂ = (1/2πL)·Σ arg(r₂·r₁\*). The code on `main` uses a Barker-13 sync sequence and a Zadoff-Chu sequence with a linear phase fit instead. Both approaches do the same job.

### D-MIMO integration

In the testbed, all six RRHs receive the USRP's frame. Each RRH sees its own channel, ŷᵢ = hᵢ x + w. Each channel gain is estimated by least squares from the known CFO preamble:

$$ \hat h_i = \frac{\sum_k P_t^*[k]\,P_r[k]}{\sum_k |P_t[k]|^2} $$

The six streams are then combined with **maximum ratio combining**, z = Σ ĥᵢ\* rᵢ. The testbed FPGA can only store **76.8 µs** of signal. To fit within that, the frame was cut to a 15-bit PN sequence, a 128-bit CFO preamble and 500 payload symbols, sent at a 61.44 MHz master clock with interpolation factor 1.

---

## Repository layout

```
usrpCommunication/
├── config.m                 # All parameters: data, preambles, USRP, filter, simulation
├── formatConfig.m           # Prints config as a table (for lab notes)
├── transmitter/
│   ├── tx.m                 # Main TX script (hardware)
│   ├── getTransmissionData.m
│   ├── symbolMapper.m       # QPSK mapping
│   ├── txFilter.m           # Upsampling + RRC
│   ├── tx_usrp.m            # Sine-wave test used to verify TX on an oscilloscope
│   └── txt2bits.m, transmitterGui.m   # Early text-transmission experiments
├── receiver/
│   ├── rx.m                 # Main RX script (hardware): sync → MF → CFO → phase → BER/EVM
│   ├── timingRecovery.m     # Frame sync via cross-correlation
│   ├── rxFilter.m           # RRC matched filter
│   ├── cfo_est.m            # Zadoff-Chu CFO estimator
│   ├── phaseRecovery.m      # Preamble-based phase estimate
│   ├── symbolDecision.m     # QPSK demodulation
│   └── …                    # Earlier/alternative blocks (carrierRecovery, sampleReceiver, dataReceiver, rxLoop)
├── shared/
│   ├── getUSRP.m            # Creates and configures SDRuTransmitter / SDRuReceiver
│   ├── getBits.m            # Payload bit generator
│   ├── getPreambleBits.m, getPreambleSamples.m
│   └── getZCsymbols.m       # Zadoff-Chu sequence
├── tests/
│   ├── complete_pipeline_test.m   # Full TX → simulated channel → RX in software
│   ├── channel/             # Simulated AWGN, CFO, phase and timing offsets
│   └── …                    # Unit-style tests and plotting helpers
├── OFDM/                    # Exploratory OFDM transmitter/receiver (Schmidl & Cox, ML CFO)
├── data/                    # Logged measurements and preamble experiments
└── Bachelor_Thesis_Final_Report.pdf
```

---

## Getting started

### Requirements

* MATLAB with the **Communications Toolbox**
* **Communications Toolbox Support Package for USRP Radio** (includes UHD drivers)
* Two **Ettus USRP B205mini-i** (or another B2xx device) with antennas for 2.35 GHz, or a coax cable with an attenuator of about 10 dB or more

### Set up the path

Open `usrpCommunication.prj`, or run this from the repository root:

```matlab
addpath(genpath(pwd))
```

### Run in simulation (no hardware needed)

```matlab
complete_pipeline_test
```

This runs the full chain through the simulated channel and plots the constellation after each stage. Channel impairments are set under `cfg.SIMULATION` in `config.m`.

### Run over the air

1. Plug in both USRPs and find their serial numbers with `findsdru`.
2. Put the serials into `transmitter/tx.m` (`serial = "…"`) and `receiver/rx.m`.
3. Start the transmitter. It writes `bits.mat` and `symbols.mat`, then transmits continuously:
   ```matlab
   cd transmitter; tx
   ```
4. In a second MATLAB instance, start the receiver from the repository root:
   ```matlab
   rx
   ```
   The receiver prints the CFO-corrected BER and EVM and shows the received constellation.

### Configuration

All parameters live in `config.m`. The most important ones:

| Parameter | Default | Meaning |
|---|---|---|
| `USRP.centerFrequency` | 2.35 GHz | Carrier frequency (matches the D-MIMO testbed) |
| `USRP.samplesPerSymbol` | 4 | Oversampling factor N_s |
| `USRP.tx/rx.masterClockRate` | 32 MHz | Up to 61.44 MHz on B205mini |
| `USRP.tx.interpolationFactor` / `rx.decimationFactor` | 2 | Sample rate = master clock / factor |
| `USRP.tx.gain` / `rx.gain` | 47 / 45 dB | Adjust for distance or attenuation |
| `FILTER.rolloff` | 0.4 | RRC roll-off α (trade-off between bandwidth and ISI) |
| `DATA.length` | 30 000 | Payload bits per frame |
| `DATA.preamble.value` | Barker-13 | Sync sequence (Barker 5/7/11/13 are defined) |
| `ZC.N`, `ZC.u` | 839, 129 | Zadoff-Chu length and root |
| `SIMULATION.*` | — | CFO, phase offset, timing offset and SNR for the simulated channel |

---

## Limitations and future work

* Physical layer only, with no channel coding, MAC or adaptive modulation. Half-duplex, QPSK only.
* Measurements were done indoors with line of sight and no multipath equalization.
* Higher-order modulation such as 16-QAM could raise throughput beyond 54 Mbit/s within the same bandwidth.
* The GUIs (`transmitterGui`, `receiverGui`) are early prototypes and not part of the measured system.

## Acknowledgements

Thanks to our supervisor **Kaan Okumus**, technical advisor **Frida Olofsson** and examiner **Erik Ström** at Chalmers University of Technology.
