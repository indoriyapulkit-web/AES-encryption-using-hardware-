# AES-128 Hardware Encryption Core

A hardware implementation of the Advanced Encryption Standard (AES-128) using Verilog HDL, featuring a fully pipelined architecture and a resource-optimized three-round folded pipeline.

The project explores the trade-off between hardware utilization, encryption throughput, latency, and round-unit reuse in FPGA-based cryptographic systems.

## Features

- 128-bit plaintext and encryption key
- AES-128 encryption with all 10 standard encryption rounds
- Hardware-based key expansion
- Modular and synthesizable Verilog RTL
- Fully pipelined encryption architecture
- Three-round folded pipeline with feedback-based hardware reuse
- Input and output valid signal control
- Input-ready handshake for the folded architecture
- Automated self-checking testbenches
- Verification using standard AES test vectors
- FPGA area and performance comparison

## AES Encryption Algorithm

The AES-128 encryption process consists of:

1. Initial AddRoundKey operation
2. Nine intermediate encryption rounds
3. One final encryption round

Each intermediate round performs:

- SubBytes
- ShiftRows
- MixColumns
- AddRoundKey

The final round excludes the MixColumns operation.

## Hardware Architectures

### 1. Fully Pipelined Architecture

The fully pipelined architecture uses nine dedicated intermediate round modules, along with the initial and final round modules.

```mermaid
flowchart LR
    P[Plaintext] --> R0[Round 0]
    R0 --> R1[Round 1]
    R1 --> R2[Round 2]
    R2 --> R3[Round 3]
    R3 --> R4[Round 4]
    R4 --> R5[Round 5]
    R5 --> R6[Round 6]
    R6 --> R7[Round 7]
    R7 --> R8[Round 8]
    R8 --> R9[Round 9]
    R9 --> R10[Round 10]
    R10 --> C[Ciphertext]
```

- 11 registered encryption stages
- Accepts one plaintext per clock cycle
- Produces one ciphertext per clock cycle after pipeline filling
- Maximum throughput at the cost of higher hardware utilization

### 2. Three-Round Folded Pipeline

This architecture reuses three physical intermediate round modules to execute all nine intermediate AES rounds.

```mermaid
flowchart LR
    P[Plaintext] --> R0[Round 0]
    R0 --> MUX[Input MUX]
    MUX --> R1[Round Unit 1]
    R1 --> R2[Round Unit 2]
    R2 --> R3[Round Unit 3]
    R3 -->|Feedback| MUX
    R3 -->|Final Pass| R10[Round 10]
    R10 --> C[Ciphertext]
```

The round modules execute different AES rounds depending on the pipeline pass.

| Physical Round Unit | Pass 1 | Pass 2 | Pass 3 |
|---|---|---|---|
| Unit 1 | Round 1 | Round 4 | Round 7 |
| Unit 2 | Round 2 | Round 5 | Round 8 |
| Unit 3 | Round 3 | Round 6 | Round 9 |

A modulo-9 counter controls round-key selection, feedback routing, input acceptance, and final-round activation.

This architecture reduces hardware requirements while maintaining concurrent processing of multiple plaintext blocks.

## Architecture Comparison

| Parameter | Fully Pipelined | Three-Round Folded |
|---|---:|---:|
| Intermediate Round Modules | 9 | 3 |
| Total Encryption Modules | 11 | 5 |
| Intermediate Round S-Boxes | 144 | 48 |
| Total S-Box Instances | 200 | 104 |
| Intermediate Round Data Registers | 1152 bits | 384 bits |
| Average Clocks per Block | 1 | 3 |
| Throughput | 1 block/cycle | 1/3 block/cycle |
| Acceptance-to-Output Latency | 10 clock periods | 10 clock periods |
| Throughput at 100 MHz | 12.8 Gbps | 4.267 Gbps |
| Intermediate Round Hardware Reduction | 0% | 66.67% |
| Total S-Box Count Reduction | 0% | 48% |

The above figures represent theoretical architectural estimates. Actual FPGA LUT utilization, maximum operating frequency, and power consumption depend on synthesis and implementation results.

## Project Structure

| File | Description |
|---|---|
| `AES_encryption.v` | Fully pipelined AES-128 encryption core |
| `AES_encryption_3round.v` | Resource-optimized three-round folded encryption core |
| `AES_key_expansion.v` | AES-128 round-key expansion |
| `AES_key_g.v` | Round-key generation module |
| `AES_key_sbox.v` | AES substitution lookup table |
| `AES_round0.v` | Initial AddRoundKey operation |
| `AES_round.v` | Intermediate AES round processing |
| `AES_round10.v` | Final AES encryption round |
| `AES_encryption_tb.v` | Self-checking testbench for fully pipelined AES |
| `AES_encryption_3round_tb.v` | Self-checking testbench for folded AES |

## Module Interface

| Signal | Direction | Width | Description |
|---|---|---:|---|
| `clk` | Input | 1 | System clock |
| `rst` | Input | 1 | Active-high reset |
| `key_load` | Input | 1 | Initiates key expansion |
| `key` | Input | 128 | AES encryption key |
| `txt` | Input | 128 | Input plaintext |
| `in_valid` | Input | 1 | Indicates valid plaintext |
| `in_ready` | Output | 1 | Indicates readiness to accept plaintext |
| `cypher_txt` | Output | 128 | Encrypted ciphertext |
| `out_valid` | Output | 1 | Indicates valid ciphertext |

The `in_ready` signal is specific to the three-round folded architecture.

## Functional Verification

Self-checking testbenches compare the hardware-generated ciphertext against independently verified AES-128 reference ciphertexts.

The verification includes:

- Standard AES known-answer test vectors
- All-zero and all-one plaintexts and keys
- Alternating bit patterns
- Multiple encryption keys
- Continuous plaintext inputs
- Pipeline feedback operation
- Gaps between valid inputs
- Output ordering and latency verification

Each test case automatically reports PASS or FAIL, followed by a consolidated test summary.

### Example Test Vector

```text
Key:
000102030405060708090a0b0c0d0e0f

Plaintext:
00112233445566778899aabbccddeeff

Expected Ciphertext:
69c4e0d86a7b0430d8cdb78070b4c55a
```

## Simulation Instructions

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Add all Verilog design source files.
4. Add the corresponding testbench as a simulation source.
5. Set the required testbench as the simulation top.
6. Run Behavioral Simulation.
7. Select Run All to execute the complete test suite.
8. Check the simulation console for individual test results and the final summary.

## Performance Evaluation

The architectures can be evaluated using the following hardware metrics:

- LUT utilization
- Flip-flop utilization
- Maximum operating frequency
- Encryption throughput
- Encryption latency
- Throughput per LUT
- Area-time product
- Power consumption
- Energy per encrypted bit

The objective is to identify an architecture that provides a suitable balance between hardware cost and encryption performance.

## Tools and Technologies

- Verilog HDL
- Xilinx Vivado
- FPGA-based digital design
- RTL simulation
- Hardware pipelining
- AES-128 cryptography

## Future Improvements

- Parameterized number of reusable round modules
- Single-round iterative AES architecture
- Parallel iterative encryption architecture
- Hardware-optimized key expansion
- AES-192 and AES-256 support
- AES decryption support
- Randomized functional verification
- Post-implementation timing and power analysis
- Side-channel attack countermeasures

## Author

**Pulkit Indoriya**  
B.Tech, Electronics and Communication Engineering  
Indian Institute of Technology Guwahati
