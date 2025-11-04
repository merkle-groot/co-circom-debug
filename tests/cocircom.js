const fs = require('fs');
const { hash, generateKeypair, sign, toField, verify, convertToPoseidonObject } = require("./testHelpers/eddsaSign");
const compileScript = "tests/scripts/compile.sh";
const inputProcessingScript = "tests/scripts/split-and-merge.sh";
const witnessScript = "tests/scripts/witness-gen.sh";
const trustedSetup = "tests/scripts/trusted-setup.sh";
const proofGen = "tests/scripts/proof.sh";
const runBashScript = require("./runBash.js");

const runTransferMPC = async() => {
    const { privateKeyBytes: privBytesAlice, publicKeyBytes: pubBytesAlice, privateKey: privAlice, publicKey: pubAlice } = await generateKeypair("alice keypair");
    const { privateKeyBytes: privBytesBob, publicKeyBytes: pubBytesBob, privateKey: privBob, publicKey: pubBob } = await generateKeypair("alice key");
    const amount = 10**18;
    const hashedTx = await hash([pubAlice[0], pubAlice[1], pubBob[0], pubBob[1], amount]);
    const signatureAlice = await sign(privBytesAlice, hashedTx.toString());
    const signatureRField = [
        await convertToPoseidonObject(signatureAlice.R8[0]),
        await convertToPoseidonObject(signatureAlice.R8[1])
    ];
    const secret = 1000n;
    const nullifier = 1337n;
    const nullifierHash = await hash([nullifier]);
    const commitment = await hash([nullifier, secret]);


    const input1 = {
        sender: pubAlice,
        receiver: pubBob,
        amount: amount.toString(),
        signatureR: signatureRField,
        signatureS: signatureAlice.S,
    };

    const input2 = {
        nullifier: nullifier,
        secret: secret,
        nullifierHash: nullifierHash,
        commitment: commitment
    };

    // const public_input = {
    //     "root": root,
    //     "senderCommitment0": commitment["commitment"],
    //     "senderNullifierHash0": commitment["nullifierHash"],
    //     "senderCommitment1": changeCommitment,
    //     "receiverCommitment0": sentCommitment,
    // }

    await writeToJson("./testOutput/input0.json", input1);
    await writeToJson("./testOutput/input1.json", input2);
    // await writeToJson("./testOutput/public_input.json", public_input);

    // split the input 1&2 to shares and merge them
    await runBashScript(inputProcessingScript);
    await runBashScript(witnessScript);
    await runBashScript(trustedSetup);
    await runBashScript(proofGen);
}


const writeToJson = async(fileName, content) => {
    const jsonString = JSON.stringify(content, (_, v) => typeof v === 'bigint' ? v.toString() : v, null, 2);

    return new Promise((resolve, reject) => {
        fs.writeFile(fileName, jsonString, (err) => {
        if (err) {
            console.error('Error writing file:', err);
            reject(err);
        } else {
            console.log(`Data successfully written to ${fileName}`);
            resolve();
        }
    });
    });
    
}

(async() => {
    await runBashScript(compileScript);
    await runTransferMPC();
})()