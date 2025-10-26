// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract BottleScoreNFT is ERC721URIStorage, Ownable {
    uint256 public nextTokenId;

    // Event emitted when a scorecard NFT is minted
    event ScoreNFTMinted(address indexed recipient, uint256 tokenId, uint256 score, string imageUrl);

    constructor(address initialOwner) ERC721("BottleScoreNFT", "BOTTLE") Ownable(initialOwner) {}

    function mintScoreNFT(string memory imageUrl, uint256 score) public {
        // Input validation
        require(bytes(imageUrl).length > 0, "Image URL cannot be empty");
        require(bytes(imageUrl).length <= 500, "Image URL too long"); // Prevents gas issues

        uint256 tokenId = nextTokenId++;
        _safeMint(msg.sender, tokenId);

        // Create metadata JSON as base64-encoded URI
        string memory metadata = string(
            abi.encodePacked(
                'data:application/json;base64,',
                encodeBase64(
                    abi.encodePacked(
                        '{"name":"Bottle Match Score #',
                        uint2str(tokenId),
                        '","description":"A scorecard from the Color Bottle Match game on Farcaster, score: ',
                        uint2str(score),
                        '","image":"',
                        imageUrl,
                        '"}'
                    )
                )
            )
        );

        _setTokenURI(tokenId, metadata);

        // Emit event for tracking
        emit ScoreNFTMinted(msg.sender, tokenId, score, imageUrl);
    }

    // Convert uint to string
    function uint2str(uint256 _i) internal pure returns (string memory) {
        if (_i == 0) return "0";
        uint256 j = _i;
        uint256 len;
        while (j != 0) {
            len++;
            j /= 10;
        }
        bytes memory bstr = new bytes(len);
        uint256 k = len;
        j = _i;
        while (j != 0) {
            k--;
            bstr[k] = bytes1(uint8(48 + (j % 10)));
            j /= 10;
        }
        return string(bstr);
    }

    // Base64 encoding for metadata
    function encodeBase64(bytes memory data) internal pure returns (string memory) {
        bytes memory table = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"; // Changed from string to bytes
        uint256 dataLength = data.length;
        uint256 encodedLength = 4 * ((dataLength + 2) / 3);
        bytes memory result = new bytes(encodedLength);

        uint256 i = 0;
        uint256 j = 0;
        while (i < dataLength) {
            uint256 octet_a = i < dataLength ? uint8(data[i]) : 0;
            uint256 octet_b = i + 1 < dataLength ? uint8(data[i + 1]) : 0;
            uint256 octet_c = i + 2 < dataLength ? uint8(data[i + 2]) : 0;

            uint256 triple = (octet_a << 16) + (octet_b << 8) + octet_c;

            result[j] = bytes1(uint8(table[(triple >> 18) & 63]));
            result[j + 1] = bytes1(uint8(table[(triple >> 12) & 63]));
            result[j + 2] = bytes1(uint8(table[(triple >> 6) & 63]));
            result[j + 3] = bytes1(uint8(table[triple & 63]));

            i += 3;
            j += 4;
        }

        // Padding
        if (dataLength % 3 == 1) {
            result[encodedLength - 2] = '=';
            result[encodedLength - 1] = '=';
        } else if (dataLength % 3 == 2) {
            result[encodedLength - 1] = '=';
        }

        return string(result);
    }
}