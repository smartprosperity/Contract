// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;




import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/security/Pausable.sol";

contract SmartProsperity is Ownable, Pausable{
    IERC20 public usdt;

    // User tracking
    address[] public investors;
    address[] public savers;
    address[] public stakers;
    address[] public lottery_players;

    mapping(address => bool) private hasInvested;
    mapping(address => bool) private hasSaved;
    mapping(address => bool) private hasStaked;
    mapping(address => bool) private hasPlayedLottery;

    // Investment events
    event InvestmentCreated(address indexed user, uint256 amount);

    // Lottery events
    event LotteryPurchased(address indexed user, uint256 amount);

    // Saving events
    event SavingCreated(address indexed user, uint256 amount);

    // Staking events
    event StakingCreated(address indexed user, uint256 amount);
    
    event Payout(address indexed user, uint256 amount);

    event OwnerChanged(address old_user,address new_user);

    event SavingCreatedNative(address indexed user,uint256 amount);

    event PayoutNative(address indexed user, uint256 amount);

    constructor(address _usdt) {
        usdt = IERC20(_usdt);
    }

    // Investment function
    function invest(uint256 amount) public {
        require(amount > 0, "Amount must be greater than 0");

        require(
            usdt.transferFrom(msg.sender, address(this), amount),
            "USDT transfer failed"
        );

        // Track user if first time investing
        if (!hasInvested[msg.sender]) {
            investors.push(msg.sender);
            hasInvested[msg.sender] = true;
        }

        emit InvestmentCreated(msg.sender, amount);
    }

    // Lottery function
    function lottery(uint256 amount) public {
        require(amount > 0, "Amount must be greater than 0");

        require(
            usdt.transferFrom(msg.sender, address(this), amount),
            "USDT transfer failed"
        );

        // Track user if first time playing lottery
        if (!hasPlayedLottery[msg.sender]) {
            lottery_players.push(msg.sender);
            hasPlayedLottery[msg.sender] = true;
        }

        emit LotteryPurchased(msg.sender, amount);
    }

    // Saving function
    function saving(uint256 amount) public {
        require(amount > 0, "Amount must be greater than 0");

        require(
            usdt.transferFrom(msg.sender, address(this), amount),
            "USDT transfer failed"
        );

        // Track user if first time saving
        if (!hasSaved[msg.sender]) {
            savers.push(msg.sender);
            hasSaved[msg.sender] = true;
        }

        emit SavingCreated(msg.sender, amount);
    }

    // Staking function
    function staking(uint256 amount) public {
        require(amount > 0, "Amount must be greater than 0");

        require(
            usdt.transferFrom(msg.sender, address(this), amount),
            "USDT transfer failed"
        );

        // Track user if first time staking
        if (!hasStaked[msg.sender]) {
            stakers.push(msg.sender);
            hasStaked[msg.sender] = true;
        }

        emit StakingCreated(msg.sender, amount);
    }

    function getContractBalance() public view returns (uint256) {
        return usdt.balanceOf(address(this));
    }

    function payout(address user, uint256 amount) public onlyOwner {
        require(user != address(0), "Invalid user address");
        require(amount > 0, "Amount must be greater than 0");
        require(usdt.balanceOf(address(this)) >= amount, "Insufficient contract balance");

        require(usdt.transfer(user, amount), "Payout transfer failed");
        emit Payout(user, amount);
    }

     function change_owner(address new_owner) public onlyOwner {
        address old_owner = owner();
        transferOwnership(new_owner);
        emit OwnerChanged(old_owner, new_owner);
    }

     function savingNative() public payable {
        require(msg.value > 0, "Amount must be greater than 0");

        // Track user if first time saving native
        if (!hasSaved[msg.sender]) {
            savers.push(msg.sender);
            hasSaved[msg.sender] = true;
        }

        emit SavingCreatedNative(msg.sender, msg.value);
    }

    function payoutNative(address payable user, uint256 amount) public onlyOwner {
        require(user != address(0), "Invalid user address");
        require(amount > 0, "Amount must be greater than 0");
        require(address(this).balance >= amount, "Insufficient contract balance");

        (bool success, ) = user.call{value: amount}("");
        require(success, "Native transfer failed");
        emit PayoutNative(user, amount);
    }

    function getContractBalanceNative() public view returns (uint256) {
        return address(this).balance;
    }

    // Emergency withdrawal functions for locked funds
    function emergencyWithdrawNative(address payable recipient) public onlyOwner {
        require(recipient != address(0), "Invalid recipient address");
        uint256 balance = address(this).balance;
        require(balance > 0, "No native balance to withdraw");

        (bool success, ) = recipient.call{value: balance}("");
        require(success, "Emergency native withdrawal failed");
    }

    function emergencyWithdrawUsdt(address recipient) public onlyOwner {
        require(recipient != address(0), "Invalid recipient address");
        uint256 balance = usdt.balanceOf(address(this));
        require(balance > 0, "No USDT balance to withdraw");

        require(usdt.transfer(recipient, balance), "Emergency USDT withdrawal failed");
    }

    // ============ GETTER FUNCTIONS FOR USER LISTS ============

    // Get count of investors
    function getInvestorsCount() public view returns (uint256) {
        return investors.length;
    }

    // Get count of savers
    function getSaversCount() public view returns (uint256) {
        return savers.length;
    }

    // Get count of stakers
    function getStakersCount() public view returns (uint256) {
        return stakers.length;
    }

    // Get count of lottery players
    function getLotteryPlayersCount() public view returns (uint256) {
        return lottery_players.length;
    }

    // Get paginated list of investors
    function getInvestors(uint256 offset, uint256 limit) public view returns (address[] memory) {
        require(offset < investors.length, "Offset out of range");
        uint256 end = offset + limit > investors.length ? investors.length : offset + limit;
        address[] memory result = new address[](end - offset);

        for (uint256 i = 0; i < end - offset; i++) {
            result[i] = investors[offset + i];
        }
        return result;
    }

    // Get paginated list of savers
    function getSavers(uint256 offset, uint256 limit) public view returns (address[] memory) {
        require(offset < savers.length, "Offset out of range");
        uint256 end = offset + limit > savers.length ? savers.length : offset + limit;
        address[] memory result = new address[](end - offset);

        for (uint256 i = 0; i < end - offset; i++) {
            result[i] = savers[offset + i];
        }
        return result;
    }

    // Get paginated list of stakers
    function getStakers(uint256 offset, uint256 limit) public view returns (address[] memory) {
        require(offset < stakers.length, "Offset out of range");
        uint256 end = offset + limit > stakers.length ? stakers.length : offset + limit;
        address[] memory result = new address[](end - offset);

        for (uint256 i = 0; i < end - offset; i++) {
            result[i] = stakers[offset + i];
        }
        return result;
    }

    // Get paginated list of lottery players
    function getLotteryPlayers(uint256 offset, uint256 limit) public view returns (address[] memory) {
        require(offset < lottery_players.length, "Offset out of range");
        uint256 end = offset + limit > lottery_players.length ? lottery_players.length : offset + limit;
        address[] memory result = new address[](end - offset);

        for (uint256 i = 0; i < end - offset; i++) {
            result[i] = lottery_players[offset + i];
        }
        return result;
    }

    // Check if user has invested
    function hasUserInvested(address user) public view returns (bool) {
        return hasInvested[user];
    }

    // Check if user has saved
    function hasUserSaved(address user) public view returns (bool) {
        return hasSaved[user];
    }

    // Check if user has staked
    function hasUserStaked(address user) public view returns (bool) {
        return hasStaked[user];
    }

    // Check if user has played lottery
    function hasUserPlayedLottery(address user) public view returns (bool) {
        return hasPlayedLottery[user];
    }

    // Receive function to handle direct ETH transfers
    receive() external payable {
        emit SavingCreatedNative(msg.sender, msg.value);
    }

}
