#!/bin/bash
set -e

if ! command -v co-circom &> /dev/null
then
    echo "Error: co-circom is not installed. Please install it first." >&2
    exit 1
fi

# Define folder prefix
OUTPUT_DIR="./testOutput"
CIRCUIT_DIR="./src/signatureCommitment.circom"
SPLIT_DIR="$OUTPUT_DIR/split_inputs"
MERGED_DIR="$OUTPUT_DIR/merged_inputs"

echo "Splitting and merging input shares..."
mkdir -p "$SPLIT_DIR"
mkdir -p "$MERGED_DIR"

co-circom split-input --circuit "$CIRCUIT_DIR" --input "$OUTPUT_DIR/input0.json" --protocol REP3 --curve BN254 --out-dir "$SPLIT_DIR"
co-circom split-input --circuit "$CIRCUIT_DIR" --input "$OUTPUT_DIR/input1.json" --protocol REP3 --curve BN254 --out-dir "$SPLIT_DIR"

co-circom merge-input-shares --circuit "$CIRCUIT_DIR" --inputs "$SPLIT_DIR/input0.json.0.shared" --inputs "$SPLIT_DIR/input1.json.0.shared" --protocol REP3 --curve BN254 --out "$MERGED_DIR/input.json.0.shared"
co-circom merge-input-shares --circuit "$CIRCUIT_DIR" --inputs "$SPLIT_DIR/input0.json.1.shared" --inputs "$SPLIT_DIR/input1.json.1.shared" --protocol REP3 --curve BN254 --out "$MERGED_DIR/input.json.1.shared"
co-circom merge-input-shares --circuit "$CIRCUIT_DIR" --inputs "$SPLIT_DIR/input0.json.2.shared" --inputs "$SPLIT_DIR/input1.json.2.shared" --protocol REP3 --curve BN254 --out "$MERGED_DIR/input.json.2.shared"

echo "Split and merge operations completed successfully!"

# # split input into shares
# co-circom split-input  --circuit test_vectors/semaphore/circuit.circom --input test_vectors/semaphore/input0.json --protocol REP3 --curve BN254 --out-dir test_vectors/semaphore --config test_vectors/semaphore/config.toml 
# co-circom split-input  --circuit test_vectors/semaphore/circuit.circom --input test_vectors/semaphore/input1.json --protocol REP3 --curve BN254 --out-dir test_vectors/semaphore --config test_vectors/semaphore/config.toml 

# co-circom merge-input-shares --circuit test_vectors/semaphore/circuit.circom --inputs test_vectors/semaphore/input0.json.0.shared --inputs test_vectors/semaphore/input1.json.0.shared --protocol REP3 --curve BN254 --out test_vectors/semaphore/input.json.0.shared --config test_vectors/semaphore/config.toml
# co-circom merge-input-shares --circuit test_vectors/semaphore/circuit.circom --inputs test_vectors/semaphore/input0.json.1.shared --inputs test_vectors/semaphore/input1.json.1.shared --protocol REP3 --curve BN254 --out test_vectors/semaphore/input.json.1.shared --config test_vectors/semaphore/config.toml
# co-circom merge-input-shares --circuit test_vectors/semaphore/circuit.circom --inputs test_vectors/semaphore/input0.json.2.shared --inputs test_vectors/semaphore/input1.json.2.shared --protocol REP3 --curve BN254 --out test_vectors/semaphore/input.json.2.shared --config test_vectors/semaphore/config.toml

# co-circom generate-witness -O2 --input test_vectors/semaphore/input.json.0.shared --circuit test_vectors/semaphore/circuit.circom --protocol REP3 --curve BN254 --config ../configs/party1.toml --out test_vectors/semaphore/witness.wtns.0.shared &
# co-circom generate-witness -O2 --input test_vectors/semaphore/input.json.1.shared --circuit test_vectors/semaphore/circuit.circom --protocol REP3 --curve BN254 --config ../configs/party2.toml --out test_vectors/semaphore/witness.wtns.1.shared &
# co-circom generate-witness -O2 --input test_vectors/semaphore/input.json.2.shared --circuit test_vectors/semaphore/circuit.circom --protocol REP3 --curve BN254 --config ../configs/party3.toml --out test_vectors/semaphore/witness.wtns.2.shared

# co-circom generate-proof groth16 --witness test_vectors/semaphore/witness.wtns.0.shared --zkey test_vectors/semaphore/semaphore.zkey --protocol REP3 --curve BN254 --config ../configs/party1.toml --out proof.0.json --public-input public_input.jco-circom -- generate-proof groth16 --witness test_vectors/semaphore/witness.wtns.1.shared --zkey test_vectors/semaphore/semaphore.zkey --protocol REP3 --curve BN254 --config ../configs/party2.toml --out proof.1.jco-circom -- generate-proof groth16 --witness test_vectors/semaphore/witness.wtns.2.shared --zkey test_vectors/semaphore/semaphore.zkey --protocol REP3 --curve BN254 --config ../configs/party3.toml --out proof.2co-circom -- verify groth16 --proof proof.0.json --vk test_vectors/semaphore/verification_key.json --public-input public_input.js