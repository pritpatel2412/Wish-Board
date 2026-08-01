// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title WishBoard
/// @notice A decentralized wish board contract on BOT Chain where users can post wishes by paying a minimum fee.
/// @dev Built for BOTChain Build Week Hackathon.
contract WishBoard {
    struct Wish {
        address author;
        string message;
        uint256 timestamp;
    }

    /// @dev Private array storing all wishes posted to the board
    Wish[] private wishes;

    /// @notice Address of the contract owner/deployer
    address public owner;

    /// @notice Minimum fee required to post a wish (0.001 tBOT / ether)
    uint256 public constant MIN_FEE = 0.001 ether;

    /// @notice Emitted whenever a new wish is successfully posted
    /// @param author The wallet address that posted the wish
    /// @param message The content of the wish
    /// @param timestamp The block timestamp when the wish was recorded
    /// @param index The index of the wish in the wishes array
    event WishPosted(
        address indexed author,
        string message,
        uint256 timestamp,
        uint256 index
    );

    /// @notice Emitted when funds are withdrawn by the contract owner
    event FundsWithdrawn(address indexed owner, uint256 amount);

    /// @dev Sets the contract deployer as owner
    constructor() {
        owner = msg.sender;
    }

    /// @dev Restricts execution to contract owner
    modifier onlyOwner() {
        require(msg.sender == owner, "WishBoard: Not owner");
        _;
    }

    /// @notice Posts a new wish to the board.
    /// @param _message The text of the wish (between 1 and 280 characters).
    function postWish(string calldata _message) external payable {
        require(msg.value >= MIN_FEE, "WishBoard: Insufficient fee");
        require(bytes(_message).length > 0, "WishBoard: Message cannot be empty");
        require(bytes(_message).length <= 280, "WishBoard: Message exceeds 280 characters");

        wishes.push(Wish(msg.sender, _message, block.timestamp));
        uint256 newIndex = wishes.length - 1;

        emit WishPosted(msg.sender, _message, block.timestamp, newIndex);
    }

    /// @notice Returns the total number of wishes posted.
    /// @return The count of wishes stored on-chain.
    function getWishCount() external view returns (uint256) {
        return wishes.length;
    }

    /// @notice Single-item lookup function for a wish by index.
    /// @param index The array index of the wish.
    /// @return author The address that posted the wish.
    /// @return message The content of the wish.
    /// @return timestamp The time the wish was posted.
    function getWish(uint256 index) external view returns (address author, string memory message, uint256 timestamp) {
        require(index < wishes.length, "WishBoard: Index out of bounds");
        Wish storage w = wishes[index];
        return (w.author, w.message, w.timestamp);
    }

    /// @notice Fetches a range of wishes with pagination support.
    /// @param offset Starting index for fetching wishes.
    /// @param limit Maximum number of wishes to return.
    /// @param reverse If true, fetches in reverse order (newest wishes first).
    /// @return An array of Wish structs.
    function getWishes(uint256 offset, uint256 limit, bool reverse) external view returns (Wish[] memory) {
        uint256 total = wishes.length;
        if (total == 0 || offset >= total) {
            return new Wish[](0);
        }

        uint256 count = limit;
        if (offset + limit > total) {
            count = total - offset;
        }

        Wish[] memory result = new Wish[](count);
        for (uint256 i = 0; i < count; i++) {
            uint256 index = reverse ? (total - 1 - offset - i) : (offset + i);
            result[i] = wishes[index];
        }
        return result;
    }

    /// @notice Allows the contract owner to withdraw accumulated fees.
    function withdraw() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "WishBoard: No funds to withdraw");
        
        (bool success, ) = payable(owner).call{value: balance}("");
        require(success, "WishBoard: Transfer failed");
        
        emit FundsWithdrawn(owner, balance);
    }
}
