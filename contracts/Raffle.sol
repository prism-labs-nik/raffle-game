// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title Raffle
 * @dev Simple on-chain raffle: buy tickets, random draw, winner takes 70%
 * 70% to winner | 20% burned | 10% dev
 */

contract Raffle {
    struct Ticket {
        address buyer;
        uint256 timestamp;
    }

    Ticket[] public tickets;
    
    uint256 public ticketPrice = 0.001 ether;
    uint256 public potBalance;
    uint256 public drawBlock;
    bool public raffleActive = true;
    
    address public owner;
    address public devWallet;
    
    uint256 public totalRaffles;
    uint256 public totalTickets;
    uint256 public totalPot;
    
    event TicketPurchased(uint256 indexed ticketId, address indexed buyer);
    event RaffleDraw(uint256 indexed raffleId, address indexed winner, uint256 winAmount);
    event RaffleStarted(uint256 indexed raffleId, uint256 drawBlock);
    event BurntAmount(uint256 amount);

    constructor() {
        owner = msg.sender;
        devWallet = msg.sender;
        _startNewRaffle();
    }

    /**
     * @dev Players buy raffle tickets
     * Minimum: 0.001 ETH (1 ticket)
     * Can buy multiple at once
     */
    function buyTicket() external payable {
        require(raffleActive, "Raffle is not active");
        require(msg.value >= ticketPrice, "Minimum ticket price is 0.001 ETH");
        
        // Allow buying multiple tickets at once
        uint256 numTickets = msg.value / ticketPrice;
        uint256 spent = numTickets * ticketPrice;
        
        // Refund excess
        if (msg.value > spent) {
            (bool success, ) = payable(msg.sender).call{value: msg.value - spent}("");
            require(success, "Refund failed");
        }
        
        // Add tickets
        for (uint256 i = 0; i < numTickets; i++) {
            tickets.push(Ticket({
                buyer: msg.sender,
                timestamp: block.timestamp
            }));
            totalTickets++;
            emit TicketPurchased(tickets.length - 1, msg.sender);
        }
        
        potBalance += spent;
        totalPot += spent;
    }

    /**
     * @dev Draw winner from current raffle
     * Can be called by anyone after draw block
     * Winner: 70% of pot
     * Burn: 20% of pot
     * Dev: 10% of pot
     */
    function draw() external {
        require(raffleActive, "Raffle is not active");
        require(block.number >= drawBlock, "Draw not ready yet");
        require(tickets.length > 0, "No tickets sold");
        
        // Select random winner
        uint256 winningIndex = _getRandomIndex();
        address winner = tickets[winningIndex].buyer;
        
        uint256 pot = potBalance;
        uint256 winAmount = (pot * 70) / 100;
        uint256 burnAmount = (pot * 20) / 100;
        uint256 devAmount = (pot * 10) / 100;
        
        // Reset raffle
        potBalance = 0;
        raffleActive = false;
        
        // Pay winner
        (bool success, ) = payable(winner).call{value: winAmount}("");
        require(success, "Winner payout failed");
        
        // Dev gets their cut
        (bool devSuccess, ) = payable(devWallet).call{value: devAmount}("");
        require(devSuccess, "Dev payout failed");
        
        // Burn amount stays in contract
        emit BurntAmount(burnAmount);
        emit RaffleDraw(totalRaffles, winner, winAmount);
        
        totalRaffles++;
        
        // Start new raffle
        _startNewRaffle();
    }

    /**
     * @dev Start a new raffle round
     * Draw happens 1 day (approx 7200 blocks on Base) later
     */
    function _startNewRaffle() internal {
        raffleActive = true;
        delete tickets;
        drawBlock = block.number + 7200; // ~1 day
        emit RaffleStarted(totalRaffles, drawBlock);
    }

    /**
     * @dev Generate pseudo-random index for winner selection
     */
    function _getRandomIndex() internal view returns (uint256) {
        require(tickets.length > 0, "No tickets");
        
        uint256 randomValue = uint256(keccak256(abi.encodePacked(
            blockhash(block.number - 1),
            block.timestamp,
            block.difficulty,
            tickets.length
        ))) % tickets.length;
        
        return randomValue;
    }

    /**
     * @dev Get current raffle status
     */
    function getStats() external view returns (
        uint256 _ticketsSold,
        uint256 _potBalance,
        uint256 _blocksUntilDraw,
        bool _active,
        uint256 _totalRaffles,
        uint256 _totalTickets,
        uint256 _totalPot
    ) {
        _ticketsSold = tickets.length;
        _potBalance = potBalance;
        _blocksUntilDraw = block.number >= drawBlock ? 0 : drawBlock - block.number;
        _active = raffleActive;
        _totalRaffles = totalRaffles;
        _totalTickets = totalTickets;
        _totalPot = totalPot;
    }

    /**
     * @dev Get ticket details
     */
    function getTicket(uint256 index) external view returns (Ticket memory) {
        require(index < tickets.length, "Ticket not found");
        return tickets[index];
    }

    /**
     * @dev Get ticket count for address
     */
    function getTicketCount(address buyer) external view returns (uint256 count) {
        for (uint256 i = 0; i < tickets.length; i++) {
            if (tickets[i].buyer == buyer) count++;
        }
    }

    /**
     * @dev Update dev wallet (owner only)
     */
    function setDevWallet(address _devWallet) external {
        require(msg.sender == owner, "Only owner");
        devWallet = _devWallet;
    }

    /**
     * @dev Update ticket price (owner only)
     */
    function setTicketPrice(uint256 _price) external {
        require(msg.sender == owner, "Only owner");
        require(_price > 0, "Price must be > 0");
        ticketPrice = _price;
    }

    /**
     * @dev Accept ETH
     */
    receive() external payable {}
}
