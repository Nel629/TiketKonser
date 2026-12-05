// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title TiketKonser - Tiket konser anti-calo (maksimal 1x transfer)
/// @notice Proyek Akhir Blockchain: Mitigasi Percaloan Tiket Elektronik
contract TiketKonser {

    // =========================================================
    // 1. STRUKTUR DATA
    // =========================================================
    struct Tiket {
        uint256 idTiket;
        string  namaKonser;
        string  kategori;
        uint256 harga;
        address pemilik;
        bool    sudahDitransfer; // true jika tiket sudah pernah ditransfer
        bool    terdaftar;       // penanda bahwa tiket ini benar-benar ada
    }

    // =========================================================
    // 2. VARIABEL STATE
    // =========================================================
    address public admin;        // alamat panitia (pembuat kontrak)
    uint256 public jumlahTiket;  // jumlah tiket sekaligus penghitung ID

    // Semua data tiket disimpan berdasarkan ID
    mapping(uint256 => Tiket) private daftarTiket;

    // =========================================================
    // 3. EVENT (jejak yang tercatat di log Blockchain)
    // =========================================================
    event TiketDibuat(
        uint256 indexed idTiket,
        string namaKonser,
        string kategori,
        uint256 harga,
        address indexed pemilik
    );

    event TiketDitransfer(
        uint256 indexed idTiket,
        address indexed dari,
        address indexed ke
    );

    // =========================================================
    // 4. MODIFIER KEAMANAN
    // =========================================================
    modifier hanyaAdmin() {
        require(msg.sender == admin, "Hanya admin yang boleh melakukan ini");
        _;
    }

    modifier tiketTerdaftar(uint256 _idTiket) {
        require(daftarTiket[_idTiket].terdaftar, "Tiket tidak terdaftar");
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
    function buatTiket(
        string calldata _namaKonser,
        string calldata _kategori,
        uint256 _harga,
        address _pemilikAwal
    ) external hanyaAdmin returns (uint256) {
        require(bytes(_namaKonser).length > 0, "Nama konser tidak boleh kosong");
        require(bytes(_kategori).length > 0, "Kategori tidak boleh kosong");
        require(_pemilikAwal != address(0), "Pemilik awal tidak valid");

        jumlahTiket++;               // ID unik, naik satu-satu mulai dari 1
        uint256 idBaru = jumlahTiket;

        daftarTiket[idBaru] = Tiket({
            idTiket: idBaru,
            namaKonser: _namaKonser,
            kategori: _kategori,
            harga: _harga,
            pemilik: _pemilikAwal,
            sudahDitransfer: false,
            terdaftar: true
        });

        emit TiketDibuat(idBaru, _namaKonser, _kategori, _harga, _pemilikAwal);
        return idBaru;
    }

    /// @notice Pemilik memindahtangankan tiket (HANYA SATU KALI)
    function transferTiket(uint256 _idTiket, address _tujuan)
        external
        tiketTerdaftar(_idTiket)
    {
        Tiket storage t = daftarTiket[_idTiket];

        require(msg.sender == t.pemilik, "Anda bukan pemilik tiket ini");
        require(!t.sudahDitransfer, "Tiket sudah pernah ditransfer");
        require(_tujuan != address(0), "Alamat tujuan kosong");
        require(_tujuan != t.pemilik, "Tujuan sama dengan pemilik saat ini");

        // Ubah data SEBELUM mencatat event (pola aman)
        t.pemilik = _tujuan;
        t.sudahDitransfer = true;

        emit TiketDitransfer(_idTiket, msg.sender, _tujuan);
    }

    /// @notice Melihat detail tiket berdasarkan ID (gratis, hanya baca)
    function lihatTiket(uint256 _idTiket)
        external
        view
        tiketTerdaftar(_idTiket)
        returns (
            uint256 idTiket,
            string memory namaKonser,
            string memory kategori,
            uint256 harga,
            address pemilik,
            bool sudahDitransfer
        )
    {
        Tiket storage t = daftarTiket[_idTiket];
        return (
            t.idTiket,
            t.namaKonser,
            t.kategori,
            t.harga,
            t.pemilik,
            t.sudahDitransfer
        );
    }

    /// @notice Daftar ID tiket milik akun yang sedang dipilih di Remix
    function tiketSaya() external view returns (uint256[] memory) {
        return _tiketDimiliki(msg.sender);
    }

    /// @notice Daftar ID tiket milik alamat tertentu (memudahkan pengujian)
    function tiketMilik(address _pemilik)
        external
        view
        returns (uint256[] memory)
    {
        return _tiketDimiliki(_pemilik);
    }

    // =========================================================
    // 7. FUNGSI INTERNAL
    // =========================================================
    function _tiketDimiliki(address _pemilik) internal view returns (uint256[] memory) {
        // Hitung dulu jumlah tiket milik alamat ini
        uint256 jumlah = 0;
        for (uint256 i = 1; i <= jumlahTiket; i++) {
            if (daftarTiket[i].pemilik == _pemilik) {
                jumlah++;
            }
        }

        // Isi array hasil
        uint256[] memory hasil = new uint256[](jumlah);
        uint256 urutan = 0;
        for (uint256 i = 1; i <= jumlahTiket; i++) {
            if (daftarTiket[i].pemilik == _pemilik) {
                hasil[urutan] = i;
                urutan++;
            }
        }
        return hasil;
    }
}
