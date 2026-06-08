const hre = require("hardhat");
const { ethers } = hre;

async function main() {
  const [deployer, acc1, acc2] = await ethers.getSigners();
  console.log("Deploying contracts with:", deployer.address);

  const owners = [deployer.address, acc1.address, acc2.address];
  const threshold = 2;

  const Factory = await ethers.getContractFactory("SimpleMultisig");
  const multisig = await Factory.deploy(owners, threshold);
  await multisig.deployed();

  console.log("SimpleMultisig deployed to:", multisig.address);
  console.log("Owners:", owners);
  console.log("Threshold:", threshold);
}

main().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});
