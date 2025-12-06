import { ethers } from "hardhat";

async function main() {
  const USDC = "0x09Bc4E0D864854c6aFB6eB9A9cdF58aC190D0dF9";

  const IntentVault = await ethers.getContractFactory("IntentVault");
  const vault = await IntentVault.deploy(USDC);
  await vault.waitForDeployment();

  console.log("IntentVault:", await vault.getAddress());
}

main().catch(console.error);
