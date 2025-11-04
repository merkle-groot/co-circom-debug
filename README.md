# Co-Circom Practice

## Prerequisites

- Node.js
- Rust (for co-circom)
- co-circom CLI tool

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd co-circom-practice
```

2. Install dependencies:
```bash
npm install
```

3. Ensure co-circom is installed and available in your PATH

## Running Tests

### Unit Tests
Runs the circuit test using circom-tester lib
```bash
npm run test:unit
```

### Quick Start
Run the co-circom test with bash scripts
```bash
npm test
```

## Test Overview

The test performs the following steps:

1. **Circuit Compilation** - Compiles the signature commitment circuit
2. **Input Generation** - Creates test inputs for parties Alice and Bob
3. **Input Splitting** - Splits inputs into shares using MPC
4. **Witness Generation** - Each party generates their witness share
5. **Trusted Setup** - Performs the trusted setup ceremony
6. **Proof Generation** - Each party generates their proof share

## Configuration

The test uses three-party MPC configuration located in:
- `tests/configs/party0.toml`
- `tests/configs/party1.toml`
- `tests/configs/party2.toml`

Certificate and key files are located in:
- `tests/data/cert0.der`, `cert1.der`, `cert2.der`
- `tests/data/key0.der`, `key1.der`, `key2.der`

## Output

Test artifacts are generated in the `testOutput/` directory:
- `compiledCircuits/` - Compiled circuit files
- `split_inputs/` - Split input shares
- `merged_inputs/` - Merged input shares
- `witness/` - Generated witness files
- `ptau/` - Trusted setup files
- `proof/` - Generated proof files