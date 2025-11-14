#!/bin/bash
set -e

if ! { command -v circom &> /dev/null || command -v snarkjs &> /dev/null; }
then
    echo "Error: Neither circom nor snarkjs is installed. Please install at least one of them first." >&2
    exit 1
fi

OUTPUT_DIR="./testOutput"
CIRCUIT="./src/signatureCommitment.circom"
COMPILED_DIR="$OUTPUT_DIR/single_party"
PTAU_DIR="$COMPILED_DIR/ptau"
WITNESS_GEN_DIR="$COMPILED_DIR/signatureCommitment_js"

# files
PTAU_PRE="./src/ptau/powersOfTau28_hez_final_14.ptau"

echo "Compiling signatureCommitment circuit..."
mkdir -p "$COMPILED_DIR"

circom src/signatureCommitment.circom --r1cs --wasm --output "$COMPILED_DIR"
node "$WITNESS_GEN_DIR/generate_witness.js" "$WITNESS_GEN_DIR/signatureCommitment.wasm" "$COMPILED_DIR/input.json" "$COMPILED_DIR/witness.wtns"

echo "Performing trusted setup..."
mkdir -p "$PTAU_DIR"

snarkjs groth16 setup "$COMPILED_DIR/signatureCommitment.r1cs" "$PTAU_PRE" "$PTAU_DIR/signatureCommitment_0000.zkey"
snarkjs zkey contribute "$PTAU_DIR/signatureCommitment_0000.zkey" "$PTAU_DIR/signatureCommitment_0001.zkey" --name="merkle-groot" -v  -e="random numbers 48931 938 1251 06105"
snarkjs zkey beacon "$PTAU_DIR/signatureCommitment_0001.zkey" "$PTAU_DIR/signatureCommitment_final.zkey" 0102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f 10 -n="Final Beacon phase2"
snarkjs zkey export verificationkey "$PTAU_DIR/signatureCommitment_final.zkey" "$COMPILED_DIR/verification_key.json"

echo "Trusted setup completed successfully!"

echo "Generating proof..."
snarkjs groth16 prove "$PTAU_DIR/signatureCommitment_final.zkey" "$COMPILED_DIR/witness.wtns" "$COMPILED_DIR/proof.json" "$COMPILED_DIR/public.json"
echo "Proof generated successfully!"

echo "Verifying the proof..."
snarkjs groth16 verify "$COMPILED_DIR/verification_key.json" "$COMPILED_DIR/public.json" "$COMPILED_DIR/proof.json"
echo "Verified successfully!"
