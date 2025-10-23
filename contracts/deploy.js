const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);

  const CertificateManager = await hre.ethers.getContractFactory("CertificateManager");
  const certificateManager = await CertificateManager.deploy();
  await certificateManager.deployed();

  console.log("CertificateManager deployed to:", certificateManager.address);
  console.log("Admin address:", deployer.address);

  if (hre.network.name !== "hardhat") {
    await hre.run("verify:verify", {
      address: certificateManager.address,
      constructorArguments: [],
    });
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});