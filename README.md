# TiketKonser

Smart contract tiket konser anti-calo: tiket hanya dapat dipindahtangankan
maksimal satu kali. Proyek Akhir Mata Kuliah Blockchain.

- Bahasa: Solidity ^0.8.20 (dikompilasi dengan solc 0.8.34)
- Lingkungan uji: Remix IDE, Remix VM (Osaka)
- Fungsi: buatTiket, transferTiket, lihatTiket, tiketSaya, tiketMilik
- Hanya admin (akun yang melakukan deploy) yang dapat menerbitkan tiket

## Cara menjalankan
1. Buka Remix IDE dan buat file TiketKonser.sol, lalu tempel kodenya.
2. Compile (solc 0.8.34), lalu Deploy dengan Remix VM.
3. Akun yang menekan Deploy menjadi admin.
