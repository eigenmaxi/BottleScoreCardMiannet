// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title BottleScoreNFT
 * @dev ERC721 token for minting scorecard NFTs from the Color Bottle Match game.
 * Utilizes URI storage for metadata and restricts ownership to the deployer.
 */
contract BottleScoreNFT {
    string private _name;
    string private _symbol;
    mapping(uint256 => address) private _owners;
    mapping(uint256 => address) private _tokenApprovals;
    mapping(address => mapping(address => bool)) private _operatorApprovals;
    mapping(uint256 => string) private _tokenURIs;
    uint256 private _totalSupply;
    address private _owner;
    uint256 public nextTokenId;
    mapping(address => uint256) private _balances;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    event ScoreNFTMinted(address indexed recipient, uint256 tokenId, uint256 score, string imageUrl);

    modifier onlyOwner() {
        require(owner() == msg.sender, "Ownable: caller is not the owner");
        _;
    }

    /**
     * @dev Constructor sets the contract name, symbol, and initial owner.
     * @param initialOwner The address of the contract owner.
     */
    constructor(address initialOwner) {
        _name = "BottleScoreNFT";
        _symbol = "BOTTLE";
        _owner = initialOwner;
        _balances[initialOwner] = 0;
        emit Transfer(address(0), initialOwner, 0);
    }

    function name() public view virtual returns (string memory) { return _name; }
    function symbol() public view virtual returns (string memory) { return _symbol; }
    function owner() public view virtual returns (address) { return _owner; }
    function balanceOf(address account) public view virtual returns (uint256) {
        require(account != address(0), "ERC721: balance query for the zero address");
        return _balances[account];
    }
    function ownerOf(uint256 tokenId) public view virtual returns (address) {
        address owner_ = _owners[tokenId];
        require(owner_ != address(0), "ERC721: owner query for nonexistent token");
        return owner_;
    }
    function tokenURI(uint256 tokenId) public view virtual returns (string memory) {
        require(_exists(tokenId), "ERC721URIStorage: URI query for nonexistent token");
        return _tokenURIs[tokenId];
    }
    function approve(address to, uint256 tokenId) public virtual {
        address owner_ = ownerOf(tokenId);
        require(to != owner_, "ERC721: approval to current owner");
        require(msg.sender == owner_ || isApprovedForAll(owner_, msg.sender), "ERC721: approve caller is not owner nor approved for all");
        _approve(to, tokenId);
    }
    function getApproved(uint256 tokenId) public view virtual returns (address) {
        require(_exists(tokenId), "ERC721: approved query for nonexistent token");
        return _tokenApprovals[tokenId];
    }
    function setApprovalForAll(address operator, bool approved) public virtual {
        _setApprovalForAll(msg.sender, operator, approved);
    }
    function isApprovedForAll(address owner_, address operator) public view virtual returns (bool) {
        return _operatorApprovals[owner_][operator];
    }
    function transferFrom(address from, address to, uint256 tokenId) public virtual {
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: transfer caller is not owner nor approved");
        _transfer(from, to, tokenId);
    }
    function safeTransferFrom(address from, address to, uint256 tokenId) public virtual {
        safeTransferFrom(from, to, tokenId, "");
    }
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes memory _data) public virtual {
        require(_isApprovedOrOwner(msg.sender, tokenId), "ERC721: transfer caller is not owner nor approved");
        _safeTransfer(from, to, tokenId, _data);
    }
    function _exists(uint256 tokenId) internal view virtual returns (bool) {
        return _owners[tokenId] != address(0);
    }
    function _isApprovedOrOwner(address spender, uint256 tokenId) internal view virtual returns (bool) {
        address owner_ = ownerOf(tokenId);
        return (spender == owner_ || getApproved(tokenId) == spender || isApprovedForAll(owner_, spender));
    }
    function _safeTransfer(address from, address to, uint256 tokenId, bytes memory _data) internal virtual {
        _transfer(from, to, tokenId);
        require(_checkOnERC721Received(from, to, tokenId, _data), "ERC721: transfer to non ERC721Receiver implementer");
    }
    function _transfer(address from, address to, uint256 tokenId) internal virtual {
        require(ownerOf(tokenId) == from, "ERC721: transfer from incorrect owner");
        require(to != address(0), "ERC721: transfer to the zero address");
        _approve(address(0), tokenId);
        _balances[from] -= 1;
        _balances[to] += 1;
        _owners[tokenId] = to;
        emit Transfer(from, to, tokenId);
    }
    function _approve(address to, uint256 tokenId) internal virtual {
        _tokenApprovals[tokenId] = to;
        emit Approval(ownerOf(tokenId), to, tokenId);
    }
    function _setApprovalForAll(address owner_, address operator, bool approved) internal virtual {
        require(owner_ != operator, "ERC721: approve to caller");
        _operatorApprovals[owner_][operator] = approved;
        emit ApprovalForAll(owner_, operator, approved);
    }
    function _checkOnERC721Received(address from, address to, uint256 tokenId, bytes memory _data) private returns (bool) {
        if (to.code.length > 0) {
            try IERC721Receiver(to).onERC721Received(msg.sender, from, tokenId, _data) returns (bytes4 retval) {
                return retval == IERC721Receiver.onERC721Received.selector;
            } catch (bytes memory reason) {
                if (reason.length == 0) {
                    revert("ERC721: transfer to non ERC721Receiver implementer");
                } else {
                    assembly {
                        revert(add(32, reason), mload(reason))
                    }
                }
            }
        } else {
            return true;
        }
    }
    function _mint(address to, uint256 tokenId) internal virtual {
        require(to != address(0), "ERC721: mint to the zero address");
        require(!_exists(tokenId), "ERC721: token already minted");
        _balances[to] += 1;
        _owners[tokenId] = to;
        emit Transfer(address(0), to, tokenId);
    }
    function _burn(uint256 tokenId) internal virtual {
        address owner_ = ownerOf(tokenId);
        _approve(address(0), tokenId);
        _balances[owner_] -= 1;
        delete _tokenURIs[tokenId];
        delete _owners[tokenId];
        emit Transfer(owner_, address(0), tokenId);
    }
    function _setTokenURI(uint256 tokenId, string memory _tokenURI) internal virtual {
        require(_exists(tokenId), "ERC721URIStorage: URI set of nonexistent token");
        _tokenURIs[tokenId] = _tokenURI;
    }

    function mintScoreNFT(string memory imageUrl, uint256 score) public {
        require(bytes(imageUrl).length > 0, "Image URL cannot be empty");
        require(bytes(imageUrl).length <= 500, "Image URL too long");

        uint256 tokenId = nextTokenId++;
        _mint(msg.sender, tokenId);

        string memory metadata = string(
            abi.encodePacked(
                'data:application/json;base64,',
                encodeBase64(
                    abi.encodePacked(
                        '{"name":"Bottle Match Score #',
                        uint2str(tokenId),
                        '","description":"A scorecard from the Color Bottle Match game, score: ',
                        uint2str(score),
                        '","image":"',
                        imageUrl,
                        '"}'
                    )
                )
            )
        );

        _setTokenURI(tokenId, metadata);
        emit ScoreNFTMinted(msg.sender, tokenId, score, imageUrl);
    }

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

    function encodeBase64(bytes memory data) internal pure returns (string memory) {
        bytes memory table = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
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

        if (dataLength % 3 == 1) {
            result[encodedLength - 2] = '=';
            result[encodedLength - 1] = '=';
        } else if (dataLength % 3 == 2) {
            result[encodedLength - 1] = '=';
        }

        return string(result);
    }
}

interface IERC721Receiver {
    function onERC721Received(address operator, address from, uint256 tokenId, bytes calldata data) external returns (bytes4);
}