/**
 * Design and implement a lossless bidding smart contract for an
 *     ERC20 token. In this auction, participants place bids in tokens.
 *     If a bidder is outbid, they automatically receive back their original
 *     bid plus a 10% bonus taken from the new higher bidder’s bid.
 *     The process continues until the auction ends, at which point the
 *     highest bidder wins the item. Ensure the contract is fully tested with Foundry.
 */
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
contract LosslessBidding is ReentrancyGuard {
    using SafeERC20 for IERC20;
    
    // state variables
    IERC20 public immutable token;

    uint256 public bonusPercentage;
    uint256 public auctionDuration;
    uint256 public auctionStartTime;
    uint256 public auctionEndTime;
    uint256 public auctionStartPrice;  // Tracks the first bid amount
    uint256 public auctionEndPrice;    // Tracks the final winning bid

    address public auctionOwner;
    address public highestBidder;
    uint256 public highestBid;
    bool public auctionEnded;

    mapping(address => uint256) public bidsRefundsPlusBonus;
    mapping(address => uint256) public bids;

    // Events
    event BidPlaced(address indexed bidder, uint256 amount);
    event BidOutbid(address indexed previousBidder, uint256 refundAmount); // Add this event
    event AuctionEnded(address indexed winner, uint256 amount);

    // errors
    error AuctionNotStarted();
    error AuctionAlreadyEnded();
    error BidAmountTooLow(); // You referenced this but didn't declare it
    error InvalidAuctionOwner();
    error AuctionNotEnded();
    error InvalidZeroParameter();
    error InvalidAuctionStartTime();
    error InvalidAuctionStartPrice();
    error InvalidAuctionEndPrice();
    error InvalidBonusPercentage();

    // Modifiers
    modifier onlyAuctionOwner() {
        if (msg.sender != auctionOwner) revert InvalidAuctionOwner();
        _;
    }

    constructor(
        uint256 _auctionDuration,
        uint256 _auctionStartTime,
        uint256 _auctionEndTime,
        uint256 _bonusPercentage,
        address _token
    ) {
        // validations
        _validateAuctionParameters(
            _auctionDuration, _auctionStartTime, _auctionEndTime, 
            _bonusPercentage, _token    
        );
        auctionDuration = _auctionDuration;
        auctionStartTime = _auctionStartTime;
        auctionEndTime = _auctionEndTime;
        bonusPercentage = _bonusPercentage;
        auctionOwner = msg.sender;
        token = IERC20(_token);
        
        // Initialize tracking variables to 0 (will be set when first/last bids happen)
        auctionStartPrice = 0;
        auctionEndPrice = 0;
    }

  function _validateBid(uint256 amount) internal view {
    if (amount == 0) revert BidAmountTooLow();
    if (block.timestamp < auctionStartTime) revert AuctionNotStarted();
    if (block.timestamp > auctionEndTime) revert AuctionAlreadyEnded();
    if (amount <= highestBid) revert BidAmountTooLow(); 
}


    function _validateAuctionParameters(
        uint256 _auctionDuration,
        uint256 _auctionStartTime,
        uint256 _auctionEndTime,
        uint256 _bonusPercentage,
        address _token
    ) internal pure {
        if (_auctionDuration <= 0) revert InvalidZeroParameter();
        if (_auctionStartTime <= 0) revert InvalidZeroParameter();
        if (_auctionEndTime <= 0) revert InvalidZeroParameter();
        if (_bonusPercentage <= 0) revert InvalidZeroParameter();
        if (_auctionStartTime >= _auctionEndTime) revert InvalidAuctionStartTime();
        if (_bonusPercentage > 100) revert InvalidBonusPercentage();
        if (_token == address(0)) revert InvalidZeroParameter();
    }

function placeBid(uint256 amount) external nonReentrant {
    _validateBid(amount);

    // Transfer new bid tokens to contract first
    token.safeTransferFrom(msg.sender, address(this), amount);

    // Set auction start price on first bid
    if (auctionStartPrice == 0) {
        auctionStartPrice = amount;
    }

    if (highestBid != 0 && highestBidder != msg.sender) {
        uint256 bonus = (highestBid * bonusPercentage) / 100;
        uint256 refund = highestBid + bonus;

        if (amount < refund) revert BidAmountTooLow();

        // Refund previous highest bidder immediately
        token.safeTransfer(highestBidder, refund);

        // Track refund + bonus for stats if needed
        bidsRefundsPlusBonus[highestBidder] += refund;

        // Reset previous bidder's bid
        bids[highestBidder] = 0;

        emit BidOutbid(highestBidder, refund);
    }

    // Update highest bidder and bid amount
    highestBidder = msg.sender;
    highestBid = amount;

    bids[msg.sender] += amount;

    emit BidPlaced(msg.sender, amount);
}


    function endAuction() external onlyAuctionOwner {
        if (block.timestamp < auctionEndTime) revert AuctionNotEnded();
        auctionEnded = true;
        
        // Set auction end price to final highest bid
        auctionEndPrice = highestBid;
        
        if (highestBid > 0) {
            token.safeTransfer(auctionOwner, highestBid);
        }
        
        emit AuctionEnded(highestBidder, highestBid);
    }

    function getBid(address bidder) external view returns (uint256) {
        return bids[bidder];
    }
}