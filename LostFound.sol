// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract LostFound {

    struct Item {
        uint id;
        string name;
        string description;
        string location;
        string contact;
        address reporter;
        bool isLost;
        bool isClaimed;
    }

    uint public itemCount = 0;
    mapping(uint => Item) public items;

    event ItemReported(uint id, string name, bool isLost, address reporter);
    event ItemMatched(uint lostId, uint foundId, address owner);

    function reportLost(
        string memory _name,
        string memory _description,
        string memory _location,
        string memory _contact
    ) public {
        itemCount++;
        items[itemCount] = Item(
            itemCount, _name, _description, _location, _contact,
            msg.sender, true, false
        );
        emit ItemReported(itemCount, _name, true, msg.sender);
        checkMatch(itemCount);
    }

    function reportFound(
        string memory _name,
        string memory _description,
        string memory _location,
        string memory _contact
    ) public {
        itemCount++;
        items[itemCount] = Item(
            itemCount, _name, _description, _location, _contact,
            msg.sender, false, false
        );
        emit ItemReported(itemCount, _name, false, msg.sender);
        checkMatch(itemCount);
    }

    function checkMatch(uint newId) internal {
        Item storage newItem = items[newId];
        for (uint i = 1; i < newId; i++) {
            Item storage existing = items[i];
            if (
                existing.isLost != newItem.isLost &&
                !existing.isClaimed &&
                keccak256(bytes(existing.name)) == keccak256(bytes(newItem.name))
            ) {
                existing.isClaimed = true;
                newItem.isClaimed = true;
                emit ItemMatched(
                    existing.isLost ? i : newId,
                    existing.isLost ? newId : i,
                    existing.reporter
                );
            }
        }
    }

    function getItem(uint _id) public view returns (Item memory) {
        return items[_id];
    }

    function getTotalItems() public view returns (uint) {
        return itemCount;
    }
}