const hre = require("hardhat");

async function main() {
  console.log("Deploying Raffle contract...");

  const [signer] = await hre.ethers.getSigners();
  console.log(`Deploying from: ${signer.address}`);

  const Raffle = await hre.ethers.getContractFactory("Raffle", signer);
  const raffle = await Raffle.deploy();

  await raffle.waitForDeployment();

  const address = await raffle.getAddress();
  console.log(`✓ Raffle deployed to: ${address}`);

  // Get network info
  const network = await hre.ethers.provider.getNetwork();
  console.log(`✓ Network: ${network.name} (chainId: ${network.chainId})`);

  // Log initial stats
  const stats = await raffle.getStats();
  console.log(`✓ Initial stats:
    - Tickets sold: ${stats._ticketsSold}
    - Pot balance: ${hre.ethers.formatEther(stats._potBalance)} ETH
    - Blocks until draw: ${stats._blocksUntilDraw}
    - Raffle active: ${stats._active}
    - Total raffles: ${stats._totalRaffles}
    - Total tickets: ${stats._totalTickets}
    - Total pot (all time): ${hre.ethers.formatEther(stats._totalPot)} ETH
  `);

  return address;
}

main()
  .then((address) => {
    console.log("✓ Deployment successful!");
    process.exit(0);
  })
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
