// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;
/**
 * Design and implement a lossless bidding smart contract for an
 *     ERC20 token. In this auction, participants place bids in tokens.
 *     If a bidder is outbid, they automatically receive back their original
 *     bid plus a 10% bonus taken from the new higher bidder’s bid.
 *     The process continues until the auction ends, at which point the
 *     highest bidder wins the item. Ensure the contract is fully tested with Foundry.
 */
import "../src/LosslessBidding.sol";
import {Test} from "forge-std/Test.sol";
import {TestToken} from "./mocks/TestToken.sol";
import {console} from "forge-std/console.sol";

contract LosslessBiddingTest is Test {
    LosslessBidding public losslessBidding;
    TestToken public token;
    address public auctionOwner = makeAddr("auctionOwner");
    address public bidderOne = makeAddr("bidderOne");
    address public bidderTwo = makeAddr("bidderTwo");
    address public bidderThree = makeAddr("bidderThree");

    uint256 public auctionDuration = 100; // 100 seconds
    uint256 public auctionStartTime = block.timestamp + 100;
    uint256 public auctionEndTime = block.timestamp + 200;
    uint256 public bonusPercentage = 10;

    uint256 biddersMintAmount = 1000;

    function setUp() public {
    vm.warp(1_000_000); // set consistent start time
    token = new TestToken(1_000_000);
    vm.prank(auctionOwner);
    losslessBidding = new LosslessBidding(
        auctionDuration, auctionStartTime, auctionEndTime, bonusPercentage, address(token)
    );
    
    // Mint tokens to bidders and approve auction contract
    vm.startPrank(bidderOne);
    token.mint(bidderOne, biddersMintAmount);
    token.approve(address(losslessBidding), biddersMintAmount);
    vm.stopPrank();

    vm.startPrank(bidderTwo);
    token.mint(bidderTwo, biddersMintAmount);
    token.approve(address(losslessBidding), biddersMintAmount);
    vm.stopPrank();

    vm.startPrank(bidderThree);
    token.mint(bidderThree, biddersMintAmount);
    token.approve(address(losslessBidding), biddersMintAmount);
    vm.stopPrank();
}

function test_deploy() public view {
    assertEq(losslessBidding.auctionDuration(), auctionDuration);
    assertEq(losslessBidding.auctionStartTime(), auctionStartTime);
    assertEq(losslessBidding.auctionEndTime(), auctionEndTime);
    assertEq(losslessBidding.auctionStartPrice(), 0);
    assertEq(losslessBidding.auctionEndPrice(), 0);
    assertEq(losslessBidding.bonusPercentage(), bonusPercentage);
    assertEq(losslessBidding.auctionOwner(), auctionOwner);
    assertEq(address(losslessBidding).balance, 0);
}

function test_placeBid() public {
    vm.warp(auctionStartTime);

    vm.prank(bidderOne);
    vm.expectEmit(true, true, true, true);
    uint256 bidderOneAmount = 100;
    emit LosslessBidding.BidPlaced(bidderOne, bidderOneAmount);
    losslessBidding.placeBid(bidderOneAmount);

    assertEq(losslessBidding.highestBid(), bidderOneAmount);
    assertEq(losslessBidding.highestBidder(), bidderOne);
    assertEq(losslessBidding.bids(bidderOne), bidderOneAmount);
    assertEq(token.balanceOf(bidderOne), biddersMintAmount - bidderOneAmount); // 100 tokens spent
    assertEq(token.balanceOf(address(losslessBidding)), bidderOneAmount);

    vm.prank(bidderTwo);
    vm.expectEmit(true, true, true, true);
    // Calculate bonus
    uint256 bidderTwoAmount = 200;
    uint256 bidderOneBonus = (bidderOneAmount * bonusPercentage) / 100;
    uint256 totalPlusRefundOne = bidderOneBonus + biddersMintAmount;
    uint256 bidderOneRefund = bidderOneBonus + bidderOneAmount;

    emit LosslessBidding.BidPlaced(bidderTwo, bidderTwoAmount);
    emit LosslessBidding.BidOutbid(bidderOne, bidderOneRefund);
    losslessBidding.placeBid(bidderTwoAmount);

    assertEq(losslessBidding.highestBid(), bidderTwoAmount);
    assertEq(losslessBidding.highestBidder(), bidderTwo);
    assertEq(losslessBidding.bids(bidderTwo), bidderTwoAmount);
    assertEq(token.balanceOf(bidderTwo), biddersMintAmount - bidderTwoAmount);
    uint256 balanceOfContractTokenAfterRefundOne = bidderOneAmount + bidderTwoAmount - bidderOneRefund;
    assertEq(token.balanceOf(address(losslessBidding)), balanceOfContractTokenAfterRefundOne); // 100 + 200 tokens in contract

    assertEq(losslessBidding.bidsRefundsPlusBonus(bidderOne), bidderOneRefund);
    assertEq(losslessBidding.bids(bidderOne), 0);

    assertEq(token.balanceOf(bidderOne), totalPlusRefundOne);

    vm.prank(bidderThree);
    vm.expectEmit(true, true, true, true);
    // Calculate bonus for the third bid
    uint256 bidderThreeAmount = 300;
    uint256 bidderTwoBonus = (bidderTwoAmount * bonusPercentage) / 100;
    uint256 totalPlusRefundTwo = bidderTwoBonus + biddersMintAmount;
    uint256 bidderTwoRefund = bidderTwoBonus + bidderTwoAmount;
    emit LosslessBidding.BidPlaced(bidderThree, bidderThreeAmount);
    emit LosslessBidding.BidOutbid(bidderTwo, bidderTwoRefund);
    losslessBidding.placeBid(bidderThreeAmount);

    assertEq(losslessBidding.highestBid(), bidderThreeAmount);
    assertEq(losslessBidding.highestBidder(), bidderThree);
    assertEq(losslessBidding.bids(bidderThree), bidderThreeAmount);
    assertEq(token.balanceOf(bidderThree), biddersMintAmount - bidderThreeAmount); // 300 tokens spent
    uint256 balanceOfContractTokenAfterRefundTwo = balanceOfContractTokenAfterRefundOne + bidderThreeAmount - bidderTwoRefund;
    assertEq(token.balanceOf(address(losslessBidding)), balanceOfContractTokenAfterRefundTwo); // 100 + 200 + 300 tokens in contract

    assertEq(losslessBidding.bidsRefundsPlusBonus(bidderTwo), bidderTwoRefund);
    assertEq(losslessBidding.bids(bidderTwo), 0);

    assertEq(token.balanceOf(bidderTwo), totalPlusRefundTwo);
}

}