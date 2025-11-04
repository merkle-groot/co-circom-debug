pragma circom 2.0.0;
include "../node_modules/circomlib/circuits/eddsaposeidon.circom";
include "../node_modules/circomlib/circuits/poseidon.circom";

template NullifierChecker() {
    signal input nullifier;
    signal input nullifierHash;

    component nullifierHasher = Poseidon(1);
    nullifierHasher.inputs[0] <== nullifier;
    // check if provided hash matches the nullifier hash
    nullifierHash === nullifierHasher.out;
}

template CommitmentChecker() {
    signal input nullifier;
    signal input secret;
    signal input commitment;

    component commitmentHasher = Poseidon(2);
    commitmentHasher.inputs[0] <== nullifier;
    commitmentHasher.inputs[1] <== secret;
    // check if commitment corresponds to this pub key and amount
    commitment === commitmentHasher.out;
}

template erc20TranscationSignature() {
    signal input sender[2];
    signal input receiver[2];
    signal input amount;
    signal input signatureR[2];
    signal input signatureS;
    signal output value;

    signal input nullifierHash;
    signal input commitment;
    signal input nullifier;
    signal input secret;

    component hasher = Poseidon(5);
    hasher.inputs[0] <== sender[0];
    hasher.inputs[1] <== sender[1];
    hasher.inputs[2] <== receiver[0];
    hasher.inputs[3] <== receiver[1];
    hasher.inputs[4] <== amount;

    value <== hasher.out;
    log(hasher.out);

    component signatureVerifier = EdDSAPoseidonVerifier();
    signatureVerifier.enabled <== 1;
    signatureVerifier.Ax <== sender[0];
    signatureVerifier.Ay <== sender[1];
    signatureVerifier.R8x <== signatureR[0];
    signatureVerifier.R8y <== signatureR[1];
    signatureVerifier.S <== signatureS;
    signatureVerifier.M <== hasher.out;

    component commitmentChecker = CommitmentChecker();
    commitmentChecker.nullifier <== nullifier;
    commitmentChecker.secret <== secret;
    commitmentChecker.commitment <== commitment;

    component nullifierChecker = NullifierChecker();
    nullifierChecker.nullifier <== nullifier;
    nullifierChecker.nullifierHash <== nullifierHash;

}   

component main = erc20TranscationSignature();