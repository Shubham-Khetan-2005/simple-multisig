const hre = require("hardhat");
const { ethers } = hre;

async function main() {
  const [owner1, owner2, owner3] = await ethers.getSigners();

  const multisigAddress = "0xa513E6E4b8f2a923D98304ec87F64353C4D5C853";
  const multisig = await ethers.getContractAt(
    "SimpleMultisig",
    multisigAddress
  );

  // 0️⃣ Fund multisig first
  await owner1.sendTransaction({
    to: multisig.address,
    value: ethers.utils.parseEther("0.05"),
  });

  // 1️⃣ Submit transaction
  const tx = await multisig
    .connect(owner1)
    .submitTransaction(owner3.address, ethers.utils.parseEther("0.01"), "0x");

  const txReceipt = await tx.wait();
  const submitEvent = txReceipt.events.find(
    (e) => e.event === "SubmitTransaction"
  );
  if (!submitEvent) throw new Error("SubmitTransaction event not found!");
  const txId = submitEvent.args.txId;
  console.log("Submitted transaction ID:", txId.toString());

  // 2️⃣ Approvals
  await multisig.connect(owner2).approveTransaction(txId);
  await multisig.connect(owner1).approveTransaction(txId);

  // 3️⃣ Execute
  await multisig.connect(owner1).executeTransaction(txId);
  console.log("Transaction executed successfully!");
}

main().catch(console.error);
