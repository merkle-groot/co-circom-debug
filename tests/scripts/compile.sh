#!/bin/bash
set -e

if ! command -v circom &> /dev/null
then
    echo "Error: circom is not installed. Please install it first." >&2
    exit 1
fi

echo "Compiling signatureCommitment circuit..."
mkdir -p "./testOutput/compiledCircuits"

circom src/signatureCommitment.circom --r1cs --output ./testOutput/compiledCircuits --O2
echo "Compilation completed successfully!"
