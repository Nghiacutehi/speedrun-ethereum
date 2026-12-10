// SPDX-License-Identifier: MIT
pragma solidity >=0.8.0 <0.9.0;

import { ORA } from "./OracleToken.sol";
import { StatisticsUtils } from "../utils/StatisticsUtils.sol";

contract StakingOracle {
    using StatisticsUtils for uint256[];

    /////////////////
    /// Errors //////
    /////////////////

    error NodeNotRegistered();
    error InsufficientStake();
    error NodeAlreadyRegistered();
    error NoRewardsAvailable();
    error OnlyPastBucketsAllowed();
    error NodeAlreadySlashed();
    error AlreadyReportedInCurrentBucket();
    error NotDeviated();
    error WaitingPeriodNotOver();
    error InvalidPrice();
    error IndexOutOfBounds();
    error NodeNotAtGivenIndex();
    error TransferFailed();
    error MedianNotRecorded();
    error BucketMedianAlreadyRecorded();
    error NodeDidNotReport();

    //////////////////////
    /// State Variables //
    //////////////////////

    ORA public oracleToken;

    struct OracleNode {
        uint256 stakedAmount;
        uint256 lastReportedBucket;
        uint256 reportCount;
        uint256 claimedReportCount;
        uint256 firstBucket; // block bucket when node registered
        bool active;
    }

    struct BlockBucket {
        mapping(address => bool) slashedOffenses;
        address[] reporters;
        uint256[] prices;
        uint256 medianPrice;
    }

    mapping(address => OracleNode) public nodes;
    mapping(uint256 => BlockBucket) public blockBuckets; // one bucket per 24 blocks
    address[] public nodeAddresses;
    uint256 public latestRecordedBucket;

    uint256 public constant MINIMUM_STAKE = 100 ether;
    uint256 public constant BUCKET_WINDOW = 24; // 24 blocks
    uint256 public constant SLASHER_REWARD_PERCENTAGE = 10;
    uint256 public constant REWARD_PER_REPORT = 1 ether; // ORA Token reward per report
    uint256 public constant INACTIVITY_PENALTY = 1 ether;
    uint256 public constant MISREPORT_PENALTY = 100 ether;
    uint256 public constant MAX_DEVIATION_BPS = 1000; // 10% default threshold
    uint256 public constant WAITING_PERIOD = 2; // 2 buckets after last report before exit allowed

    ////////////////
    /// Events /////
    ////////////////

    event NodeRegistered(address indexed node, uint256 stakedAmount);
    event PriceReported(address indexed node, uint256 price, uint256 bucketNumber);
    event BucketMedianRecorded(uint256 indexed bucketNumber, uint256 medianPrice);
    event NodeSlashed(address indexed node, uint256 amount);
    event NodeRewarded(address indexed node, uint256 amount);
    event StakeAdded(address indexed node, uint256 amount);
    event NodeExited(address indexed node, uint256 amount);

    ///////////////////
    /// Modifiers /////
    ///////////////////

    modifier onlyNode() {
        if (nodes[msg.sender].active == false) revert NodeNotRegistered();
        _;
    }

    ///////////////////
    /// Constructor ///
    ///////////////////

    constructor(address oraTokenAddress) {
        oracleToken = ORA(payable(oraTokenAddress));
    }

    ///////////////////
    /// Functions /////
    ///////////////////

    function registerNode(uint256 amount) public {
        if (nodes[msg.sender].active) revert NodeAlreadyRegistered();
        if (amount < MINIMUM_STAKE) revert InsufficientStake();

        bool ok = oracleToken.transferFrom(msg.sender, address(this), amount);
        if (!ok) revert TransferFailed();

        uint256 currentBucket = getCurrentBucketNumber();
        nodes[msg.sender] = OracleNode({
            stakedAmount: amount,
            lastReportedBucket: 0,
            reportCount: 0,
            claimedReportCount: 0,
            firstBucket: currentBucket,
            active: true
        });
        nodeAddresses.push(msg.sender);

        emit NodeRegistered(msg.sender, amount);
    }

    function reportPrice(uint256 price) public onlyNode {
        if (price == 0) revert InvalidPrice();
        if (getEffectiveStake(msg.sender) < MINIMUM_STAKE) revert InsufficientStake();

        uint256 currentBucket = getCurrentBucketNumber();
        if (nodes[msg.sender].lastReportedBucket == currentBucket) {
            revert AlreadyReportedInCurrentBucket();
        }

        nodes[msg.sender].lastReportedBucket = currentBucket;
        nodes[msg.sender].reportCount++;

        blockBuckets[currentBucket].reporters.push(msg.sender);
        blockBuckets[currentBucket].prices.push(price);

        emit PriceReported(msg.sender, price, currentBucket);
    }

    function claimReward() public {
        OracleNode storage node = nodes[msg.sender];
        uint256 unclaimed = node.reportCount - node.claimedReportCount;
        if (unclaimed == 0) revert NoRewardsAvailable();

        node.claimedReportCount = node.reportCount;
        uint256 reward = unclaimed * REWARD_PER_REPORT;
        oracleToken.mint(msg.sender, reward);

        emit NodeRewarded(msg.sender, reward);
    }

    function addStake(uint256 amount) public onlyNode {
        if (amount == 0) revert InsufficientStake();

        bool ok = oracleToken.transferFrom(msg.sender, address(this), amount);
        if (!ok) revert TransferFailed();

        nodes[msg.sender].stakedAmount += amount;
        emit StakeAdded(msg.sender, amount);
    }

    function recordBucketMedian(uint256 bucketNumber) public {
        if (bucketNumber >= getCurrentBucketNumber()) revert OnlyPastBucketsAllowed();

        BlockBucket storage bucket = blockBuckets[bucketNumber];
        if (bucket.medianPrice != 0) revert BucketMedianAlreadyRecorded();

        uint256 len = bucket.prices.length;
        uint256[] memory pricesCopy = new uint256[](len);
        for (uint256 i = 0; i < len; i++) {
            pricesCopy[i] = bucket.prices[i];
        }
        pricesCopy.sort();
        uint256 median = pricesCopy.getMedian();

        bucket.medianPrice = median;
        if (bucketNumber > latestRecordedBucket) {
            latestRecordedBucket = bucketNumber;
        }

        emit BucketMedianRecorded(bucketNumber, median);
    }

    function slashNode(
        address nodeToSlash,
        uint256 bucketNumber,
        uint256 reportIndex,
        uint256 nodeAddressesIndex
    ) public {
        if (bucketNumber >= getCurrentBucketNumber()) revert OnlyPastBucketsAllowed();

        BlockBucket storage bucket = blockBuckets[bucketNumber];
        if (bucket.medianPrice == 0) revert MedianNotRecorded();
        if (bucket.slashedOffenses[nodeToSlash]) revert NodeAlreadySlashed();
        if (reportIndex >= bucket.reporters.length) revert IndexOutOfBounds();
        if (bucket.reporters[reportIndex] != nodeToSlash) revert NodeNotAtGivenIndex();

        uint256 reportedPrice = bucket.prices[reportIndex];
        if (!_checkPriceDeviated(reportedPrice, bucket.medianPrice)) revert NotDeviated();

        bucket.slashedOffenses[nodeToSlash] = true;

        OracleNode storage node = nodes[nodeToSlash];
        uint256 slashAmount = node.stakedAmount < MISREPORT_PENALTY ? node.stakedAmount : MISREPORT_PENALTY;
        node.stakedAmount -= slashAmount;

        uint256 reward = (slashAmount * SLASHER_REWARD_PERCENTAGE) / 100;
        if (reward > 0) {
            bool ok = oracleToken.transfer(msg.sender, reward);
            if (!ok) revert TransferFailed();
        }

        if (node.stakedAmount == 0) {
            _removeNode(nodeToSlash, nodeAddressesIndex);
        }

        emit NodeSlashed(nodeToSlash, slashAmount);
    }

    function exitNode(uint256 index) public onlyNode {
        if (index >= nodeAddresses.length) revert IndexOutOfBounds();
        if (nodeAddresses[index] != msg.sender) revert NodeNotAtGivenIndex();

        OracleNode storage node = nodes[msg.sender];
        uint256 lastBucket = node.lastReportedBucket > 0 ? node.lastReportedBucket : node.firstBucket;
        if (getCurrentBucketNumber() < lastBucket + WAITING_PERIOD) revert WaitingPeriodNotOver();

        uint256 effectiveStake = getEffectiveStake(msg.sender);
        _removeNode(msg.sender, index);

        if (effectiveStake > 0) {
            bool ok = oracleToken.transfer(msg.sender, effectiveStake);
            if (!ok) revert TransferFailed();
        }

        emit NodeExited(msg.sender, effectiveStake);
    }

    ////////////////////////
    /// View Functions /////
    ////////////////////////

    function getCurrentBucketNumber() public view returns (uint256) {
        return (block.number / BUCKET_WINDOW) + 1;
    }

    function getNodeAddresses() public view returns (address[] memory) {
        return nodeAddresses;
    }

    function getLatestPrice() public view returns (uint256) {
        if (latestRecordedBucket == 0) revert MedianNotRecorded();
        return blockBuckets[latestRecordedBucket].medianPrice;
    }

    function getPastPrice(uint256 bucketNumber) public view returns (uint256) {
        uint256 m = blockBuckets[bucketNumber].medianPrice;
        if (m == 0) revert MedianNotRecorded();
        return m;
    }

    function getSlashedStatus(
        address nodeAddress,
        uint256 bucketNumber
    ) public view returns (uint256 price, bool slashed) {
        BlockBucket storage bucket = blockBuckets[bucketNumber];
        slashed = bucket.slashedOffenses[nodeAddress];
        for (uint256 i = 0; i < bucket.reporters.length; i++) {
            if (bucket.reporters[i] == nodeAddress) {
                return (bucket.prices[i], slashed);
            }
        }
        return (0, slashed);
    }

    function getEffectiveStake(address nodeAddress) public view returns (uint256) {
        OracleNode storage node = nodes[nodeAddress];
        if (!node.active) return 0;

        uint256 currentBucket = getCurrentBucketNumber();
        uint256 expectedReports = currentBucket > node.firstBucket ? currentBucket - node.firstBucket : 0;
        uint256 missedBuckets = expectedReports > node.reportCount ? expectedReports - node.reportCount : 0;
        uint256 penalty = missedBuckets * INACTIVITY_PENALTY;

        if (penalty >= node.stakedAmount) return 0;
        return node.stakedAmount - penalty;
    }

    function getOutlierNodes(uint256 bucketNumber) public view returns (address[] memory) {
        BlockBucket storage bucket = blockBuckets[bucketNumber];
        if (bucket.medianPrice == 0) revert MedianNotRecorded();

        uint256 len = bucket.reporters.length;
        address[] memory temp = new address[](len);
        uint256 count = 0;

        for (uint256 i = 0; i < len; i++) {
            if (_checkPriceDeviated(bucket.prices[i], bucket.medianPrice)) {
                temp[count] = bucket.reporters[i];
                count++;
            }
        }

        address[] memory outliers = new address[](count);
        for (uint256 i = 0; i < count; i++) {
            outliers[i] = temp[i];
        }
        return outliers;
    }

    //////////////////////////
    /// Internal Functions ///
    //////////////////////////

    function _removeNode(address nodeAddress, uint256 index) internal {
        if (index >= nodeAddresses.length) revert IndexOutOfBounds();
        if (nodeAddresses[index] != nodeAddress) revert NodeNotAtGivenIndex();

        nodeAddresses[index] = nodeAddresses[nodeAddresses.length - 1];
        nodeAddresses.pop();
        delete nodes[nodeAddress];
    }

    function _checkPriceDeviated(uint256 reportedPrice, uint256 medianPrice) internal pure returns (bool) {
        uint256 diff = reportedPrice > medianPrice ? reportedPrice - medianPrice : medianPrice - reportedPrice;
        return (diff * 10000) > (medianPrice * MAX_DEVIATION_BPS);
    }
}
