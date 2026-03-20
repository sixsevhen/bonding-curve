const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);
  console.log("Balance:", ethers.formatEther(await ethers.provider.getBalance(deployer.address)), "PAS");

  // Deploy Factory
  const Factory = await ethers.getContractFactory("BondingCurveFactory");
  const factory = await Factory.deploy();
  await factory.waitForDeployment();
  const factoryAddr = await factory.getAddress();
  console.log("BondingCurveFactory deployed to:", factoryAddr);

  // Create a sample token
  const basePrice = ethers.parseEther("0.0001");
  const slope = ethers.parseEther("0.0000001");
  const graduation = ethers.parseEther("100");

  const tx = await factory.createToken(
    "Fair Launch Demo",
    "FAIR",
    basePrice,
    slope,
    graduation
  );
  const receipt = await tx.wait();
  const tokens = await factory.getAllTokens();
  console.log("Sample token (FAIR) deployed to:", tokens[0]);

  console.log("\n--- Deployment Summary ---");
  console.log("Factory:", factoryAddr);
  console.log("Sample Token:", tokens[0]);
  console.log("Network:", (await ethers.provider.getNetwork()).chainId.toString());
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
