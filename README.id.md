<p align="center">
  <img src="Resources/Mascot/mascot-happy-orange.png" alt="Bonbil" width="150">
</p>

<h1 align="center">Bonbil</h1>

<p align="center">
  <strong>Pengingat langganan yang lucu di menu bar Mac.</strong><br>
  Lihat tagihan yang jatuh tempo, dapatkan pengingat tepat waktu, dan simpan semuanya di Mac sendiri.
</p>

<p align="center">
  <a href="README.md">English</a>
  &nbsp;·&nbsp;
  <strong>Bahasa Indonesia</strong>
  &nbsp;·&nbsp;
  <a href="README.ja.md">日本語</a>
  &nbsp;·&nbsp;
  <a href="README.ko.md">한국어</a>
  &nbsp;·&nbsp;
  <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <a href="https://github.com/molabi-lab/bonbil/releases/latest/download/Bonbil.dmg"><img src="docs/images/download.png" alt="Unduh untuk Mac" width="260"></a>
  <br><a href="https://molabi-lab.pages.dev/apps/bonbil/"><strong>Kunjungi situs Bonbil</strong></a> (bahasa Inggris)
</p>

<p align="center">
  Gratis, kodenya terbuka untuk dilihat &nbsp;·&nbsp; macOS 14 atau lebih baru &nbsp;·&nbsp; Apple silicon dan Intel
</p>

<p align="center">
  <a href="#install">Pasang</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/bonbil/releases">Semua rilis</a>
  &nbsp;·&nbsp;
  <a href="CHANGELOG.md">Riwayat perubahan</a>
  &nbsp;·&nbsp;
  <a href="https://github.com/molabi-lab/bonbil/issues">Laporkan bug</a>
</p>

![Jendela Bonbil dan panel menu bar-nya, dengan satu tagihan hari ini dan dua tagihan minggu ini](docs/images/hero.png)

> [!NOTE]
> Bonbil belum disahkan (notarized) oleh Apple, jadi macOS akan memblokirnya saat pertama kali dibuka.
> [Cara membukanya](#first-open) hanya perlu beberapa klik.

## Kenalan dengan Bonbil

Bonbil adalah struk kecil yang tinggal di menu bar. Dari wajahnya, kamu langsung tahu keadaan tagihanmu.

| <img src="Resources/Mascot/mascot-happy-orange.png" width="110" alt="Senang"> | <img src="Resources/Mascot/mascot-asleep.png" width="110" alt="Tidur"> | <img src="Resources/Mascot/mascot-surprised.png" width="110" alt="Kaget"> | <img src="Resources/Mascot/mascot-grumpy.png" width="110" alt="Kesal"> |
| :---: | :---: | :---: | :---: |
| **Senang** | **Tidur** | **Kaget** | **Kesal** |
| Siap mencatat langganan pertamamu | Tidak ada tagihan hari ini | Ada yang harus dibayar hari ini | Ada yang telat |

## Fitur

- **Selalu terlihat.** Menu bar menampilkan tagihan yang telat, yang jatuh tempo hari ini, dan yang berikutnya.
- **Pengingat sesuai kebutuhan.** Dapatkan notifikasi 14, 7, 3, atau 1 hari sebelumnya, dan pada hari H, di jam yang kamu pilih.
- **Bayar sekali klik.** Simpan halaman pembayaran langganan, lalu buka dari daftar atau dari notifikasi.
- **Kalender tagihan.** Lihat tanggal jatuh tempo tiap tagihan dan total untuk sebulan.
- **Tahu pengeluaranmu.** Lihat rata-rata per bulan atau per tahun, langganan termahal, dan tagihan 6 bulan ke depan.
- **Grup, kalau kamu perlu.** Satukan langganan dari proyek yang sama. Menu bar dan pengingat tidak pernah menampilkan nama grupnya.
- **Tandai sudah dibayar.** Bonbil memindahkan tagihan ke jatuh tempo berikutnya. Salah klik? Urungkan saja.
- **Siklus apa pun.** Bulanan, tiap 3 bulan, tahunan, atau jumlah hari, minggu, bulan, atau tahun pilihanmu.
- **Lima mata uang.** USD, IDR, KRW, CNY, dan JPY. Totalnya dipisah dan tidak pernah dikonversi.
- **Lima bahasa.** Inggris, Indonesia, Korea, Tionghoa Sederhana, dan Jepang.
- **Sesuai seleramu.** Tema terang dan gelap, serta empat warna maskot.
- **Memperbarui sendiri.** Bonbil memberi tahu saat versi baru siap. Klik **Pasang**, lalu Bonbil terbuka lagi dengan versi terbaru.
- **Cadangan.** Ekspor daftarmu ke file, lalu impor di Mac lain.

## Tampilan

<p align="center">
  <img src="docs/images/month.png" alt="Kalender sebulan dengan tiap tagihan di tanggal jatuh temponya, dan total bulan itu" width="700"><br>
  Semua tagihan bulan ini, tepat di tanggalnya
</p>

<p align="center">
  <img src="docs/images/spending.png" alt="Halaman Pengeluaran dengan rata-rata per bulan, langganan termahal, dan grafik 6 bulan ke depan" width="700"><br>
  Pengeluaranmu, dan bulan mana yang paling besar
</p>

| Semua langganan, urut jatuh tempo | Pengaturan dengan tema gelap |
| :---: | :---: |
| ![Semua langganan, urut jatuh tempo](docs/images/subscriptions.png) | ![Pengaturan dengan tema gelap](docs/images/settings.png) |

<p align="center">
  <img src="docs/images/calendar.png" alt="Pilih jatuh tempo dengan satu klik" width="420"><br>
  Pilih jatuh tempo dengan satu klik
</p>

<a id="install"></a>

## Pasang

1. [Unduh Bonbil.dmg](https://github.com/molabi-lab/bonbil/releases/latest/download/Bonbil.dmg).
2. Buka filenya, lalu seret Bonbil ke folder **Aplikasi** (Applications).
3. Buka Bonbil dari folder Aplikasi.

<a id="first-open"></a>

### Saat pertama kali dibuka

Apple hanya memeriksa aplikasi dari akun pengembang berbayar, dan Bonbil belum memilikinya. Karena itu macOS mengatakan tidak dapat memverifikasi Bonbil. Untuk tetap membukanya:

1. Buka Bonbil sekali, lalu tutup peringatannya. Jangan pilih **Pindahkan ke Tong Sampah**.
2. Buka **Pengaturan Sistem → Privasi & Keamanan**, lalu gulir ke pesan tentang Bonbil.
3. Klik **Tetap Buka** dan konfirmasi.

Ini hanya perlu untuk versi yang kamu unduh sendiri, bukan untuk pembaruan yang dipasang Bonbil. Unduh Bonbil hanya dari halaman ini. Untuk memeriksa unduhanmu, cocokkan SHA-256-nya dengan file `Bonbil.dmg.sha256` di [halaman rilis](https://github.com/molabi-lab/bonbil/releases/latest):

```bash
shasum -a 256 ~/Downloads/Bonbil.dmg
```

Lebih suka membuatnya sendiri? Lihat [Build dari kode sumber](#build).

### Perbarui atau hapus

- **Perbarui:** Bonbil mengunduh versi baru sendiri dan bertanya dulu sebelum memasangnya. Kamu juga bisa memeriksanya di **Pengaturan → Pembaruan**. Data langgananmu tetap ada.
- **Dari versi 1.1.0 atau lebih lama:** versi ini belum bisa memperbarui sendiri, jadi unduh versi baru sekali lagi dan timpa Bonbil di folder Aplikasi.
- **Hapus:** pindahkan Bonbil ke Tong Sampah. Untuk menghapus datanya juga, hapus folder `~/Library/Application Support/Bonbil`.

## Datamu

Bonbil tidak punya akun, server, iklan, atau pelacakan. Bonbil hanya terhubung ke GitHub untuk mencari dan mengunduh versi baru. Daftarmu tidak pernah dikirim, dan ini bisa dimatikan di **Pengaturan → Pembaruan**. Langgananmu disimpan di Mac sebagai file JSON biasa:

```text
~/Library/Application Support/Bonbil/subscriptions.json
~/Library/Application Support/Bonbil/preferences.json
```

Tidak ada orang lain yang punya salinannya, jadi sesekali ekspor cadangan dari **Pengaturan → Data**. Selengkapnya ada di [PRIVACY.md](PRIVACY.md) (bahasa Inggris).

## Pertanyaan umum

<details>
<summary><strong>Apakah Bonbil membayar tagihan saya?</strong></summary>

Tidak. Bonbil hanya mengingatkan dan membuka halaman pembayaran yang kamu simpan. Bonbil tidak pernah melihat data kartu atau rekeningmu.
</details>

<details>
<summary><strong>Pengingatnya tidak muncul</strong></summary>

Buka **Pengaturan Sistem → Notifikasi → Bonbil** dan nyalakan **Izinkan Notifikasi**. Lalu pastikan **Kirim pengingat** menyala di Pengaturan Bonbil.
</details>

<details>
<summary><strong>Ke mana Bonbil setelah jendelanya ditutup?</strong></summary>

Bonbil tetap ada di menu bar. Klik wajahnya untuk membuka panel. Kalau menu bar penuh, buka lagi Bonbil dari folder Aplikasi.
</details>

<details>
<summary><strong>Kalau mata uang diganti, apakah harganya dikonversi?</strong></summary>

Tidak. Pengaturan itu hanya berlaku untuk langganan baru. Harga yang sudah dicatat tidak berubah.
</details>

<a id="build"></a>

## Build dari kode sumber

Perlu macOS 14 atau lebih baru dan Command Line Tools dari Apple dengan Swift 6. Tidak perlu Xcode atau pustaka lain.

```bash
git clone https://github.com/molabi-lab/bonbil.git
cd bonbil
./scripts/build-app.sh
open build/Bonbil.app
```

| Perintah | Fungsinya |
| --- | --- |
| `swift test` | Menjalankan tes |
| `./scripts/build-app.sh` | Membuat `build/Bonbil.app` untuk Mac ini |
| `./scripts/package.sh` | Membuat `build/Bonbil.dmg` untuk Apple silicon dan Intel |
| `./design/screenshots.sh` | Membuat ulang gambar README dari aplikasi aslinya |
| `./design/export.sh` | Menggambar ulang maskot dan ikon aplikasi |

| Folder | Isi |
| --- | --- |
| `Sources/SubscriptionCore` | Tanggal, uang, pengingat, penyimpanan, dan terjemahan |
| `Sources/Bonbil` | Aplikasinya: menu bar, panel, jendela, dan notifikasi |
| `Tests/BonbilTests` | Tes logika dan tampilan |

## Ikut membantu

Laporan bug, ide, dan perbaikan terjemahan sangat diterima. Mulai dari [CONTRIBUTING.md](CONTRIBUTING.md) (bahasa Inggris). Untuk masalah keamanan, ikuti [SECURITY.md](SECURITY.md).

Kalau Bonbil membantumu, beri bintang di repo ini supaya lebih mudah ditemukan orang lain.

## Lisensi

Bonbil dibuat dan dimiliki oleh [Molabi Lab](https://github.com/molabi-lab). Kodenya tersedia dengan [Lisensi PolyForm Noncommercial 1.0.0](LICENSE). Kamu boleh memakai, mengubah, dan membagikannya untuk tujuan nonkomersial, misalnya pemakaian pribadi. Menjualnya atau pemakaian komersial lain perlu izin dulu: [buat issue](https://github.com/molabi-lab/bonbil/issues) untuk bertanya. Versi 1.2.0 dan sebelumnya tetap memakai Lisensi MIT.

Pembaruan dipasang oleh [Sparkle](https://sparkle-project.org), yang punya [lisensinya sendiri](THIRD-PARTY-LICENSES.txt).

Nama, maskot, dan ikon Bonbil **tidak** termasuk dalam lisensi itu, dan semua haknya milik Molabi Lab. Kamu boleh memakainya tanpa diubah untuk membuat dan menjalankan Bonbil, atau untuk ikut mengembangkan proyek ini. Kalau menerbitkan versimu sendiri, pakai nama, maskot, dan ikon lain.

Halaman ini adalah terjemahan. Kalau ada perbedaan, yang berlaku adalah [README bahasa Inggris](README.md#license).
