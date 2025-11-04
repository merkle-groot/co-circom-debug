# Co-Circom Practice

A practical implementation of multi-party computation (MPC) using co-circom for zero-knowledge proof generation.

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

### Quick Start
Run the complete test suite with:
```bash
npm test
```

### Unit Tests
Run the unit tests for the signature commitment circuit:
```bash
npm run test:unit
```

### Manual Execution
You can also run the test directly:
```bash
node tests/cocircom.js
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

## Troubleshooting

If you encounter certificate or path-related errors, ensure:
1. All certificate files exist in `tests/data/`
2. All TOML configuration files exist in `tests/configs/`
3. The test is run from the project root directory

The test includes verification of all certificate and key paths during execution.