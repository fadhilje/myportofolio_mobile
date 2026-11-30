# myportofolio_mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


# Tugas 7
## Pertanyaan Relatif
### 1. Jelaskan apa yang dimaksud dengan widget tree pada Flutter dan bagaimana hubungan induk-anak (parent-child) bekerja antar-widget!
Di Flutter, hampir semuanya adalah widget: teks, tombol, jarak (padding), tata letak, bahkan aplikasinya sendiri. Widget-widget ini tidak berdiri sendiri, tapi saling dibungkus satu sama lain sehingga membentuk struktur seperti pohon. Struktur inilah yang disebut **widget tree**. Puncaknya adalah widget root, lalu bercabang ke widget-widget di dalamnya sampai ke widget paling ujung seperti `Text` atau `Icon`.
 
Hubungan antarwidget di dalam pohon ini disebut **parent-child**. Widget yang membungkus disebut *parent*, dan widget yang dibungkus disebut *child*. Parent menentukan ruang dan batasan ukuran yang boleh dipakai child-nya, lalu child menentukan ukurannya sendiri di dalam batasan itu. Kalau widget hanya bisa punya satu anak, kita pakai properti `child` (contohnya `Padding`, `Center`, `Container`). Kalau bisa punya banyak anak, kita pakai `children` (contohnya `Column`, `Row`, `GridView`).
 
Gambaran widget tree di proyek ini kurang lebih seperti ini:
 
```
MaterialApp
└── MyHomePage
    └── Scaffold
        ├── AppBar
        │   └── Text
        └── SingleChildScrollView
            └── Padding
                └── Column
                    ├── Row
                    │   ├── InfoCard (NPM)
                    │   ├── InfoCard (Name)
                    │   └── InfoCard (Class)
                    ├── SizedBox
                    └── Center
                        └── Column
                            ├── Padding → Text
                            └── GridView
                                └── ItemCard (x5)
```
 
Jadi `Column` yang paling atas adalah parent dari `Row`, `SizedBox`, dan `Center`. Di sisi lain, `Row` adalah child dari `Column` tadi, sekaligus parent dari tiga `InfoCard`. Satu widget bisa jadi parent dan child sekaligus, tergantung dilihat dari sisi mana.

### 2. Sebutkan semua widget yang kamu gunakan dalam proyek ini dan jelaskan fungsinya masing-masing!
**Di `main.dart`:**
 
- `MyApp`: widget root buatan sendiri (`StatelessWidget`) yang tugasnya membangun `MaterialApp`.
- `MaterialApp`: pembungkus utama aplikasi. Di sinilah tema, judul, dan halaman awal (`home`) diatur.
**Di `menu.dart`:**
 
- `MyHomePage`: halaman utama aplikasi, tempat semua tampilan disusun.
- `Scaffold`: kerangka dasar sebuah halaman. Dia menyediakan tempat untuk `AppBar`, isi halaman (`body`), dan juga tempat `SnackBar` muncul.
- `AppBar`: bar di bagian atas yang berisi judul "MyPortfolio".
- `Text`: untuk menampilkan tulisan, mulai dari judul, NPM, nama, kelas, sampai nama tombol.
- `SingleChildScrollView`: supaya halaman bisa di-scroll. Tanpa ini, kalau isinya lebih tinggi dari layar akan muncul error *bottom overflow*.
- `Padding`: memberi jarak kosong di sekeliling widget.
- `Column`: menyusun widget secara vertikal, dari atas ke bawah.
- `Row`: menyusun widget secara horizontal. Di sini dipakai untuk menjajarkan tiga `InfoCard`.
- `SizedBox`: kotak kosong dengan ukuran tertentu, dipakai sebagai spasi antarbagian.
- `Center`: menaruh widget di tengah.
- `GridView.count`: menampilkan item dalam bentuk kisi dengan jumlah kolom tetap. Di sini ada 3 kolom untuk tombol-tombol menu.
- `InfoCard`: widget buatan sendiri untuk menampilkan satu informasi profil (judul dan isinya).
- `Card`: kartu dengan sedikit bayangan, dipakai sebagai dasar tampilan `InfoCard`.
- `Container`: kotak serbaguna yang dipakai untuk mengatur lebar dan padding di dalam kartu.
- `ItemCard`: widget buatan sendiri untuk satu tombol menu, lengkap dengan ikon, teks, dan warna.
- `Material`: permukaan bergaya Material Design. Dipakai untuk memberi warna latar dan sudut membulat pada tombol.
- `InkWell`: membuat sebuah area bisa ditekan (`onTap`) dan memberi efek percikan saat disentuh.
- `Icon`: menampilkan ikon pada tiap tombol.
- `SnackBar`: pesan singkat yang muncul di bawah layar setelah tombol ditekan. Cara memunculkannya lewat `ScaffoldMessenger`.

### 3. Apa fungsi dari widget MaterialApp? Jelaskan mengapa widget ini umumnya digunakan sebagai root widget pada aplikasi Flutter!
`MaterialApp` adalah widget yang menyiapkan fondasi aplikasi dengan gaya **Material Design**. Beberapa hal yang diurus olehnya:
 
- **Tema (`theme`)**: warna dan gaya seluruh aplikasi diatur sekali di sini. Di proyek ini kita memakai `ColorScheme.fromSeed` dengan warna dasar indigo.
- **Halaman awal (`home`)**: menentukan halaman pertama yang tampil, yaitu `MyHomePage`.
- **Navigasi**: menyediakan `Navigator` untuk pindah antarhalaman.
- **Judul aplikasi (`title`)**: nama aplikasi yang dikenali oleh sistem.
- **Layanan pendukung**: seperti `MediaQuery` dan `ScaffoldMessenger`, yang dibutuhkan widget lain di bawahnya.
Alasan `MaterialApp` biasanya ditaruh paling atas adalah karena widget-widget Material seperti `Scaffold`, `AppBar`, dan `SnackBar` bergantung pada hal-hal yang disediakan olehnya, terutama tema dan layanan di atas. Kalau ditaruh di puncak, semua halaman otomatis memakai tema yang sama, jadi tampilannya konsisten dan kita tidak perlu mengatur ulang di setiap halaman.

### 4. Jelaskan perbedaan antara StatelessWidget dan StatefulWidget! Kapan kita sebaiknya memilih StatelessWidget dan kapan harus menggunakan StatefulWidget?
Perbedaan paling mendasar ada di **state**, yaitu data yang bisa berubah selama aplikasi berjalan.
 
`StatelessWidget` tidak menyimpan state. Tampilannya hanya ditentukan oleh data yang diberikan lewat constructor, jadi kalau datanya sama, hasilnya selalu sama. Cukup satu class dengan method `build()`.
 
`StatefulWidget` menyimpan state yang bisa berubah. Ketika state berubah (lewat `setState()`), Flutter membangun ulang tampilannya. Strukturnya terdiri dari dua class: widget-nya dan class `State`-nya.
 
**Kapan pakai `StatelessWidget`?** Saat tampilan tidak perlu berubah dengan sendirinya. Di proyek ini, `MyHomePage`, `InfoCard`, dan `ItemCard` semuanya stateless karena data NPM, nama, kelas, dan daftar tombolnya tetap.
 
**Kapan pakai `StatefulWidget`?** Saat tampilan perlu berubah karena interaksi atau data baru. Contohnya counter yang angkanya bertambah, checkbox yang dicentang, isian form, atau data yang baru dimuat dari internet.

### 5. Apa itu BuildContext dan mengapa penting di Flutter? Bagaimana penggunaannya di dalam metode build?
`BuildContext` menunjukkan **posisi sebuah widget di dalam widget tree**. Lewat `context` ini, sebuah widget bisa "bertanya ke atas" untuk mengambil informasi dari widget induknya, seperti tema, ukuran layar, atau `ScaffoldMessenger`.
 
Itulah kenapa dia penting: tanpa `BuildContext`, widget tidak punya cara untuk tahu apa yang ada di sekitarnya di dalam tree.
 
Di method `build(BuildContext context)`, kita memakainya dengan pola `Something.of(context)`, yang artinya "cari `Something` terdekat di atas widget ini". Contoh di proyek ini:
 
```dart
// Mengambil warna utama dari tema yang diatur di MaterialApp
backgroundColor: Theme.of(context).colorScheme.primary,
 
// Mengambil lebar layar untuk menentukan lebar InfoCard
width: MediaQuery.of(context).size.width / 3.5,
 
// Mengambil ScaffoldMessenger terdekat untuk menampilkan SnackBar
ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text("Kamu telah menekan tombol ${item.name}!")));
```

### 6. Jelaskan konsep hot reload di Flutter dan apa perbedaannya dengan hot restart! Kapan kita tidak bisa hanya mengandalkan hot reload dan harus melakukan hot restart atau full restart?
**Hot reload** memasukkan perubahan kode terbaru ke aplikasi yang sedang jalan, tanpa mengulang dari awal. Yang paling enak, **state tetap tersimpan**. Misalnya kita sedang ada di halaman tertentu atau angka counter sudah 10, semuanya tetap sama setelah reload. Prosesnya sangat cepat, dan di terminal dipicu dengan tombol `r`.
 
**Hot restart** menjalankan ulang aplikasi dari awal (`main()` dipanggil lagi), jadi **semua state kembali ke kondisi awal**. Lebih lambat dari hot reload, tapi masih jauh lebih cepat daripada menjalankan ulang total. Di terminal dipicu dengan `R` (huruf besar).
 
**Kapan hot reload saja tidak cukup?**
 
Perlu **hot restart** kalau kita mengubah hal-hal yang cuma dijalankan sekali di awal, misalnya:
 
- isi `main()`,
- nilai awal variabel global atau `static`,
- isi `initState()`,
- struktur class, seperti mengubah `StatelessWidget` jadi `StatefulWidget`.
Perlu **full restart** (stop, lalu `flutter run` lagi) kalau kita mengubah hal-hal di luar kode Dart biasa, misalnya:
 
- menambah atau mengubah dependency di `pubspec.yaml`,
- menambah asset atau font,
- mengubah kode native atau konfigurasi platform, seperti `AndroidManifest.xml`.
Kalau tampilan terasa tidak sesuai dengan kode terbaru setelah hot reload, coba hot restart dulu sebelum mencari masalah di tempat lain.

## AI Disclosure
Di tugas Kali ini saya tidak menggunakan GenAI apapun. Di tugas ini, saya hanya berpedoman pada tutorial yang telah di sediakan.

# Tugas 8
## Pertanyaan Relatif
### 1. Jelaskan perbedaan antara `Navigator.push()`, `Navigator.pushReplacement()`, dan `Navigator.pop()`. Metode apa yang digunakan untuk membuka formulir dari kartu aksi? Jelaskan juga bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama.

Navigator mengelola halaman seperti stack. `push()` menaruh halaman baru di atas halaman saat ini sehingga halaman sebelumnya masih bisa dikembalikan dengan back. `pushReplacement()` mengganti halaman saat ini dengan halaman baru, sehingga halaman lama dihapus dari stack dan tidak bisa dikembalikan. `pop()` membuang halaman paling atas dan kembali ke halaman sebelumnya, sama seperti tombol back.

Formulir dari kartu aksi dibuka dengan `Navigator.push()` yang dipicu di onTap kartu saat `item.name == "Tambah Proyek"`. Halaman form ditumpuk di atas Home dan Home tidak dibuang, jadi pengguna masih bisa kembali dengan tombol back (`pop()`). Pada drawer, opsi Home memanggil `Navigator.pushReplacement()` ke MyHomePage, sehingga halaman yang sedang tampil diganti dengan halaman utama dan dihapus dari stack. Dengan begitu pengguna kembali ke Home tanpa menumpuk halaman setiap berpindah lewat drawer.

### 2. Bagaimana susunan `Scaffold`, `AppBar`, dan `Drawer` membantu menjaga struktur halaman tetap konsisten? Berikan satu contoh penggunaan warna tema portofolio di lebih dari satu halaman.

`Scaffold` berfungsi sebagai kerangka dasar halaman dengan slot yang tetap: `AppBar` di bagian atas untuk judul halaman, `Drawer` di sisi kiri untuk menu navigasi, dan body untuk isi halaman. Karena setiap halaman (Home, form Proyek, form Pendidikan) memakai susunan yang sama dan hanya mengganti isi body, posisi judul, tombol menu, dan navigasinya selalu konsisten. LeftDrawer juga dibuat sebagai widget terpisah sehingga cukup ditulis sekali dan dipakai ulang di semua halaman, jadi pengguna tidak perlu belajar ulang tata letak setiap berpindah halaman.

Contoh penggunaan warna tema portofolio: warna indigo yang didefinisikan sebagai `seedColor` di `main.dart` dipakai pada `AppBar` halaman Home (lewat `Theme.of(context).colorScheme.primary`) dan juga pada `AppBar` serta tombol Simpan di halaman form Proyek (`Colors.indigo`). Dengan begitu identitas visual aplikasi tetap seragam di lebih dari satu halaman.

### 3. Mengapa tata letak tersebut dipilih untuk formulir? Jelaskan peran widget pengatur jarak dan widget penggulir ketika ruang layar terbatas.
Formulir disusun secara vertikal menggunakan `Column` karena urutan baca dari atas ke bawah terasa natural bagi pengguna. Setiap field punya label yang jelas sehingga pengguna lebih mudah memahami data apa yang harus diisi dan tidak mudah bingung. Setiap field dibungkus `Padding` agar ada jarak antar field dan jarak dari tepi layar, sehingga tampilan tidak menempel, lebih mudah dibaca, dan lebih mudah disentuh.

Seluruh isi form dibungkus `SingleChildScrollView` karena ruang layar terbatas, terutama saat keyboard muncul dan area tampilan menyusut. Dengan widget ini, konten tetap bisa digeser sehingga semua field dan tombol Simpan tetap terjangkau. Tanpa `SingleChildScrollView`, field di bagian bawah bisa tertutup keyboard sehingga pengguna tidak bisa melihat apa yang diketik, dan Flutter dapat menampilkan error overflow karena konten lebih tinggi dari ruang yang tersedia. Jadi `Padding` mengatur kelegaan tata letak, sedangkan `SingleChildScrollView` memastikan seluruh konten tetap dapat dijangkau di layar kecil.

### 4. Apa peran `GlobalKey<FormState>`, `validator`, dan `validate()` saat tombol Simpan ditekan? Berikan satu contoh nilai yang ditolak oleh validasi dan jelaskan mengapa memilih jenis input atau papan ketik saja belum cukup.
`GlobalKey<FormState>` dipasang pada widget Form sebagai penghubung, sehingga tombol Simpan yang berada di luar field dapat mengakses state form melalui `_formKey`.`currentState` dan memanggil `validate()`. `validator` adalah fungsi pada setiap field yang memeriksa isi input dan mengembalikan `null` jika valid atau teks pesan error jika tidak valid. Saat tombol Simpan ditekan, `validate()` menjalankan semua `validator`, menampilkan pesan `error` pada field yang gagal, dan mengembalikan `true` hanya jika semua field lolos. Karena itu dialog sukses hanya muncul jika `validate()` bernilai `true`.

Contoh nilai yang ditolak adalah Nama Proyek yang dikosongkan atau hanya berisi spasi (" "), karena validator memeriksa isi dengan `trim()` sehingga muncul pesan "Nama proyek tidak boleh kosong".

Memilih jenis input atau papan ketik saja belum cukup karena keyboard hanya mempermudah pengguna mengetik jenis data tertentu, misalnya keyboard angka, tetapi tidak membatasi isi yang diterima. Keyboard tidak dapat memaksa field wajib diisi, tidak dapat memeriksa apakah nilainya masuk akal (misalnya IPK 9.5), dan tidak dapat mencegah input dari paste atau keyboard fisik. `Validator` yang benar-benar menolak data yang tidak sesuai sebelum data diproses.

## AI Disclosure
Dalam pengerjaan tugas ini, saya menggunakan Claude (free plan) sebagai alat bantu saya untuk membantu saya men debug kode saya yg terjadi error, lalu brainstorming dan menjelaskan konsep terkait pertanyaan dan membantu saya dalam merapikan susunan kalimat jawaban saya, pemahaman akhir, pengecekan terhadap kode saya sendiri, dan keputusan isi jawaban tetap saya lakukan sendiri. Berikut adalah link claude yg saya gunakan:
`https://claude.ai/share/e56aedc0-a1a4-402d-90f9-7dcd306970b8`

# Tugas 9
## Pertanyaan Reflektif
 
### 1. Mengapa kita menggunakan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` alih-alih mengirim objek `Map<String, dynamic>` mentah langsung dari *widget*? Jelaskan satu *bug* yang dicegah atau dapat dicegah oleh pendekatan ini pada model bagianmu.
 
Intinya, dengan dua anotasi ini komunikasi antara Flutter dan Django lewat objek model yang jelas tipenya, bukan lewat `Map` yang isinya bebas ditulis apa saja.
 
Django REST Framework secara default memakai penamaan **snake_case** di JSON (misalnya `start_date`), sedangkan di Dart kita menulis variabel dengan **camelCase** (`startDate`). `fieldRename: FieldRename.snake` yang mengurus konversi ini otomatis, jadi kita tidak perlu menulis nama key satu per satu. Lalu `@JsonKey(includeToJson: false)` dipakai untuk field yang sifatnya cuma dibaca dari server, seperti `id`, jumlah star, atau pemilik data. Field itu tetap ikut dibaca waktu `fromJson`, tapi tidak ikut dikirim balik waktu `toJson`.
 
Kalau `Map` mentah dikirim langsung dari widget, nama key harus diketik manual di banyak tempat. Salah ketik atau salah gaya penamaan tidak akan ketahuan saat compile, baru ketahuan (atau malah tidak ketahuan sama sekali) setelah aplikasi jalan.
 
Contoh *bug* yang bisa dicegah: widget mengirim `{'startDate': '2026-01-01'}`, padahal serializer di Django menunggu `start_date`. Hasilnya Django menganggap field itu tidak dikirim. Kalau field-nya wajib, respons-nya 400 dengan pesan *This field is required*, dan kita bisa bingung kenapa padahal datanya sudah diisi. Yang lebih parah, kalau field-nya opsional, nilainya diam-diam diabaikan dan data tersimpan kosong tanpa ada error sama sekali. Dengan model, nama key cukup ditentukan sekali di class dan dikonversi otomatis oleh `toJson()`, jadi kesalahan seperti ini hampir tidak mungkin terjadi. Ditambah `includeToJson: false`, field seperti jumlah star juga tidak ikut terkirim dari sisi Flutter, sehingga nilai yang seharusnya hanya diatur server tidak sengaja ikut dikirim oleh klien.
 
### 2. Mengapa `Future` yang diteruskan ke `FutureBuilder` harus diinisialisasi di dalam `initState()` alih-alih langsung di dalam `build()`, dan mengapa `ApiClient` sebaiknya melempar `ApiException` daripada mengembalikan `null` pada respons HTTP non-2xx?
 
Alasan pertama berkaitan dengan seberapa sering `build()` dipanggil. Method ini bisa dijalankan berkali-kali tanpa kita sadari, misalnya waktu `setState()` dipanggil, layar diputar, keyboard muncul, atau widget induknya ikut rebuild. Kalau `Future` dibuat langsung di `build()`, setiap rebuild akan membuat `Future` baru, artinya request ke API dikirim ulang setiap kali. Akibatnya `FutureBuilder` kembali ke status *loading* terus, tampilan jadi berkedip, dan server dapat request yang tidak perlu. Lebih buruk lagi kalau hasil request itu memicu `setState()`, bisa terjadi perulangan yang tidak berhenti. `initState()` hanya dipanggil **sekali** saat widget pertama kali dibuat, jadi `Future`-nya cukup dibuat sekali lalu disimpan di variabel, dan rebuild berikutnya memakai `Future` yang sama.
 
Alasan kedua, `null` itu terlalu ambigu. Kalau `ApiClient` mengembalikan `null` untuk respons non-2xx, UI tidak bisa membedakan apakah datanya memang kosong, tokennya salah (401), tidak punya izin (403), datanya tidak ada (404), validasinya gagal (400), atau servernya error (500). Selain itu, `FutureBuilder` menganggap `null` sebagai hasil yang berhasil, jadi error-nya hilang begitu saja dan baru muncul belakangan sebagai *null pointer* di tempat yang tidak ada hubungannya. Dengan melempar `ApiException` yang membawa status code dan pesan dari server, `FutureBuilder` bisa menangkapnya lewat `snapshot.hasError`, dan UI bisa menampilkan pesan yang sesuai, misalnya error validasi dari DRF atau pesan izin ditolak lewat toast.
 
### 3. Bandingkan `SessionAuthentication` milik Django (dari Tutorial 04/07) dengan `TokenAuthentication` milik DRF (dari Tutorial 10). Mengapa `myportfolio_mobile` menggunakan `TokenAuthentication` sementara `SessionAuthentication` tetap diaktifkan pada *backend* Django?
 
Perbedaan dasarnya ada di cara server mengenali siapa yang mengirim request.
 
`SessionAuthentication` memakai **cookie sesi** (`sessionid`). Setelah login, server menyimpan sesi dan browser otomatis mengirim cookie itu di setiap request. Karena cookie dikirim otomatis oleh browser, ada risiko CSRF, jadi untuk request yang mengubah data (POST, PUT, PATCH, DELETE) Django mewajibkan header `X-CSRFToken`. Itulah kenapa di halaman web kita harus menyertakan token CSRF setiap kali memakai `fetch()`.
 
`TokenAuthentication` memakai **token** yang dikirim lewat header `Authorization: Token <token>`. Token ini dibuat sekali saat login, disimpan di database server, dan disimpan juga di sisi aplikasi. Karena token harus ditempel secara sengaja di setiap request dan tidak dikirim otomatis, tidak ada masalah CSRF di sini.
 
Alasan aplikasi mobile memakai token: aplikasi Flutter tidak punya mekanisme cookie dan sesi seperti browser. Kalau dipaksa pakai sesi, kita harus mengatur sendiri penyimpanan cookie dan token CSRF, yang ribet dan gampang salah. Dengan token, cukup simpan satu string setelah login lalu tempel di header setiap request.
 
Sementara itu `SessionAuthentication` tetap diaktifkan karena backend Django ini tidak hanya melayani aplikasi mobile. Situs web portfolio-nya masih memakai login berbasis sesi (halaman login, admin panel, dan `fetch()` dari halaman web yang memakai cookie dan CSRF). Kalau sesi dimatikan, semua itu rusak. Dengan mengaktifkan keduanya, satu API yang sama bisa dipakai oleh web (lewat sesi) dan mobile (lewat token).
 
### 4. Jelaskan peran *job* `build` (`very_good_workflows`) dan `build_apk` dalam *pipeline* `.github/workflows/main.yaml` milikmu (termasuk pemeriksaan apa saja yang dijalankan `very_good_workflows` di balik layar). Mengapa berkas `*.g.dart` dimasukkan ke `.gitignore` meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi?
 
**Job `build`** adalah tahap pemeriksaan kualitas kode. Job ini memanggil *reusable workflow* dari `very_good_workflows`, jadi kita tidak perlu menulis langkah-langkahnya sendiri. Di balik layar, workflow itu kurang lebih menjalankan:
 
- menyiapkan Flutter di mesin CI lalu mengunduh dependency (`flutter pub get`),
- mengecek format kode (`dart format --set-exit-if-changed`), jadi kalau ada kode yang formatnya belum rapi, job langsung gagal,
- menganalisis kode (`flutter analyze`) untuk mencari error dan peringatan lint,
- menjalankan test dengan coverage,
- mengecek apakah coverage test memenuhi batas minimal.
Kalau salah satu tahap itu gagal, job `build` merah dan kita tahu ada yang perlu dibenahi sebelum kode digabung.
 
**Job `build_apk`** adalah tahap membangun aplikasinya. Job ini menyiapkan Java dan Flutter, mengunduh dependency, meng-*generate* file `*.g.dart`, lalu menjalankan `flutter build apk` untuk membuat file APK. Hasilnya diunggah sebagai artifact supaya bisa diunduh dan dicoba di HP. Job ini sebaiknya dijalankan setelah `build` lolos, jadi kita tidak membuang waktu membangun APK dari kode yang sebenarnya belum lulus pemeriksaan.
 
**Soal `*.g.dart` di `.gitignore`:** file `*.g.dart` dihasilkan otomatis oleh `build_runner` dari anotasi `json_serializable` yang kita tulis di model. Karena isinya turunan dari kode sumber, tidak perlu disimpan di repository. Kalau ikut di-commit, hasilnya gampang tidak sinkron dengan model yang sudah diubah, membuat diff jadi penuh baris yang tidak penting, dan sering memicu konflik saat merge.
 
Lalu kenapa CI tetap bisa jalan? Karena CI selalu mulai dari *checkout* yang bersih, file `*.g.dart` memang belum ada di sana. Makanya sebelum `flutter analyze` dan `flutter build apk`, ada langkah yang menjalankan `dart run build_runner build` supaya file-nya dibuat ulang di mesin CI. Jadi file itu tidak disimpan di Git, tapi tetap tersedia saat dibutuhkan karena dibuat ulang setiap kali pipeline berjalan.

## AI Disclosure
Dalam pengerjaan tugas 9 ini saya menggunakan Gen AI seperti Claude, saya meminta bantuan Claude dalam membantu saya untuk menjelaskan dan mendeskripsi kan apa yg saya bingung kan terkait Pertanyaan Relatif, saya meminta bantuan Claude untuk membantu saya memperbaiki kodingan saya yg Error, membantu saya untuk mengatasi masalah dalam membuat workflow github actions, memperbaiki kode saya yg mana ketika klik salah satu card detail namun tidak ada data db yg ditampilkan, namun seluruh keputusan tetap berada di tangan saya sepenuhnya.

## Setup Tugas
[![CI](https://github.com/fadhilje/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/fadhilje/myportofolio_mobile/actions/workflows/main.yaml)

#### Tautan

| | |
|---|---|
| Repository Flutter (aplikasi ini) | https://github.com/fadhilje/myportofolio_mobile |
| Repository Django (backend) | https://github.com/fadhilje/myportofolio |
| API production (PWS) | https://nurfadhil-kurniawan-myportofolio.pws.cs.ui.ac.id |

#### Prasyarat

- Flutter 3.47.9 (channel stable), versi yang sama dengan yang dipakai CI
- Python 3.13
- Android Emulator, atau Chrome untuk menjalankan versi web

#### 1. Menjalankan backend Django secara lokal

Lewati langkah ini kalau aplikasi diarahkan ke API production.

```bash
git clone https://github.com/fadhilje/myportofolio.git
cd myportofolio
python -m venv env
env\Scripts\activate          # Windows
# source env/bin/activate     # macOS / Linux
pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

Server berjalan di `http://127.0.0.1:8000`. Semua endpoint API ada di bawah `/api/v1/`:

| Endpoint | Method |
|---|---|
| `/api/v1/projects/` dan `/api/v1/projects/<id>/` | GET, POST, PUT, PATCH, DELETE |
| `/api/v1/experience/` dan `/api/v1/experience/<id>/` | GET, POST, PUT, PATCH, DELETE |
| `/api/v1/education/` dan `/api/v1/education/<id>/` | GET, POST, PUT, PATCH, DELETE |
| `/api/v1/skills/` dan `/api/v1/skills/<id>/` | GET, POST, PUT, PATCH, DELETE |
| `/api/v1/auth/token/` | POST (login, mengembalikan token) |
| `/api/v1/auth/logout/` | POST (menghapus token) |

GET terbuka untuk siapa saja. POST, PUT, PATCH, dan DELETE hanya boleh dilakukan superuser, dan dikirim dengan header `Authorization: Token <token>`. Akun di grup `Editor` hanya boleh PUT dan PATCH.

#### 2. Menjalankan aplikasi Flutter

```bash
git clone https://github.com/fadhilje/myportofolio_mobile.git
cd myportofolio_mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

`build_runner` wajib dijalankan sekali setelah clone. File `*.g.dart` hasil `json_serializable` tidak disimpan di Git (ada di `.gitignore`), jadi harus dibuat ulang. Jalankan lagi setiap kali ada model di `lib/models/` yang diubah.

Alamat backend diatur lewat `--dart-define=API_BASE_URL=...`. Kalau tidak diisi, nilainya `http://10.0.2.2:8000`, yaitu alamat `localhost` komputer kalau dilihat dari Android Emulator.

| Target | Perintah |
|---|---|
| Android Emulator + Django lokal | `flutter run` |
| Chrome + Django lokal | `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000` |
| Emulator atau HP + API production | `flutter run --dart-define=API_BASE_URL=https://nurfadhil-kurniawan-myportofolio.pws.cs.ui.ac.id` |

#### 3. Mencoba fitur

- **Lihat Proyek, Lihat Education, Lihat Experience, Lihat Skills**: bisa dibuka tanpa login. Data diambil dari API, dan daftar bisa di-refresh dengan menarik layar ke bawah.
- **Tambah Proyek, Tambah Education, Tambah Experience, Tambah Skill**: aplikasi meminta login dulu. Login dengan akun superuser yang dibuat lewat `createsuperuser`.
- **Edit**: tekan ikon pensil di halaman detail (Proyek, Education, Experience) atau di kartu skill. Perubahan dikirim ke server dengan PUT.
- **Logout**: lewat menu Logout. Token juga dihapus di server.
- Kalau token tidak valid lagi, server membalas 401. Aplikasi lalu logout otomatis dan meminta login ulang.

#### 4. Pengecekan lokal

Ini pemeriksaan yang sama dengan yang dijalankan CI:

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

#### 5. CI (GitHub Actions)

Workflow ada di `.github/workflows/main.yaml` dan berjalan setiap ada push ke `main` dan setiap pull request.

- **`build`**: memakai `very_good_workflows`, yang menjalankan `build_runner`, cek format, `flutter analyze`, dan test dengan coverage.
- **`build_apk`**: hanya jalan kalau `build` lolos. Job ini membangun APK release dan mengunggahnya sebagai artifact `app-release-apk`, yang bisa diunduh di tab **Actions**.

APK di CI dibangun dengan `--dart-define=API_BASE_URL=${{ vars.API_BASE_URL }}`. Supaya APK-nya terhubung ke API production, isi variable `API_BASE_URL` di **Settings → Secrets and variables → Actions → Variables** dengan `https://nurfadhil-kurniawan-myportofolio.pws.cs.ui.ac.id`.
