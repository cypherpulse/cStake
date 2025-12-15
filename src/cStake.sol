// SPDX-License-Identifier: MIT

// Layout of the contract file:
// version
// imports
// errors
// interfaces, libraries, contract

// Inside Contract:
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// view & pure functions

pragma solidity ^0.8.20;

import {IERC20} from "openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

error cStake__ZeroAmount();
error cStake__InsufficientBalance();
error cStake__TransferFailed();
error cStake__ReentrantCall();

/// @title cStake - Simple Staking Contract for cKES on Celo
/// @notice This contract allows users to stake cKES tokens and earn rewards over time at a fixed rate.
/// @dev Uses a reward-per-token model for fair reward distribution. Deploy to Celo testnet/mainnet via Foundry config and forge script with appropriate RPC.
contract cStake {
    // Type declarations
    // None

    // State variables
    IERC20 public immutable i_stakingToken;
    uint256 public immutable i_rewardRate; // Rewards per second for the entire pool (scaled by 1e18 for precision)

    uint256 private s_totalStaked;
    mapping(address => uint256) private s_balances;

    // Reward accounting variables
    uint256 private s_rewardPerTokenStored; // Accumulated reward per token stored (scaled by 1e18)
    uint256 private s_lastUpdateTime; // Last time rewards were updated
    mapping(address => uint256) private s_userRewardPerTokenPaid; // Reward per token paid to user (scaled by 1e18)
    mapping(address => uint256) private s_rewards; // Pending rewards for each user

    // Events
    event Staked(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);
    event RewardPaid(address indexed user, uint256 reward);

    // Modifiers
    uint256 private constant _NOT_ENTERED = 1;
    uint256 private constant _ENTERED = 2;
    uint256 private _status = _NOT_ENTERED;

    modifier nonReentrant() {
        if (_status == _ENTERED) revert cStake__ReentrantCall();
        _status = _ENTERED;
        _;
        _status = _NOT_ENTERED;
    }

    // Functions

    // constructor
    /// @notice Constructor to initialize the staking contract
    /// @param stakingToken The address of the cKES ERC20 token
    /// @param rewardRate The fixed reward rate per second for the pool (in wei units)
    constructor(address stakingToken, uint256 rewardRate) {
        i_stakingToken = IERC20(stakingToken);
        i_rewardRate = rewardRate;
        s_lastUpdateTime = block.timestamp;
    }

    // external
    /// @notice Stake cKES tokens to earn rewards
    /// @param amount The amount of cKES to stake
    function stake(uint256 amount) external nonReentrant {
        if (amount == 0) revert cStake__ZeroAmount();
        _updateReward(msg.sender);
        s_balances[msg.sender] += amount;
        s_totalStaked += amount;
        bool success = i_stakingToken.transferFrom(msg.sender, address(this), amount);
        if (!success) revert cStake__TransferFailed();
        emit Staked(msg.sender, amount);
    }

    /// @notice Withdraw staked cKES tokens
    /// @param amount The amount of cKES to withdraw
    function withdraw(uint256 amount) public {
        if (amount == 0) revert cStake__ZeroAmount();
        if (amount > s_balances[msg.sender]) revert cStake__InsufficientBalance();
        _updateReward(msg.sender);
        s_balances[msg.sender] -= amount;
        s_totalStaked -= amount;
        bool success = i_stakingToken.transfer(msg.sender, amount);
        if (!success) revert cStake__TransferFailed();
        emit Withdrawn(msg.sender, amount);
    }

    /// @notice Claim accrued rewards without withdrawing stake
    function claimRewards() public {
        _updateReward(msg.sender);
        uint256 reward = s_rewards[msg.sender];
        if (reward > 0) {
            s_rewards[msg.sender] = 0;
            bool success = i_stakingToken.transfer(msg.sender, reward);
            if (!success) revert cStake__TransferFailed();
            emit RewardPaid(msg.sender, reward);
        }
    }

    /// @notice Exit staking by withdrawing full stake and claiming rewards
    function exit() external nonReentrant {
        uint256 balance = s_balances[msg.sender];
        if (balance > 0) {
            withdraw(balance);
        }
        claimRewards();
    }

    // public
    // None additional

    // internal
    /// @notice Update reward accounting for a user
    /// @param account The user account to update rewards for
    function _updateReward(address account) internal {
        s_rewardPerTokenStored = rewardPerToken();
        s_lastUpdateTime = block.timestamp;
        if (account != address(0)) {
            s_rewards[account] = earned(account);
            s_userRewardPerTokenPaid[account] = s_rewardPerTokenStored;
        }
    }

    /// @notice Calculate pending rewards for a user based on current state
    /// @param account The user account
    /// @return The calculated reward amount
    function _calculateReward(address account) internal view returns (uint256) {
        return (s_balances[account] * (rewardPerToken() - s_userRewardPerTokenPaid[account])) / 1e18;
    }

    // private
    // None

    // view & pure functions
    /// @notice Get the staked balance of an account
    /// @param account The user account
    /// @return The staked amount
    function balanceOf(address account) external view returns (uint256) {
        return s_balances[account];
    }

    /// @notice Get the total staked amount in the contract
    /// @return The total staked amount
    function totalStaked() external view returns (uint256) {
        return s_totalStaked;
    }

    /// @notice Get the current accrued rewards for an account
    /// @param account The user account
    /// @return The earned reward amount
    function earned(address account) public view returns (uint256) {
        return s_rewards[account] + _calculateReward(account);
    }

    /// @notice Get the current reward per token value
    /// @return The reward per token (scaled by 1e18)
    function rewardPerToken() public view returns (uint256) {
        if (s_totalStaked == 0) {
            return s_rewardPerTokenStored;
        }
        return s_rewardPerTokenStored + (i_rewardRate * (block.timestamp - s_lastUpdateTime) * 1e18) / s_totalStaked;
    }
}