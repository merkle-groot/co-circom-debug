#!/bin/bash
set -e

if ! command -v co-circom &> /dev/null
then
    echo "Error: co-circom is not installed. Please install it first." >&2
    exit 1
fi

# Define folder prefix
OUTPUT_DIR="./testOutput"
PROOF_DIR="$OUTPUT_DIR/proof"
PTAU_DIR="$OUTPUT_DIR/ptau"
PUBLIC_INPUT_DIR="$OUTPUT_DIR/public_inputs"

echo "Starting multi-party proof verification..."
mkdir -p "$PUBLIC_INPUT_DIR"



echo "Verifying proof for party 0..."
if co-circom verify groth16 --proof "$PROOF_DIR/proof.0.json" --vk "$OUTPUT_DIR/verification_key.json" --public-input "$OUTPUT_DIR/public_input.json" --curve BN254; then
    PARTY0_EXIT=0
    echo "Party 0 verification successful"
else
    PARTY0_EXIT=$?
    echo "Party 0 verification failed with exit code: $PARTY0_EXIT"
fi

echo "Verifying proof for party 1..."
if co-circom verify groth16 --proof "$PROOF_DIR/proof.1.json" --vk "$OUTPUT_DIR/verification_key.json" --public-input "$OUTPUT_DIR/public_input.json" --curve BN254; then
    PARTY1_EXIT=0
    echo "Party 1 verification successful"
else
    PARTY1_EXIT=$?
    echo "Party 1 verification failed with exit code: $PARTY1_EXIT"
fi

echo "Verifying proof for party 2..."
if co-circom verify groth16 --proof "$PROOF_DIR/proof.2.json" --vk "$OUTPUT_DIR/verification_key.json" --public-input "$OUTPUT_DIR/public_input.json" --curve BN254; then
    PARTY2_EXIT=0
    echo "Party 2 verification successful"
else
    PARTY2_EXIT=$?
    echo "Party 2 verification failed with exit code: $PARTY2_EXIT"
fi

echo "All verifications completed!"
echo "Party 0 exit code: $PARTY0_EXIT"
echo "Party 1 exit code: $PARTY1_EXIT"
echo "Party 2 exit code: $PARTY2_EXIT"

# Check if all parties succeeded
if [ $PARTY0_EXIT -eq 0 ] && [ $PARTY1_EXIT -eq 0 ] && [ $PARTY2_EXIT -eq 0 ]; then
    echo "✅ Multi-party proof verification successful!"
else
    echo "❌ One or more parties failed!" >&2
    exit 1
fi

