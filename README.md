# OneNightFit

## Deskripsi Aplikasi

Kebiasaan membeli pakaian secara impulsif demi mengikuti tren atau
sekadar ingin tampil beda kerap berujung pada penumpukan limbah tekstil.
Menjawab permasalahan ini, **OneNightFit (ONF)** menyediakan platform
penyewaan pakaian yang praktis dan terjangkau. Tidak hanya menekan biaya
pengeluaran pengguna dan mengurangi dampak buruk lingkungan, ONF juga
memperpanjang siklus hidup sebuah pakaian.

Di samping itu, ONF juga menyediakan **Outfit Inspo Community**, tempat
pengguna bersosialisasi dan bertukar ide secara interaktif. Melalui
perpaduan antara *sustainable fashion* dan dukungan komunitas, ONF
mengajak masyarakat untuk tampil modis secara lebih bijak dan
berkelanjutan.

## Fitur Unggulan

-   **Authentication & User Dashboard:** Registrasi, login, logout,
    pengelolaan profil, perubahan password, dan akses riwayat aktivitas.
-   **Product Catalog:** Menelusuri katalog pakaian, mencari produk,
    melihat detail produk, serta mengelola produk bagi Seller.
-   **Product Cart & Checkout:** Menambahkan produk ke keranjang,
    mengatur durasi sewa, memilih produk yang akan dipesan, dan
    melakukan checkout.
-   **Rental Management:** Melihat pesanan rental, menyetujui pesanan
    bagi Seller, dan memperbarui status pengembalian.
-   **Outfit Inspo Community:** Membagikan inspirasi outfit, mencari dan
    memfilter postingan, memberikan like, serta menyimpan postingan
    melalui bookmark.
-   **Wishlist:** Menyimpan produk katalog yang diminati agar lebih
    mudah ditemukan kembali.

## PBP E - Kelompok 7

**Anggota Kelompok:**

-   Fahira Ryhanabila (2506623660)
-   Kayla Alifah Khairunnisa (2506611931)
-   Khadijah Asy Syakira (2506610595)
-   Zahra Nayla Azfa (2506534163)

## Daftar Modul

| Nama Modul | Deskripsi Modul | CRUD | Anggota Kelompok |
| --- | --- | --- | --- |
| **Authentication and User Dashboard** | Mengelola akun dan informasi pribadi pengguna. Fitur meliputi Register, Login, Logout, View Profile, Edit Profile, Activity History, dan Delete Account. | **Create:** Membuat akun/register.<br>**Read:** Melihat profil dan riwayat aktivitas.<br>**Update:** Mengedit profil dan password.<br>**Delete:** Menghapus akun. | Kayla Alifah Khairunnisa |
| **Product Catalog** | Mengelola daftar pakaian yang tersedia untuk disewa oleh pembeli. | **Create:** Menambahkan item baru ke katalog.<br>**Read:** Menelusuri daftar baju dengan filter pencarian.<br>**Update:** Mengubah deskripsi atau harga sewa item.<br>**Delete:** Menghapus item dari katalog. | Khadijah Asy Syakira |
| **Product Cart** | Mengelola keranjang penyimpanan produk yang akan disewa oleh pengguna sebelum melakukan pemesanan. | **Create:** Menambahkan produk ke keranjang dan membuat pesanan sewa (booking).<br>**Read:** Menampilkan daftar produk dalam keranjang.<br>**Update:** Mengubah lama hari peminjaman produk atau status pilihan produk.<br>**Delete:** Menghapus produk dari keranjang. | Zahra Nayla Azfa |
| **Inspo** | Wadah bagi pengguna untuk membagikan foto gaya busana mereka, termasuk outfit yang menggunakan baju sewaan ONF. Fitur meliputi Upload, Comment, Like, Share, Bookmark, dan Search. | **Create:** Membuat unggahan foto outfit baru, membuat kategori bookmark baru, dan menyukai postingan.<br>**Read:** Menampilkan feed komunitas, pencarian, filter kategori, detail postingan, serta halaman My Post, Like, dan Bookmarks.<br>**Update:** Mengedit postingan sendiri, meliputi judul, caption, hashtag, kategori, foto, dan produk.<br>**Delete:** Menghapus kiriman milik sendiri, membatalkan like, dan menghapus bookmark. | Fahira Ryhanabila |

## User Roles

-   **Guest:** Dapat melihat katalog pakaian dan *inspo board*.
-   **User/Buyer:** Memiliki akses Guest dengan tambahan mengelola
    keranjang, checkout, dan mengunggah Inspo. Pada API, role ini
    bernama `buyer`.
-   **Seller:** Memiliki akses Buyer dengan tambahan mengelola katalog
    produk dan pesanan rental.
-   **Admin:** Bertanggung jawab mengelola website, aplikasi, dan proses
    verifikasi.

### Ringkasan Hak Akses

| Fitur | Guest | Buyer/User | Seller | Admin |
| --- | :---: | :---: | :---: | :---: |
| Melihat katalog produk | ✓ | ✓ | ✓ | ✓ |
| Melihat Inspo Feed | ✓ | ✓ | ✓ | ✓ |
| Registrasi dan login | ✓ | ✓ | ✓ | ✓ |
| Mengelola keranjang | - | ✓ | - | - |
| Melakukan checkout | - | ✓ | - | - |
| Mengunggah dan mengelola Inspo | - | ✓ | - | - |
| Mengelola katalog produk | - | - | ✓ | ✓ |
| Pengelolaan website dan aplikasi | - | - | - | ✓ |

> **Catatan:** Tabel ini merupakan ringkasan konseptual berdasarkan
> deskripsi role aplikasi. Hak akses aktual pada setiap endpoint
> mengikuti implementasi backend. Dokumentasi endpoint di bawah ini
> menunjukkan akses yang dinyatakan pada API.

## Alur Penggunaan Aplikasi

### A. Alur Penyewaan Pakaian

1.  Pengguna membuka aplikasi dan menelusuri katalog pakaian.
2.  Pengguna memilih produk yang ingin disewa.
3.  Produk ditambahkan ke keranjang (*cart*).
4.  Pengguna menentukan durasi sewa dan memilih produk yang akan
    dipesan.
5.  Pengguna melanjutkan ke halaman checkout dan melengkapi informasi
    yang diperlukan.
6.  Pengguna memilih opsi pengiriman dan metode pembayaran.
7.  Setelah checkout berhasil, pesanan tercatat sebagai rental dengan
    status `pending`.
8.  Seller dapat menyetujui pesanan tersebut.
9.  Setelah produk dikembalikan, status rental diperbarui menjadi
    `returned`.

### B. Alur Outfit Inspo Community

1.  Pengguna membuka halaman Inspo untuk melihat unggahan komunitas.
2.  Pengguna mencari atau memfilter postingan berdasarkan kategori.
3.  Pengguna dapat memberikan like dan menyimpan postingan melalui
    bookmark.
4.  Pengguna dapat mengunggah foto outfit beserta judul, caption,
    hashtag, kategori, dan produk yang digunakan.
5.  Pengguna dapat melihat, mengedit, atau menghapus postingan miliknya
    melalui halaman My Post.

## Teknologi

| Bagian | Teknologi |
| --- | --- |
| Backend | Django 5.2, Django REST Framework, Token Authentication, `django-cors-headers`, WhiteNoise, Pillow |
| Persistensi data | SQLite saat lokal dan PostgreSQL saat `PRODUCTION=True`, keduanya diakses melalui Django ORM tanpa query SQL mentah |
| Mobile | Flutter (Dart), `http`, `http_parser`, `image_picker`, `google_fonts` |
| Desain | Figma, Instrument Serif, dan Manrope |
| Deployment | PWS (Fasilkom UI) |

## API dan Sumber Data Eksternal

Sumber data eksternal yang digunakan sebagai dummy data untuk produk dan
Inspo adalah [Fake Store API](https://fakestoreapi.com).

Data dari API eksternal tersebut tidak diakses langsung oleh aplikasi
mobile. Data diambil oleh backend Django, disimpan ke database, lalu
disajikan kembali melalui web service Django REST Framework (DRF).

## Integrasi Aplikasi Mobile dan Situs Web melalui Django REST Framework

Aplikasi mobile OneNightFit dan situs web OneNightFit (proyek Tengah
Semester yang di-deploy di PWS) menggunakan satu backend dan satu
database yang sama. Aplikasi mobile tidak memiliki database sendiri.
Seluruh data diambil dan diubah melalui web service berbasis Django REST
Framework (DRF) yang berjalan pada proyek Django situs web.

Dengan demikian, data yang dibuat melalui website, misalnya produk baru
atau postingan Inspo, dapat ditampilkan di aplikasi mobile, dan
sebaliknya.

-   **Repositori situs web (backend):**
    [OneNightFit](https://github.com/OneNightFit/OneNightFit)
-   **Repositori aplikasi mobile:**
    [OneNightFit_mobile](https://github.com/OneNightFit/OneNightFit_mobile)
-   **URL deployment PWS (base URL API):**
    https://kayla-alifah-one-night-fit.pws.cs.ui.ac.id

### Gambaran Arsitektur

``` mermaid
flowchart LR
    FS[Fake Store API<br/>fakestoreapi.com] -->|Import data produk dan inspo| DJ

    subgraph Backend [Backend Django di PWS]
        DJ[Django<br/>Views dan Template] --- DB[(SQLite lokal / PostgreSQL production)]
        DRF[Django REST Framework<br/>/api/v1/...] --- DB
    end

    WEB[Situs Web<br/>Browser] -->|Session dan Template| DJ
    MOB[Aplikasi Mobile<br/>Flutter] -->|HTTP JSON + Authorization: Token| DRF
```

**Alur komunikasi aplikasi mobile:**

1.  Pengguna login melalui aplikasi mobile menggunakan
    `POST /api/v1/auth/login/` dan menerima token.
2.  Setiap request berikutnya yang membutuhkan autentikasi mengirimkan
    header `Authorization: Token <token>`.
3.  DRF membaca atau menulis data pada database yang juga digunakan oleh
    website.
4.  Gambar yang diunggah disimpan di `MEDIA_ROOT` dan dikembalikan
    sebagai URL absolut, misalnya `/media/...`.

### Struktur Proyek

**Backend (`OneNightFit`):**

``` text
OneNightFit/
├── authentication/    # Akun, profil, dan API autentikasi
├── catalog/           # Produk katalog dan API
├── cart/              # Keranjang, checkout, rental, dan API
├── inspo/             # Postingan, like, bookmark, dan API
└── ...                # Konfigurasi proyek Django (settings dan urls)
```

**Mobile (`OneNightFit_mobile`, folder `lib/`):**

``` text
lib/
├── core/              # api_config, auth_service, dan theme
├── features/inspo/    # Model, service, screens, dan widgets Inspo
├── catalog/           # Halaman katalog dan form produk
├── screens/           # Halaman dan form
├── widgets/           # left_drawer, item_card, gradient_button
└── main.dart
```

## Cara Menjalankan Aplikasi

### Backend (Django)

Clone repositori backend dan masuk ke direktori proyek:

```bash
git clone https://github.com/OneNightFit/OneNightFit.git
cd OneNightFit
```

Buat dan aktifkan virtual environment:

```bash
python -m venv venv

# Windows
venv\Scripts\activate

# macOS/Linux
source venv/bin/activate
```

Install dependency, jalankan migrasi, lalu mulai server:

```bash
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver
```

Backend lokal berjalan pada `http://localhost:8000`.

Untuk deployment, backend menggunakan konfigurasi lingkungan berikut:

| Variabel | Fungsi |
| :--- | :--- |
| `PRODUCTION` | Mengaktifkan konfigurasi production dan PostgreSQL |
| `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT`, `SCHEMA` | Konfigurasi koneksi PostgreSQL saat production |
| `CORS_ALLOWED_ORIGINS` | Daftar origin yang diizinkan, dipisahkan dengan koma |

---

### Mobile (Flutter)

#### 1. Instalasi Langsung (Android APK)

Bagi pengguna yang ingin langsung mencoba aplikasi tanpa menjalankan *source code*, unduh file APK melalui **GitHub Releases**:

1. Buka halaman [**Latest Release OneNightFit Mobile**](https://github.com/OneNightFit/OneNightFit_mobile/releases/latest).
2. Gulir ke bagian **Assets** di bagian bawah halaman rilis, lalu klik file `app-release.apk` untuk mengunduh.
3. Buka file `.apk` yang telah terunduh melalui *File Manager* atau notifikasi browser.
4. Jika muncul peringatan keamanan, pilih **Setelan (Settings)** dan aktifkan **Izinkan dari sumber ini** (*Allow from this source*), lalu ketuk **Install**.
5. Jika muncul peringatan *Google Play Protect*, pilih **Detail selengkapnya (More details)** > **Tetap instal (Install anyway)**.

> **Catatan:** Versi APK rilis sudah terhubung ke backend *deployment* (PWS), sehingga dapat langsung digunakan tanpa perlu menjalankan server lokal.

#### 2. Menjalankan dari Source Code (Development)

Clone repositori aplikasi mobile:

```bash
git clone https://github.com/OneNightFit/OneNightFit_mobile.git
cd OneNightFit_mobile
```

Install dependency dan jalankan aplikasi:

```bash
flutter pub get
flutter run -d chrome
```

Sesuaikan base URL backend pada `lib/core/config/api_config.dart` dengan lingkungan yang digunakan:

| Lingkungan | Base URL |
| :--- | :--- |
| Chrome atau desktop | `http://localhost:8000` |
| Emulator Android | `http://10.0.2.2:8000` |
| Deployment | URL PWS |

Login otomatis untuk development hanya aktif pada mode debug dan jika kredensial diberikan:

```bash
flutter run -d chrome --dart-define=DEV_USER=<username> --dart-define=DEV_PASS=<password>
```

## Keamanan dan Autentikasi

OneNightFit menggunakan autentikasi berbasis token melalui Django REST
Framework untuk mengamankan komunikasi antara aplikasi mobile dan
backend.

-   **Token Authentication:** Pengguna memperoleh token setelah berhasil
    melakukan login atau registrasi.
-   **Authorization Header:** Request yang membutuhkan autentikasi
    menyertakan token melalui header `Authorization: Token <token>`.
-   **Role-Based Access:** Akses endpoint dibatasi berdasarkan role
    pengguna, misalnya Buyer dan Seller.
-   **Data Ownership:** Pengguna hanya dapat mengubah atau menghapus
    data tertentu yang menjadi miliknya sesuai aturan akses backend.
-   **Logout:** Token autentikasi dihapus ketika pengguna melakukan
    logout.

## Catatan Pengembangan

1.  Aplikasi mobile menggunakan backend Django yang sama dengan website
    OneNightFit. Perubahan data dilakukan melalui REST API.
2.  Pastikan base URL pada `lib/core/config/api_config.dart` sesuai
    dengan lingkungan yang digunakan.
3.  Backend menggunakan SQLite saat lokal dan PostgreSQL saat production.
    Keduanya diakses melalui Django ORM; aplikasi tidak menulis query SQL
    secara langsung.
4.  Endpoint yang membutuhkan autentikasi harus menerima token pada
    header request.
5.  Gambar yang diunggah pengguna dikelola oleh backend melalui
    konfigurasi media Django.
6.  Fake Store API digunakan sebagai sumber data eksternal untuk produk
    dan Inspo yang diimpor ke database melalui backend.

## Link Figma

[OneNightFit - Figma
Design](https://www.figma.com/design/K646xfiXLzAk07bq81ZwJx/OneNightFit?node-id=0-1&t=YFX1KXFEy7eudGNm-1)

------------------------------------------------------------------------

# Dokumentasi REST API

## Autentikasi dan Konvensi

-   **Base URL lokal:** `http://localhost:8000`
-   **Base URL emulator Android:** `http://10.0.2.2:8000`
-   **Base URL production:**
    `https://kayla-alifah-one-night-fit.pws.cs.ui.ac.id`
-   **Autentikasi:** DRF Token Authentication.

Kirim header berikut pada endpoint yang membutuhkan login:

``` http
Authorization: Token <token>
```

Token didapatkan dari endpoint login atau signup.

### Keterangan Akses

  -----------------------------------------------------------------------
  Akses                               Keterangan
  ----------------------------------- -----------------------------------
  Publik                              Dapat diakses tanpa login.

  Baca publik                         Request `GET` dapat dilakukan tanpa
                                      login; metode lain membutuhkan
                                      login.

  Login                               Membutuhkan pengguna yang sudah
                                      login.

  Buyer                               Khusus pengguna dengan role Buyer
                                      (`buyer`).

  Seller                              Khusus pengguna dengan role Seller
                                      (`seller`).

  Pemilik                             Hanya pemilik data yang dapat
                                      melakukan operasi tersebut.
  -----------------------------------------------------------------------

### Prefix Endpoint

  Modul            Prefix
  ---------------- --------------------
  Authentication   `/api/v1/auth/`
  Cart             `/api/v1/cart/`
  Catalog          `/api/v1/catalog/`
  Inspo            `/api/v1/inspo/`

## Ringkasan Endpoint per Modul

Tabel berikut merangkum endpoint yang digunakan setiap modul beserta
fungsi masing-masing.

### 1. Authentication and User Dashboard

  -------------------------------------------------------------------------------------------
  Method            Endpoint                              Akses             Fungsi
  ----------------- ------------------------------------- ----------------- -----------------
  POST              `/api/v1/auth/token/`                 Publik            Login menggunakan
                                                                            endpoint bawaan
                                                                            DRF dan
                                                                            memperoleh token.

  POST              `/api/v1/auth/signup/`                Publik            Registrasi akun
                                                                            Buyer atau Seller
                                                                            dan langsung
                                                                            memperoleh token.

  POST              `/api/v1/auth/login/`                 Publik            Memvalidasi
                                                                            kredensial dan
                                                                            mengembalikan
                                                                            token serta
                                                                            profil pengguna.

  POST              `/api/v1/auth/logout/`                Login             Menghapus token
                                                                            aktif dan
                                                                            mengakhiri sesi
                                                                            autentikasi.

  GET               `/api/v1/auth/profile/`               Login             Mengambil
                                                                            informasi profil
                                                                            pengguna yang
                                                                            sedang login.

  POST / PATCH      `/api/v1/auth/profile/`               Login             Memperbarui
                                                                            informasi profil
                                                                            pengguna.

  POST              `/api/v1/auth/profile/password/`      Login             Mengubah password
                                                                            dan menerbitkan
                                                                            token baru.

  GET               `/api/v1/auth/profile/rentals/`       Buyer             Menampilkan
                                                                            riwayat penyewaan
                                                                            milik Buyer.

  GET               `/api/v1/auth/profile/shop-report/`   Seller            Menampilkan
                                                                            laporan toko
                                                                            milik Seller.
  -------------------------------------------------------------------------------------------

### 2. Product Catalog

  --------------------------------------------------------------------------------------------------------------
  Method            Endpoint                                                 Akses             Fungsi
  ----------------- -------------------------------------------------------- ----------------- -----------------
  GET / HEAD        `/api/v1/catalog/products/`                              Baca publik       Menampilkan
                                                                                               daftar produk;
                                                                                               mendukung filter
                                                                                               kategori dan
                                                                                               pencarian nama
                                                                                               atau kata kunci.

  POST              `/api/v1/catalog/products/`                              Seller            Menambahkan
                                                                                               produk baru ke
                                                                                               katalog.

  GET / HEAD        `/api/v1/catalog/products/<uuid:product_id>/`            Baca publik       Menampilkan
                                                                                               detail produk
                                                                                               berdasarkan ID.

  PUT / PATCH       `/api/v1/catalog/products/<uuid:product_id>/`            Seller pemilik    Memperbarui
                                                                                               informasi produk
                                                                                               milik Seller.

  DELETE            `/api/v1/catalog/products/<uuid:product_id>/`            Seller pemilik    Menghapus produk
                                                                                               milik Seller.

  POST              `/api/v1/catalog/products/<uuid:product_id>/wishlist/`   Login             Menambahkan atau
                                                                                               menghapus produk
                                                                                               dari wishlist
                                                                                               (toggle).
  --------------------------------------------------------------------------------------------------------------

### 3. Product Cart

  -------------------------------------------------------------------------------------------------------
  Method            Endpoint                                          Akses             Fungsi
  ----------------- ------------------------------------------------- ----------------- -----------------
  GET               `/api/v1/cart/`                                   Buyer             Menampilkan
                                                                                        ringkasan
                                                                                        keranjang dan
                                                                                        rekomendasi
                                                                                        produk.

  POST              `/api/v1/cart/items/`                             Buyer             Menambahkan
                                                                                        produk katalog ke
                                                                                        keranjang.

  PATCH             `/api/v1/cart/items/<uuid:product_id>/`           Buyer             Mengubah durasi
                                                                                        sewa dan/atau
                                                                                        status pilihan
                                                                                        produk di
                                                                                        keranjang.

  DELETE            `/api/v1/cart/items/<uuid:product_id>/`           Buyer             Menghapus produk
                                                                                        dari keranjang.

  POST              `/api/v1/cart/select-store/`                      Buyer             Memilih atau
                                                                                        membatalkan
                                                                                        pilihan seluruh
                                                                                        produk dari satu
                                                                                        toko.

  GET               `/api/v1/cart/checkout/`                          Buyer             Mengambil data
                                                                                        yang dibutuhkan
                                                                                        pada halaman
                                                                                        checkout, seperti
                                                                                        total, informasi
                                                                                        pengguna, opsi
                                                                                        pengiriman, dan
                                                                                        metode
                                                                                        pembayaran.

  POST              `/api/v1/cart/checkout/`                          Buyer             Memproses
                                                                                        checkout dan
                                                                                        membuat rental
                                                                                        berstatus
                                                                                        `pending`.

  GET               `/api/v1/cart/rentals/`                           Login             Menampilkan
                                                                                        daftar rental;
                                                                                        Buyer melihat
                                                                                        pesanannya dan
                                                                                        Seller melihat
                                                                                        rental atas
                                                                                        produknya.

  GET               `/api/v1/cart/rentals/report/`                    Seller            Menampilkan
                                                                                        laporan toko,
                                                                                        termasuk
                                                                                        pendapatan,
                                                                                        jumlah rental,
                                                                                        grafik bulanan,
                                                                                        item terlaris,
                                                                                        dan rental
                                                                                        terbaru.

  POST              `/api/v1/cart/rentals/<int:rental_id>/approve/`   Seller            Menyetujui rental
                                                                                        berstatus
                                                                                        `pending`.

  POST              `/api/v1/cart/rentals/<int:rental_id>/return/`    Pihak rental      Memperbarui
                                                                      terkait           status rental
                                                                                        menjadi
                                                                                        `returned`
                                                                                        setelah produk
                                                                                        dikembalikan.
  -------------------------------------------------------------------------------------------------------

### 4. Inspo

  ------------------------------------------------------------------------------------------------
  Method            Endpoint                                   Akses             Fungsi
  ----------------- ------------------------------------------ ----------------- -----------------
  GET               `/api/v1/inspo/posts/`                     Baca publik       Menampilkan feed
                                                                                 postingan dengan
                                                                                 filter kategori
                                                                                 dan pencarian.

  POST              `/api/v1/inspo/posts/`                     Login             Membuat postingan
                                                                                 melalui
                                                                                 serializer.

  GET               `/api/v1/inspo/posts/<int:pk>/`            Baca publik       Menampilkan
                                                                                 detail postingan,
                                                                                 hashtag,
                                                                                 kategori, waktu
                                                                                 pembuatan, status
                                                                                 tersimpan, dan
                                                                                 produk yang
                                                                                 ditandai.

  PUT / PATCH       `/api/v1/inspo/posts/<int:pk>/`            Pemilik post      Mengubah
                                                                                 postingan milik
                                                                                 pengguna.

  DELETE            `/api/v1/inspo/posts/<int:pk>/`            Pemilik post      Menghapus
                                                                                 postingan milik
                                                                                 pengguna.

  POST              `/api/v1/inspo/post/create/`               Login             Mengunggah
                                                                                 postingan baru
                                                                                 menggunakan
                                                                                 multipart
                                                                                 form-data.

  POST              `/api/v1/inspo/posts/<int:pk>/like/`       Login             Menambahkan atau
                                                                                 membatalkan like
                                                                                 pada postingan
                                                                                 (toggle).

  POST              `/api/v1/inspo/posts/<int:pk>/bookmark/`   Login             Menyimpan atau
                                                                                 menghapus
                                                                                 postingan dari
                                                                                 bookmark
                                                                                 (toggle).

  GET               `/api/v1/inspo/bookmarks/`                 Login             Menampilkan
                                                                                 daftar postingan
                                                                                 yang disimpan
                                                                                 pengguna.

  GET               `/api/v1/inspo/products/`                  Baca publik       Menampilkan
                                                                                 produk katalog
                                                                                 yang dapat
                                                                                 ditandai pada
                                                                                 form upload
                                                                                 Inspo.

  POST              `/api/v1/inspo/dev-login/`                 Publik            Login sementara
                                                                                 untuk
                                                                                 development.
                                                                                 Endpoint ini
                                                                                 ditujukan untuk
                                                                                 pengembangan dan
                                                                                 perlu ditinjau
                                                                                 sebelum
                                                                                 production.
  ------------------------------------------------------------------------------------------------

## Detail Request dan Response

### 1. Authentication

**Prefix:** `/api/v1/auth/`

  -----------------------------------------------------------------------------------------
  Method            Endpoint                 Request               Response dan Keterangan
  ----------------- ------------------------ --------------------- ------------------------
  POST              `token/`                 `username`,           `200` `{token}`. Login
                                             `password`            bawaan DRF
                                                                   (`obtain_auth_token`).

  POST              `signup/`                `username`*,          `201` berisi status,
                                             `password`*, `email`, pesan, token, username,
                                             `first_name`,         dan profil. `400` jika
                                             `last_name`, `role`   data tidak valid atau
                                             (`buyer`/`seller`),   username sudah dipakai.
                                             `shop_name` (wajib    
                                             untuk Seller),        
                                             `shop_description`    

  POST              `login/`                 `username`,           `200` berisi status,
                                             `password`            pesan, token, username,
                                                                   dan profil. `401` jika
                                                                   kredensial salah; `403`
                                                                   jika akun nonaktif.

  POST              `logout/`                \-                    `204`. Menghapus token
                                                                   yang digunakan.

  GET               `profile/`               \-                    `200` berisi profil
                                                                   pengguna aktif.

  POST / PATCH      `profile/`               Field parsial,        `200` jika berhasil;
                                             misalnya              `400` jika validasi
                                             `first_name`,         gagal.
                                             `last_name`,          
                                             `phone_number`, dan   
                                             `city`                

  POST              `profile/password/`      `old_password`,       `200` berisi pesan dan
                                             `new_password1`,      token baru; `400` jika
                                             `new_password2`       validasi password gagal.

  GET               `profile/rentals/`       \-                    `200` berisi jumlah dan
                                                                   riwayat rental Buyer;
                                                                   `403` jika bukan Buyer.

  GET               `profile/shop-report/`   \-                    `200` berisi nama toko
                                                                   dan laporan Seller;
                                                                   `403` jika bukan Seller.
  -----------------------------------------------------------------------------------------

Field pada objek `profile` (`ProfileSerializer`):

  -----------------------------------------------------------------------
  Field                               Keterangan
  ----------------------------------- -----------------------------------
  `username`, `email`                 Berasal dari user dan bersifat
                                      read-only.

  `first_name`, `last_name`           Dapat diubah melalui
                                      `PATCH profile/`.

  `display_name`, `initials`,         Field turunan dan read-only.
  `masked_phone`                      

  `favorite_style_labels`             Daftar label gaya favorit dan
                                      read-only.

  Field model Profile lainnya         Contohnya `role`, `phone_number`,
                                      `city`, `shop_name`, dan
                                      `shop_description`, sesuai
                                      `Meta.fields`.
  -----------------------------------------------------------------------

Request dapat dikirim sebagai JSON (`Content-Type: application/json`)
atau form-data.

### 2. Cart

**Prefix:** `/api/v1/cart/`

Endpoint keranjang dan checkout ditujukan untuk Buyer (`IsBuyer`).
Keranjang disimpan per pengguna di database.

  -----------------------------------------------------------------------------------------
  Endpoint                                  Request                 Response dan Keterangan
  ----------------------------------------- ----------------------- -----------------------
  `GET /`                                   \-                      `200` berisi ringkasan
                                                                    keranjang dan
                                                                    rekomendasi produk yang
                                                                    belum ada di keranjang.

  `POST items/`                             `product_id`\* (UUID),  `200` berisi keranjang;
                                            `days` (integer dengan  `400` jika data tidak
                                            batas `MIN_DAYS` dan    valid.
                                            `MAX_DAYS` di           
                                            `cart/services.py`;     
                                            default `MIN_DAYS`),    
                                            `size` (opsional: `S`,  
                                            `M`, `L`, `XL`)         

  `PATCH items/<uuid:product_id>/`          `days` dan/atau         `200` berisi keranjang;
                                            `selected` (boolean).   `400` jika data tidak
                                            Minimal satu field      valid.
                                            harus dikirim.          

  `DELETE items/<uuid:product_id>/`         \-                      `200` berisi keranjang
                                                                    terbaru.

  `POST select-store/`                      `store`\* (string,      `200` berisi keranjang
                                            maks. 100 karakter),    terbaru.
                                            `selected`\* (boolean)  

  `GET checkout/`                           \-                      `200` berisi data
                                                                    checkout, toko, total,
                                                                    `user_info`,
                                                                    `profile_complete`,
                                                                    `shipping_options`, dan
                                                                    `payment_methods`.

  `POST checkout/`                          `shipping`\* (objek     `201` berisi total dan
                                            berisi nilai string     daftar rental. `400`
                                            maks. 20 karakter) dan  jika profil belum
                                            `payment`\* (string     lengkap atau validasi
                                            maks. 20 karakter)      gagal; `409` jika
                                                                    produk baru saja disewa
                                                                    pengguna lain.

  `GET rentals/`                            \-                      `200` berisi daftar
                                                                    rental sesuai role
                                                                    pengguna.

  `GET rentals/report/`                     \-                      `200` berisi laporan
                                                                    toko Seller; `403` jika
                                                                    bukan Seller.

  `POST rentals/<int:rental_id>/approve/`   \-                      `200` berisi rental
                                                                    yang disetujui; `400`
                                                                    jika status bukan
                                                                    `pending`; `403` jika
                                                                    bukan Seller; `404`
                                                                    jika bukan produk
                                                                    miliknya.

  `POST rentals/<int:rental_id>/return/`    \-                      `200` berisi rental
                                                                    yang diperbarui; `400`
                                                                    jika status bukan
                                                                    `approved`; `403` jika
                                                                    pemanggil bukan pihak
                                                                    rental.
  -----------------------------------------------------------------------------------------

**Alur status rental:** `pending` → `approved` → `returned`.

Pada proses checkout, item yang berhasil dipesan dihapus dari keranjang
dan dicatat sebagai Rental dengan status `pending`. Profil pengguna
harus lengkap, termasuk nama, nomor telepon, dan kota.

### 3. Catalog

**Prefix:** `/api/v1/catalog/`

  ----------------------------------------------------------------------------------------------
  Method            Endpoint                                 Request           Response dan
                                                                               Keterangan
  ----------------- ---------------------------------------- ----------------- -----------------
  GET / HEAD        `products/`                              Query `category`  `200` daftar
                                                             (dapat berulang), produk. Produk
                                                             `name`, `q`       yang sedang
                                                                               disewa
                                                                               disembunyikan.
                                                                               Seller hanya
                                                                               melihat produknya
                                                                               sendiri. `name`
                                                                               mencari nama
                                                                               produk; `q`
                                                                               mencari nama dan
                                                                               deskripsi.

  POST              `products/`                              Field model       `201` produk
                                                             Product dan       baru; `400` jika
                                                             `image_source`    data tidak valid.
                                                             (`url` atau       Khusus Seller.
                                                             `upload`,         
                                                             opsional)         

  GET / HEAD        `products/<uuid:product_id>/`            \-                `200` detail
                                                                               produk; `404`
                                                                               jika tidak
                                                                               ditemukan.

  PUT / PATCH       `products/<uuid:product_id>/`            Field produk;     `200` produk yang
                                                             `PATCH` bersifat  diperbarui; `400`
                                                             parsial           jika data tidak
                                                                               valid; `403` jika
                                                                               bukan pemilik.

  DELETE            `products/<uuid:product_id>/`            \-                `204` jika
                                                                               berhasil; `403`
                                                                               jika bukan
                                                                               pemilik.

  POST              `products/<uuid:product_id>/wishlist/`   \-                `200` produk
                                                                               dengan status
                                                                               wishlist terbaru.
  ----------------------------------------------------------------------------------------------

Field pada respons produk (`ProductSerializer`):

  -----------------------------------------------------------------------
  Field                               Keterangan
  ----------------------------------- -----------------------------------
  `seller`                            Username penjual (read-only).

  `seller_display`                    Nama penjual yang ditampilkan
                                      (read-only).

  `image_src`                         URL gambar yang digunakan
                                      (read-only).

  `category_display`, `size_display`  Label kategori dan ukuran
                                      (read-only).

  `average_rating`, `rating_count`    Rata-rata dan jumlah rating
                                      (read-only).

  `is_wishlisted`, `is_in_cart`,      Status produk terhadap pengguna
  `is_owner`                          yang sedang login.

  `wishlisted_by`                     Daftar ID pengguna yang memasukkan
                                      produk ke wishlist (read-only).

  `image_source`                      Write-only: `url` atau `upload`,
                                      untuk menentukan sumber gambar saat
                                      membuat atau mengubah produk.
  -----------------------------------------------------------------------

**Catatan:** Daftar field input produk selain field yang disebutkan di
atas mengikuti model `Product` dan `ProductSerializer` pada backend.

### 4. Inspo

**Prefix:** `/api/v1/inspo/`

Pada respons post, `id` merupakan `Post.pk`. Field `kind` bernilai
`user` (postingan buatan pengguna) atau `api` (produk dari Fake Store
API). Respons juga dapat memuat `is_owner`, `liked`, dan `like_count`
sesuai pengguna yang sedang login.

  -------------------------------------------------------------------------------------------------
  Method            Endpoint                     Request           Response dan Keterangan
  ----------------- ---------------------------- ----------------- --------------------------------
  GET               `posts/`                     Query `kategori`  `200` daftar post. Mendukung
                                                 (`Terbaru`,       filter kategori dan pencarian
                                                 `Terpopuler`,     judul/caption. `Terpopuler`
                                                 `Women`, `Man`,   diurutkan berdasarkan jumlah
                                                 `Jewelery`,       like.
                                                 `Electronics`)    
                                                 dan `q`           

  POST              `posts/`                     Data post         `201` post baru. Membuat post
                                                                   melalui serializer. Untuk upload
                                                                   dari aplikasi, gunakan
                                                                   `post/create/`.

  GET               `posts/<int:pk>/`            \-                `200` detail post, termasuk
                                                                   `hashtags`, `categories`,
                                                                   `created_at`, `saved`, dan
                                                                   `products`.

  PUT / PATCH       `posts/<int:pk>/`            `title`,          `200` detail post; `400` jika
                                                 `caption`,        validasi gagal; `404` jika post
                                                 `image`           bukan milik pengguna.
                                                 (opsional),       
                                                 `kategori`,       
                                                 `hashtags`,       
                                                 `product_ids`     
                                                 (dipisahkan koma) 

  DELETE            `posts/<int:pk>/`            \-                `204` jika berhasil; `404` jika
                                                                   post bukan milik pengguna.

  POST              `post/create/`               Multipart:        `201` berisi ID post; `400` jika
                                                 `title`*,         data tidak valid.
                                                 `image`*          
                                                 (JPG/PNG, maks. 5 
                                                 MB), `caption`    
                                                 (maks. 300),      
                                                 `kategori`,       
                                                 `hashtags` (maks. 
                                                 5), `product_ids` 
                                                 (maks. 10 UUID)   

  POST              `posts/<int:pk>/like/`       \-                `200` `{liked, count}`. Menambah
                                                                   atau membatalkan like.

  POST              `posts/<int:pk>/bookmark/`   \-                `200` `{saved}`. Menyimpan atau
                                                                   menghapus bookmark.

  GET               `bookmarks/`                 \-                `200` daftar post yang disimpan
                                                                   pengguna, diurutkan dari yang
                                                                   terbaru disimpan.

  GET               `products/`                  \-                `200` daftar produk katalog
                                                                   dengan field
                                                                   `{id, name, price, image_url}`
                                                                   untuk ditandai pada form upload.

  POST              `dev-login/`                 `username`,       `200` `{token}`. Endpoint
                                                 `password`        sementara untuk development dan
                                                                   perlu ditinjau sebelum
                                                                   production.
  -------------------------------------------------------------------------------------------------

## Format Error Umum

  -----------------------------------------------------------------------
  Status                              Arti
  ----------------------------------- -----------------------------------
  `400`                               Data tidak valid. Respons dapat
                                      memuat `message`, `error`,
                                      `errors`, atau detail validasi DRF.

  `401`                               Token tidak ada atau tidak valid.

  `403`                               Role tidak sesuai atau pengguna
                                      bukan pemilik data.

  `404`                               Data tidak ditemukan.

  `409`                               Konflik, misalnya produk sudah
                                      disewa pengguna lain saat checkout.
  -----------------------------------------------------------------------

## Contoh Pemakaian API

### Login

``` bash
curl -X POST http://localhost:8000/api/v1/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{"username": "tester", "password": "tester12345"}'
```

### Feed Inspo dengan Pencarian

``` bash
curl "http://localhost:8000/api/v1/inspo/posts/?kategori=Women&q=dress"
```

### Toggle Like

``` bash
curl -X POST http://localhost:8000/api/v1/inspo/posts/37/like/ \
  -H "Authorization: Token <token>"
```

# AI Disclosure

## AI Disclosure: Flutter APK dan Backend Django

### 1. Alat AI yang Digunakan

- ChatGPT sebagai AI assistant.
- Claude sebagai AI assistant.

### 2. Fokus Bantuan AI

AI digunakan sebagai pendukung proses pengembangan aplikasi mobile Flutter
yang dikompilasi menjadi APK dan backend Django yang menyediakan REST API.
Bantuan AI mencakup:

- **Flutter dan APK:** penyusunan struktur `lib/`, model, service HTTP, autentikasi token, konfigurasi environment, serta panduan build APK dengan `flutter build apk`.
- **Integrasi Flutter–Django:** penentuan base URL untuk lokal, emulator
  Android, dan deployment; format request/response JSON; serta diagnosis
  masalah koneksi, autentikasi, dan status HTTP.
- **Backend Django:** penyusunan model, migrasi, endpoint Django REST
  Framework, serializer, permission berbasis role, Token Authentication,
  validasi, serta format respons error.
- **Persistensi data dan deployment:** pemahaman migrasi Django, penggunaan
  SQLite melalui Django ORM, konfigurasi environment, dan deployment backend
  ke PWS tanpa menulis query SQL secara langsung.
- **Pengujian dan dokumentasi:** penyusunan skenario uji, pemeriksaan endpoint,
  debugging, README, dan dokumentasi API.

AI tidak digunakan untuk menggantikan proses pengembangan. Kode yang
dihasilkan atau disarankan AI ditinjau, disesuaikan, diuji, dan diintegrasikan
oleh anggota kelompok.

### 3. Strategi Prompting

- Memberikan konteks berupa struktur proyek Flutter dan Django, potongan kode,
  pesan error, serta kebutuhan fitur.
- Menggunakan percakapan bertahap untuk memperbaiki bug pada APK, REST API,
  autentikasi, database, dan deployment.
- Meminta langkah verifikasi melalui `flutter analyze`, pengujian endpoint,
  `python manage.py test`, dan uji manual pada APK.

### 4. Evaluasi Kritis terhadap Penggunaan AI

AI digunakan sebagai alat bantu untuk memahami konsep, mengeksplorasi
alternatif implementasi, menelusuri error, dan menyusun dokumentasi. AI tidak
digunakan sebagai pengganti proses analisis dan pengembangan. Setiap saran
tetap harus dicocokkan dengan struktur proyek Flutter dan Django yang benar-
benar tersedia.

Dalam pengembangan Flutter, AI membantu menyusun model data, service HTTP,
halaman, widget, navigasi, autentikasi token, konfigurasi base URL, serta
langkah build APK. Namun, saran AI dapat menggunakan nama file, package,
method, atau pola arsitektur yang berbeda dari proyek ini. Karena itu, kode
yang disarankan tidak langsung ditempel seluruhnya. Kode diperiksa kembali
terhadap import, tipe data, endpoint, state widget, dan perilaku aplikasi pada
Android sebelum digunakan.

Dalam pengembangan backend Django, AI membantu menjelaskan model, migration,
URL, view, serializer, permission, Django REST Framework, dan alur request
serta response. AI juga dapat mengasumsikan field, endpoint, atau konfigurasi
yang belum tentu ada. Saran tersebut harus divalidasi terhadap model Django,
database, aturan role Buyer/Seller, dan kontrak API yang dipakai aplikasi
Flutter.

Proyek ini menggunakan Django ORM untuk mengakses SQLite saat lokal dan
PostgreSQL saat production. Aplikasi tidak menulis query SQL secara langsung.
Oleh sebab itu, saran AI yang menggunakan SQL mentah atau mengasumsikan
database lain tidak diterapkan begitu saja. Solusi disesuaikan ke query Django
ORM, migration bawaan Django, dan konfigurasi yang benar-benar digunakan pada
backend.

Proses verifikasi dilakukan melalui `flutter analyze`, pengujian endpoint,
`python manage.py test`, pemeriksaan migration, uji manual pada emulator atau
perangkat Android, serta build APK. Jika terjadi perbedaan antara hasil build,
respons backend, dan dokumentasi, anggota kelompok memeriksa log serta kode
sumber untuk menentukan penyebabnya sebelum mengambil keputusan.

AI juga tidak dapat menjamin bahwa seluruh saran sudah aman, efisien, atau
sesuai kebutuhan pengguna. Aspek seperti validasi input, token autentikasi,
permission, kepemilikan data, status rental, error handling, dan kompatibilitas
base URL tetap ditinjau secara manual. Pengujian, debugging, review perubahan,
keputusan teknis, dan proses rilis APK dilakukan oleh anggota kelompok.

Dengan demikian, AI berperan sebagai pendukung pembelajaran dan produktivitas
dalam pembuatan APK Flutter serta backend Django. Implementasi akhir adalah
hasil adaptasi, pengujian, dan tanggung jawab anggota kelompok, bukan keluaran
AI yang digunakan tanpa pemeriksaan.
