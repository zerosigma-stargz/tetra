# TETRA — Tactile Arcade 2D Tetris (Flutter Android)

Permainan game Tetris 2D berbasis **Flutter** untuk **Android** yang dirancang mengikuti sistem desain **TETRA — Tactile Arcade System** (`DESIGN.md`) dan 4 layar Stitch (`screens/`).

## Fitur Utama

- **Desain Tactile Swiss-Arcade (Light & Dark Mode)**:
  - Mendukung mode **Terang** (`#FBF8FC`) dan **Gelap** (`#131316`) dengan transisi `180ms` tersinkronisasi di seluruh layar (`Title`, `Gameplay`, `Game Over`) serta tersimpan otomatis secara lokal.
- **Penginputan Username (`NAMA PEMAIN`)**:
  - Nama pemain dapat diubah langsung di Title Screen (maks. 16 karakter, default `Andi`), otomatis tersimpan, dan tampil di panel kanan Gameplay, layar Game Over, serta **3 Peringkat Teratas (Lokal)**.
- **Kontrol Gestur Android Interaktif & Halus (60 FPS)**:
  - **Ketuk (`KETUK`)**: Putar balok searah jarum jam dengan *wall-kick* untuk balok 4-sel maupun 5-sel.
  - **Geser Kiri/Kanan (`GESER`)**: Pindah balok per kolom secara responsif dengan *haptic feedback*.
  - **Geser Bawah (`BAWAH`)**: *Soft drop* bertahap (`+1` poin/sel), atau sentakan cepat ke bawah untuk *hard drop* instan (`+2` poin/sel).
  - Mendukung *auto-pause* saat aplikasi berpindah ke latar belakang.
- **Kesulitan & Kerumitan Bertahap per Level** (naik level tiap 8 baris):
  - **Lv 1–2 (`KLASIK`)**: 7 tetromino klasik (*fair 7-bag*), kecepatan stabil.
  - **Lv 3–4 (`VARIASI`)**: Membuka bentuk baru (`Mini-L`, `U-Cup`, `P-Block`) + variasi kecepatan spawn dinamis (`CEPAT`).
  - **Lv 5–6 (`KOMPLEKS`)**: Membuka pentomino kompleks (`Plus`, `W-Stairs`, `F-Twist`) + jeda spawn lebih rapat.
  - **Lv 7+ (`MASTER`)**: Membuka `Long-I` (5-sel) & `Big-T`, ritme spawn cepat, dan kecepatan gravitasi meningkat progresif hingga Lv 15+.
- **Layar Game Over Adaptif**:
  - Otomatis menampilkan variasi **REKOR BARU!** atau **BELUM REKOR** (lengkap dengan selisih `KURANG X POIN`) beserta pembaruan otomatis **3 Peringkat Teratas (Lokal)**.

## Menjalankan & Membuild di Android

Pastikan Flutter SDK (`E:\flutter\bin`) telah berada di `PATH` Anda:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run          # Jalankan di perangkat Android / emulator
flutter build apk    # Build APK Android release
```
