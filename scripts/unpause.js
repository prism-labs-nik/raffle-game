const privateKey = 'a6240d99f5b6fe24e515c75e867232cd7dfafdd5336367e88308beea8c327f80';

async function main() {
  const provider = new ethers.JsonRpcProvider('https://mainnet.base.org');
  const wallet = new ethers.Wallet(privateKey, provider);
  
  const raffleAddr = '0x3E088a0B59CC4BeE9B42Bb1cDeaA0ED81a855633';
  const fomoAddr = '0xD2acb56C0eAE98BCcBaD5db2e5d5A651CfE0Ea38';
  
  const unpauseABI = ['function unpause()'];
  
  console.log('Using wallet:', wallet.address);
  
  try {
    console.log('\n🎟️  Unpausing Raffle...');
    const raffle = new ethers.Contract(raffleAddr, unpauseABI, wallet);
    const tx1 = await raffle.unpause({ gasLimit: 100000 });
    console.log('TX:', tx1.hash);
    await tx1.wait();
    console.log('✅ Raffle unpaused');
    
    console.log('\n👑 Unpausing FOMO Kings...');
    const fomo = new ethers.Contract(fomoAddr, unpauseABI, wallet);
    const tx2 = await fomo.unpause({ gasLimit: 100000 });
    console.log('TX:', tx2.hash);
    await tx2.wait();
    console.log('✅ FOMO Kings unpaused');
    
    console.log('\n🎉 All contracts unpaused!');
  } catch (error) {
    console.error('Error:', error.message);
    process.exit(1);
  }
}

main().catch(console.error);
