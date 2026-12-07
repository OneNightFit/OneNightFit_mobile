# OneNightFit

## Deskripsi Aplikasi
Kebiasaan membeli pakaian secara impulsif demi mengikuti tren atau sekadar ingin tampil beda kerap berujung pada penumpukan limbah tekstil. Menjawab permasalahan ini, OneNightFit (ONF) menyediakan platform penyewaan pakaian yang praktis dan terjangkau. Tidak hanya menekan biaya pengeluaran pengguna dan mengurangi dampak buruk lingkungan, ONF juga memperpanjang siklus hidup sebuah pakaian. <br>
Disamping itu, ONF juga menyediakan *Outfit Inspo Community*, tempat bersosialisasi dan bertukar ide secara interaktif. Melalui perpaduan antara *sustainable fashion* dan dukungan komunitas, ONF mengajak masyarakat untuk tampil modis secara lebih bijak dan berkelanjutan.

## PBP E - Kelompok 7

Anggota Kelompok:

- Fahira Ryhanabila (2506623660)
- Kayla Alifah Khairunnisa (2506611931)
- Khadijah Asy Syakira (2506610595)
- Zahra Nayla Azfa (2506534163)

## Daftar Modul

| Nama Modul | Deskripsi Modul | CRUD | Anggota Kelompok |
|---|---|---|---|
| Authentication and User Dashboard |Mengelola akun dan informasi pribadi pengguna dalam website. Fitur meliputi Register, Login, Logout, View Profile, Edit Profile,  Activity History, dan Delete Account.| **Create:** Membuat akun/register.<br>**Read:** Melihat profil dan riwayat aktivitas.<br>**Update:** Mengedit profil dan password.<br>**Delete:** Menghapus akun.| Kayla Alifah Khairunnisa |
| Product Catalog | Mengelola daftar pakaian yang tersedia untuk disewa oleh pembeli.| **Create:** Menambahkan *item* baru ke katalog.<br>**Read:** Menelusuri daftar baju dengan filter pencarian.<br>**Update:** Mengubah deskripsi atau harga sewa *item*.<br>**Delete:** Menghapus *item* dari katalog.| Khadijah Asy Syakira |
| Product Cart | Mengelola keranjang penyimpanan produk yang akan disewa oleh pengguna sebelum melakukan pemesanan. | **Create:** Menambahkan produk ke keranjang, membuat pesanan sewa (*booking*).<br>**Read:** Menampilkan daftar produk dalam keranjang.<br>**Update:** Mengubah lama hari peminjaman produk.<br>**Delete:** Menghapus produk dari keranjang. | Zahra Nayla Azfa |
| Inspo | Wadah bagi pengguna untuk membagikan foto gaya busana mereka, termasuk outfit yang menggunakan baju sewaan ONF. Fitur meliputi Upload, Comment, Like, Share Bookmark, dan Search. | **Create:** Membuat unggahan foto *outfit* baru, membuat kategori bookmark baru, dan menyukai postingan.<br>**Read:** Menampilkan lini masa (*feed*) kiriman komunitas, pencarian, filter kategori, detail postingan, serta menampilkan halaman *My Post, Like,* dan *Bookmarks*.<br>**Update:** Mengedit postingan sendiri yang meliputi judul, *caption, hashtag*, kategori, foto, dan produk .<br>**Delete:** Menghapus kiriman milik sendiri, batal *like*, dan hapus *bookmark*. | Fahira Ryhanabila |

## User Roles

- **Guest:** melihat katalog baju dan *inspo board*.
- **User:** semua akses *Guest* dengan tambahan kelola keranjang, checkout, dan upload *inspo*.
- **Seller:** semua akses *User* dengan tambahan membuat katalog produk untuk dijual.
- **Admin:** kelola web, app, dan verifikasi.

## API

API
Sumber data eksternal (dummy data untuk products dan inspo):
https://fakestoreapi.com
Data dari API eksternal tersebut tidak diakses langsung oleh aplikasi mobile. Data diambil oleh backend Django, disimpan ke database, lalu disajikan kembali melalui web service Django REST Framework (DRF). Penjelasan lengkap ada pada bagian Integrasi Aplikasi Mobile dan Situs Web.

## Integrasi Aplikasi Mobile dan Situs Web (PWS) melalui Django REST Framework
Aplikasi mobile OneNightFit dan situs web OneNightFit (proyek Tengah Semester, di-deploy di PWS) menggunakan satu backend dan satu database yang sama. Aplikasi mobile tidak memiliki database sendiri, seluruh data diambil dan diubah melalui web service berbasis Django REST Framework (DRF) yang berjalan pada proyek Django situs web. Dengan begitu, data yang dibuat di web (misalnya produk baru atau postingan inspo) langsung terlihat di aplikasi mobile, dan sebaliknya.
Repositori situs web (backend): [OneNightFit](https://github.com/OneNightFit/OneNightFit) URL deployment PWS [(base URL API)] : [kayla-alifah-one-night-fit.pws.cs.ui.ac.id](kayla-alifah-one-night-fit.pws.cs.ui.ac.id)

### Gambaran Arsitektur

## Link Figma

https://www.figma.com/design/K646xfiXLzAk07bq81ZwJx/OneNightFit?node-id=0-1&t=YFX1KXFEy7eudGNm-1