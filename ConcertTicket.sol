// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ConcertTicket - Tiket konser anti-calo (maks. 1x transfer)
/// @notice Proyek Akhir Blockchain: Mitigasi Percaloan Tiket Elektronik
contract ConcertTicket {

    // =========================================================
    // 1. STRUKTUR DATA
    // =========================================================
    struct Ticket {
        uint256 ticketId;
        string  concertName;
        string  category;
        uint256 price;
        address owner;
        bool    hasBeenTransferred; // true jika sudah pernah ditransfer
        bool    exists;             // penanda tiket terdaftar
    }

    // =========================================================
    // 2. VARIABEL STATE
    // =========================================================
    address public admin;        // alamat panitia (pembuat kontrak)
    uint256 public ticketCount;  // jumlah tiket sekaligus penghitung ID

    // Semua data tiket disimpan berdasarkan ID
    mapping(uint256 => Ticket) private tickets;

    // =========================================================
    // 3. EVENT (jejak di log Blockchain)
    // =========================================================
    event TicketCreated(
        uint256 indexed ticketId,
        string concertName,
        string category,
        uint256 price,
        address indexed owner
    );

    event TicketTransferred(
        uint256 indexed ticketId,
        address indexed from,
        address indexed to
    );

    // =========================================================
    // 4. MODIFIER KEAMANAN
    // =========================================================
    modifier onlyAdmin() {
        require(msg.sender == admin, "Hanya admin yang boleh melakukan ini");
        _;
    }

    modifier ticketExists(uint256 _ticketId) {
        require(tickets[_ticketId].exists, "Tiket tidak terdaftar");
        _;
    }

    // =========================================================
    // 5. CONSTRUCTOR
    // =========================================================
    constructor() {
        admin = msg.sender; // akun yang melakukan deploy = admin
    }

    // =========================================================
    // 6. FUNGSI UTAMA
    // =========================================================

    /// @notice Admin membuat tiket baru dan menetapkan pemilik awal (pembeli)
    function createTicket(
        string calldata _concertName,
        string calldata _category,
        uint256 _price,
        address _initialOwner
    ) external onlyAdmin returns (uint256) {
        require(bytes(_concertName).length > 0, "Nama konser tidak boleh kosong");
        require(bytes(_category).length > 0, "Kategori tidak boleh kosong");
        require(_initialOwner != address(0), "Pemilik awal tidak valid");

        ticketCount++;               // ID unik, naik satu-satu mulai dari 1
        uint256 newId = ticketCount;

        tickets[newId] = Ticket({
            ticketId: newId,
            concertName: _concertName,
            category: _category,
            price: _price,
            owner: _initialOwner,
            hasBeenTransferred: false,
            exists: true
        });

        emit TicketCreated(newId, _concertName, _category, _price, _initialOwner);
        return newId;
    }

    /// @notice Pemilik memindahtangankan tiket (HANYA SATU KALI)
    function transferTicket(uint256 _ticketId, address _to)
        external
        ticketExists(_ticketId)
    {
        Ticket storage t = tickets[_ticketId];

        require(msg.sender == t.owner, "Anda bukan pemilik tiket ini");
        require(!t.hasBeenTransferred, "Tiket sudah pernah ditransfer");
        require(_to != address(0), "Alamat tujuan kosong");
        require(_to != t.owner, "Tujuan sama dengan pemilik saat ini");

        // Ubah state SEBELUM event (pola aman)
        t.owner = _to;
        t.hasBeenTransferred = true;

        emit TicketTransferred(_ticketId, msg.sender, _to);
    }

    /// @notice Melihat detail tiket berdasarkan ID (gratis, hanya baca)
    function getTicket(uint256 _ticketId)
        external
        view
        ticketExists(_ticketId)
        returns (
            uint256 ticketId,
            string memory concertName,
            string memory category,
            uint256 price,
            address owner,
            bool hasBeenTransferred
        )
    {
        Ticket storage t = tickets[_ticketId];
        return (
            t.ticketId,
            t.concertName,
            t.category,
            t.price,
            t.owner,
            t.hasBeenTransferred
        );
    }

    /// @notice Daftar ID tiket milik akun yang sedang memanggil
    function getMyTickets() external view returns (uint256[] memory) {
        return _ticketsOf(msg.sender);
    }

    /// @notice Daftar ID tiket milik alamat tertentu (memudahkan pengujian)
    function getTicketsByOwner(address _owner)
        external
        view
        returns (uint256[] memory)
    {
        return _ticketsOf(_owner);
    }

    // =========================================================
    // 7. FUNGSI INTERNAL
    // =========================================================
    function _ticketsOf(address _owner) internal view returns (uint256[] memory) {
        // Hitung dulu jumlahnya
        uint256 count = 0;
        for (uint256 i = 1; i <= ticketCount; i++) {
            if (tickets[i].owner == _owner) {
                count++;
            }
        }

        // Isi array hasil
        uint256[] memory result = new uint256[](count);
        uint256 idx = 0;
        for (uint256 i = 1; i <= ticketCount; i++) {
            if (tickets[i].owner == _owner) {
                result[idx] = i;
                idx++;
            }
        }
        return result;
    }
}
