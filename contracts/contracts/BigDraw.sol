// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
contract BigDraw {
    struct Lottery { address creator; string name; uint256 ticketPrice; uint256 maxTickets; uint256 endAt; address[] tickets; address winner; bool drawn; }
    Lottery[] public lotteries;
    mapping(address => uint256[]) private myLotteries;
    event Created(uint256 indexed id, address creator, string name);
    event TicketBought(uint256 indexed id, address buyer);
    event WinnerDrawn(uint256 indexed id, address winner, uint256 prize);
    function create(string calldata name, uint256 ticketPrice, uint256 maxTickets, uint256 endAt) external returns (uint256 id) {
        require(endAt > block.timestamp && maxTickets > 1, "Invalid");
        id = lotteries.length;
        Lottery storage l = lotteries.push();
        l.creator = msg.sender; l.name = name; l.ticketPrice = ticketPrice; l.maxTickets = maxTickets; l.endAt = endAt;
        myLotteries[msg.sender].push(id);
        emit Created(id, msg.sender, name);
    }
    function buyTicket(uint256 id) external payable {
        Lottery storage l = lotteries[id];
        require(!l.drawn && block.timestamp < l.endAt && l.tickets.length < l.maxTickets && msg.value == l.ticketPrice, "Invalid");
        l.tickets.push(msg.sender);
        emit TicketBought(id, msg.sender);
    }
    function draw(uint256 id) external {
        Lottery storage l = lotteries[id];
        require(msg.sender == l.creator && !l.drawn && (block.timestamp >= l.endAt || l.tickets.length == l.maxTickets) && l.tickets.length > 0, "Cannot draw");
        uint256 idx = uint256(keccak256(abi.encodePacked(block.timestamp, block.prevrandao, l.tickets.length))) % l.tickets.length;
        l.winner = l.tickets[idx];
        l.drawn = true;
        payable(l.winner).transfer(l.ticketPrice * l.tickets.length);
        emit WinnerDrawn(id, l.winner, l.ticketPrice * l.tickets.length);
    }
    function getLottery(uint256 id) external view returns (address creator, string memory name, uint256 ticketPrice, uint256 maxTickets, uint256 endAt, uint256 ticketCount, address winner, bool drawn) {
        Lottery storage l = lotteries[id];
        return (l.creator, l.name, l.ticketPrice, l.maxTickets, l.endAt, l.tickets.length, l.winner, l.drawn);
    }
    function totalLotteries() external view returns (uint256) { return lotteries.length; }
    function getMyLotteries() external view returns (uint256[] memory) { return myLotteries[msg.sender]; }
}
