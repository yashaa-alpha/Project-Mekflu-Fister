# Simulasi Aliran dan Tetesan Cairan Infus (Infus Gravitasi)

Proyek Fisika Terapan (Applied Physics), Kelas C -- Mekanika Fluida
Departemen Teknik Instrumentasi, Fakultas Vokasi, Institut Teknologi Sepuluh Nopember

**Penulis:** Ryanil Mahbubi (NRP 2042261038), Leandra Fawwaz Himaseta (NRP 2042261091)
**Dosen:** Ahmad Radhy, S.Si., M.Si.
**Tanggal:** 12 Desember 2026

## Deskripsi

Repositori ini berisi program simulasi dan laporan untuk memodelkan debit aliran dan
frekuensi tetesan teoretis pada sistem infus gravitasi dengan model ideal:

```
dP = rho * g * h                       (tekanan hidrostatik)
Q  = pi * r^4 * dP / (8 * mu * L)      (Hagen-Poiseuille)
f  = Q / Vd                            (frekuensi tetesan)
v  = Q / (pi * r^2)                    (kecepatan rata-rata)
Re = rho * v * (2r) / mu               (bilangan Reynolds)
```

Variabel bebas: beda ketinggian `h` dan jari-jari dalam selang `r`.
Variabel terikat: debit `Q` dan frekuensi tetesan `f`.

## Struktur Repositori

```
simulasi-infus-gravitasi/
├── README.md
├── requirements.txt
├── simulasi_infus.py          # program simulasi
├── hasil_simulasi/            # keluaran program (CSV dan grafik PNG)
└── paper/
    ├── laporan_infus_id.tex   # laporan format jurnal (LaTeX)
    ├── Meklu_Fister FIX.pdf   # hasil kompilasi laporan
    ├── infus_set.png          # gambar-gambar yang dipakai laporan
    ├── drip_chamber.png
    └── sensor_optik.png
```

## Persyaratan

- Python 3
- NumPy, pandas, Matplotlib

```
pip install -r requirements.txt
```

## Cara Menjalankan

Dari folder utama repositori:

```
python simulasi_infus.py
```

Program mencetak tabel hasil dan status verifikasi di terminal, lalu menyimpan keluaran ke
folder `hasil_simulasi`. Di komputer tanpa layar, ubah `TAMPILKAN_GRAFIK = False` di bagian
parameter agar gambar hanya disimpan, tidak ditampilkan.

## Mengubah Parameter

Semua parameter ada di bagian **1. PARAMETER INPUT** pada awal kode:

| Nama di kode | Arti | Nilai acuan |
|---|---|---|
| `G` | percepatan gravitasi | 9,81 m/s^2 |
| `RHO` | massa jenis NaCl 0,9% | 1005,2 kg/m^3 |
| `MU` | viskositas dinamis | 0,00107 Pa.s |
| `L` | panjang selang | 2,00 m |
| `VD` | volume satu tetes (faktor tetes 20 tetes/mL) | 5e-8 m^3 |
| `H_ACUAN`, `R_ACUAN` | ketinggian dan jari-jari acuan | 0,30 m; 1,50e-3 m |
| `VARIASI_H`, `VARIASI_R` | nilai variasi eksperimen numerik | 0,20/0,30/0,40 m; 1,00/1,25/1,50 mm |

Catatan: tiga uji pertama pada fungsi `verifikasi()` membandingkan dengan nilai acuan tetap.
Jika parameter kontrol diubah, ketiga uji itu menampilkan `BEDA`; itu wajar, bukan galat program.

## Keluaran

Folder `hasil_simulasi/` berisi:

- `kasus_acuan.csv` -- satu kondisi acuan (h = 0,30 m, r = 1,50 mm)
- `variasi_h.csv` -- tiga nilai h dengan r tetap
- `variasi_r.csv` -- tiga nilai r dengan h tetap
- `kombinasi.csv` -- sembilan kombinasi h dan r
- `grafik_variasi_h.png`, `grafik_variasi_r.png`, `grafik_profil_kecepatan.png`

## Hasil Kasus Acuan

| Besaran | Nilai |
|---|---|
| dP | 2958,30 Pa |
| Q | 2,748 mL/s |
| v | 0,3888 m/s |
| Re | 1095,75 (laminar) |
| f | 54,96 tetes/s |

Seluruh sembilan kombinasi memiliki Re antara 216,44 dan 1461,00 (di bawah 2300, laminar).

## Laporan

Laporan lengkap ada di `paper/laporan_infus_en.pdf`. Untuk mengompilasi ulang, unggah isi
folder `paper/` ke Overleaf (pdfLaTeX) lalu Recompile dua kali.

## Batasan

- Model ideal: satu selang lurus, fluida Newtonian, aliran laminar tunak. Hambatan roller clamp,
  filter, konektor, ruang tetes, kateter, dan pembuluh darah **tidak** dimodelkan.
- Volume tetes adalah nilai nominal dari faktor tetes, bukan hasil pemodelan pembentukan tetesan.
- Parameter produk (diameter, panjang, faktor tetes) berasal dari satu contoh dokumen FDA;
  massa jenis dan viskositas dari sumber lain. Hasilnya adalah kasus acuan, bukan perilaku satu
  perangkat nyata yang telah dikonfirmasi.
- Verifikasi bersifat matematis-komputasional, bukan validasi eksperimental.
- **Program ini bukan panduan pengaturan laju atau dosis infus pasien.**

## Sumber Data

Daftar pustaka lengkap ada pada laporan. Sumber utama parameter: Ko et al. (2022) untuk
viskositas, katalog Chempur untuk massa jenis NaCl 0,9% pada 20 C, dan dokumen FDA 510(k)
untuk contoh geometri selang dan faktor tetes.
