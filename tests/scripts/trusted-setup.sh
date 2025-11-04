
#!/bin/bash
set -e

if ! command -v snarkjs &> /dev/null
then
    echo "Error: snarkjs is not installed. Please install it first." >&2
    exit 1
fi

# Define folder prefix
OUTPUT_DIR="./testOutput"
CIRCUITS_DIR="$OUTPUT_DIR/compiledCircuits"
PTAU_DIR="$OUTPUT_DIR/ptau"

# files
PTAU_PRE="./src/ptau/powersOfTau28_hez_final_14.ptau"

echo "Performing trusted setup..."
mkdir -p "$PTAU_DIR"

snarkjs groth16 setup "$CIRCUITS_DIR/signatureCommitment.r1cs" "$PTAU_PRE" "$PTAU_DIR/signatureCommitment_0000.zkey"
snarkjs zkey contribute "$PTAU_DIR/signatureCommitment_0000.zkey" "$PTAU_DIR/signatureCommitment_0001.zkey" --name="merkle-groot" -v  -e="random numbers 48931 938 1251 06105"
snarkjs zkey beacon "$PTAU_DIR/signatureCommitment_0001.zkey" "$PTAU_DIR/signatureCommitment_final.zkey" 0102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f 10 -n="Final Beacon phase2"
snarkjs zkey export verificationkey "$PTAU_DIR/signatureCommitment_final.zkey" "$OUTPUT_DIR/verification_key.json"

echo "Trusted setup completed successfully!"
