# 💳 Credit Risk Analysis: Analisis Risiko Gagal Bayar Pinjaman

Proyek analisis data end-to-end untuk mengidentifikasi kelompok peminjam yang paling berisiko gagal bayar, menggunakan dataset [**Credit Risk Dataset** (Kaggle)](https://www.kaggle.com/datasets/laotse/credit-risk-dataset) yang berisi 32.409 pinjaman setelah pembersihan.

📑 **[Laporan bisnis 10 halaman (PDF)](docs/laporan_bisnis.pdf)** · 📊 **[Dashboard interaktif](https://script.google.com/macros/s/AKfycbyKCTMJhE2ylDZ4no0P_csDjuMttsZsWC6EtzNj2hPJco_MzQ-nRZuXRjXFYIRxh4JC/exec)** · 📝 **[Laporan rinci](docs/kesimpulan_bisnis.md)**

* * *

## 📌 Latar Belakang Proyek

Bank dan perusahaan pembiayaan harus menyeimbangkan dua hal: menyalurkan pinjaman sebanyak mungkin dan menjaga agar pinjaman yang gagal bayar tetap rendah. Pinjaman yang gagal bayar menggerus keuntungan, sementara penolakan yang terlalu ketat membuat peluang bisnis hilang.

Proyek ini bertujuan memetakan tingkat gagal bayar berdasarkan *loan grade*, tujuan pinjaman, status kepemilikan rumah, rasio pinjaman terhadap pendapatan (*Loan-to-Income*), riwayat gagal bayar, serta kelompok pendapatan dan umur, sehingga kelompok berisiko tinggi dapat dikenali lebih awal.

> **Catatan:** hasil analisis menunjukkan **korelasi**, bukan hubungan sebab-akibat. Dataset ini juga tidak memiliki kolom tanggal, sehingga analisis berfokus pada segmentasi, bukan tren waktu.

* * *

## 🎯 Pertanyaan Bisnis (Business Questions)

Analisis dilakukan secara bertahap menggunakan SQL dalam 4 tingkatan kompleksitas, lalu temuannya diuji di [Level 5](sql/level5_validasi_temuan.sql):

### Level 1: Dasar Risiko Kredit (Agregasi & Filter)

1. **Gagal Bayar Keseluruhan**: Berapa persentase gagal bayar pinjaman secara keseluruhan dan per *loan grade*?
2. **Tujuan Pinjaman**: Tujuan pinjaman (*loan intent*) mana yang memiliki risiko gagal bayar paling tinggi?

### Level 2: Segmentasi Peminjam (HAVING & CASE WHEN)

3. **Kepemilikan Rumah**: Apakah status kepemilikan rumah (*home ownership*) berkorelasi dengan tingkat gagal bayar?
4. **Pendapatan & Umur**: Kelompok pendapatan (*income band*) dan kelompok umur (*age group*) mana yang paling berisiko?

### Level 3: Rasio Pinjaman terhadap Pendapatan & Riwayat Kredit (CTE & Subquery)

5. **Loan-to-Income (LTI)**: Bagaimana korelasi antara rasio pinjaman terhadap pendapatan tahunan (*loan percent income*) dengan risiko gagal bayar, dan di titik mana risikonya melonjak?
6. **Riwayat Gagal Bayar**: Apakah riwayat gagal bayar sebelumnya (*default on file*) memprediksi potensi gagal bayar saat ini?

### Level 4: Peringkat Risiko (Window Functions)

7. **Peringkat dalam Grade**: Di dalam tiap *loan grade*, tujuan pinjaman mana yang peringkat gagal bayarnya tertinggi? *(menggunakan `RANK()`)*
8. **Segmen Paling Berisiko**: Kombinasi status rumah dan kelompok pendapatan mana yang masuk dalam kelompok risiko tertinggi? *(menggunakan `NTILE()` atau `DENSE_RANK()`)*

* * *

## 📊 Kamus Data (15 Kolom)

Dataset mentah terdiri dari 32.581 baris dan 12 kolom. Setelah pembersihan menjadi 32.409 baris dan 15 kolom (3 kolom ditambahkan saat pembersihan). Kamus data lengkap tersedia di [`data/data_dictionary.csv`](data/data_dictionary.csv).

| No | Kolom                        | Tipe Data | Deskripsi                                                              |
|:--:|:-----------------------------|:----------|:-----------------------------------------------------------------------|
| 1  | `loan_id`                    | INTEGER   | ID unik pinjaman (dibuat saat pembersihan, 1 sampai 32.409)            |
| 2  | `person_age`                 | INTEGER   | Umur peminjam dalam tahun                                              |
| 3  | `person_income`              | INTEGER   | Pendapatan tahunan peminjam (mata uang tidak disebutkan dataset)       |
| 4  | `person_home_ownership`      | TEXT      | Status kepemilikan rumah (RENT, MORTGAGE, OWN, OTHER)                  |
| 5  | `person_emp_length`          | REAL      | Masa kerja dalam tahun (887 baris kosong)                              |
| 6  | `loan_intent`                | TEXT      | Tujuan pinjaman (EDUCATION, MEDICAL, VENTURE, PERSONAL, DEBTCONSOLIDATION, HOMEIMPROVEMENT) |
| 7  | `loan_grade`                 | TEXT      | Grade pinjaman, A (terbaik) sampai G (terburuk)                        |
| 8  | `loan_amnt`                  | INTEGER   | Jumlah pinjaman                                                        |
| 9  | `loan_int_rate`              | REAL      | Suku bunga dalam persen (3.094 baris kosong)                           |
| 10 | `loan_status`                | INTEGER   | Status pinjaman (0 = lancar, 1 = gagal bayar)                          |
| 11 | `loan_percent_income`        | REAL      | Loan-to-Income (LTI): jumlah pinjaman dibagi pendapatan tahunan, bukan cicilan bulanan (0 sampai 0,83) |
| 12 | `cb_person_default_on_file`  | TEXT      | Pernah gagal bayar sebelumnya (Y / N)                                  |
| 13 | `cb_person_cred_hist_length` | INTEGER   | Lama riwayat kredit dalam tahun                                        |
| 14 | `age_group`                  | TEXT      | Kelompok umur (20-25, 26-30, 31-35, 36-45, 46+), dibuat saat pembersihan |
| 15 | `income_band`                | TEXT      | Kelompok pendapatan (<30k, 30-50k, 50-75k, 75-100k, 100k+), dibuat saat pembersihan |

### 🧹 Ringkasan Pembersihan Data

Skrip: [`scripts/clean_data.py`](scripts/clean_data.py)

| Langkah | Jumlah | Keputusan |
|:--------|-------:|:----------|
| Baris dobel | 165 | Dihapus |
| Nilai tidak masuk akal (umur di atas 100 tahun, masa kerja di atas 60 tahun) | 7 | Dihapus |
| `person_emp_length` kosong | 887 | Dibiarkan kosong, tidak diisi |
| `loan_int_rate` kosong | 3.094 | Dibiarkan kosong, tidak diisi (rata-rata suku bunga dihitung dari baris terisi: 11,02%) |
| Pendapatan di atas 1 juta | 8 | Dipertahankan, gunakan median untuk pendapatan |
| Kolom baru | 3 | `loan_id`, `age_group`, `income_band` (batas bawah termasuk: pendapatan tepat 30.000 masuk `30-50k`) |

Data kosong tidak diisi dengan rata-rata karena dapat menyesatkan hasil analisis, terutama pada suku bunga yang berkaitan langsung dengan *loan grade*.

* * *

## 🛠️ Alat & Teknologi

- **Bahasa Pemrograman & Pengolahan Data**: Python (Pandas)
- **Database & Query**: SQLite
- **Visualisasi & Dashboard**: Google Sheets & Google Apps Script
- **Version Control & Dokumentasi**: Git & GitHub

* * *

## 📁 Struktur Repositori

```
credit-risk-analysis/
├── README.md               # Ringkasan portofolio & temuan bisnis
├── LICENSE                 # Lisensi MIT
├── .gitignore              # Konfigurasi proteksi data mentah & lokal
├── requirements.txt        # Dependensi Python (pandas)
├── data/
│   ├── credit_risk_clean.csv   # Dataset bersih
│   └── data_dictionary.csv     # Kamus data format CSV
├── scripts/
│   ├── clean_data.py       # Skrip pembersihan & pembentukan database SQLite
│   └── stability_check.py  # Uji stabilitas temuan (train/test split)
├── sql/
│   ├── level1_dasar.sql
│   ├── level2_segmentasi.sql
│   ├── level3_cte_subquery.sql
│   ├── level4_window_function.sql
│   └── level5_validasi_temuan.sql  # Pengujian temuan & simulasi kebijakan
├── dashboard/
│   ├── apps-script/
│   │   ├── Code.gs             # Logika server dashboard
│   │   └── index.html          # Tampilan dashboard
│   └── screenshot_dashboard.jpg    # Tangkapan layar dashboard
└── docs/
    ├── laporan_bisnis.pdf      # Laporan bisnis (10 halaman)
    ├── laporan_bisnis.pptx     # Sumber laporan, bisa diedit
    ├── kesimpulan_bisnis.md    # Laporan analitis & rekomendasi
    └── uji_stabilitas.md       # Hasil uji train/test split (Fase 6)
```


## 🖥️ Dashboard Interaktif (Google Apps Script)

Dashboard dipublikasikan sebagai web app Google Apps Script dan dapat diakses melalui tautan berikut:

🔗 **[Live Interactive Dashboard](https://script.google.com/macros/s/AKfycbyKCTMJhE2ylDZ4no0P_csDjuMttsZsWC6EtzNj2hPJco_MzQ-nRZuXRjXFYIRxh4JC/exec)**

[![Credit Risk Dashboard](dashboard/screenshot_dashboard.jpg)](dashboard/screenshot_dashboard.jpg)

### 📌 Ringkasan KPI Utama

- **Total Pinjaman**: 32.409
- **Total Nilai Pinjaman**: $310,9 juta
- **Gagal Bayar**: 7.088 (21,87%)
- **Rata-rata Suku Bunga**: 11,02%

### 🔍 Komponen Visualisasi & Temuan Kunci

1. **Gagal Bayar per Loan Grade** – Lonjakan tajam terjadi mulai Grade D (59,05%) hingga Grade G (98,44%).
2. **Gagal Bayar per Tujuan Pinjaman** – Debt consolidation tertinggi (28,7%), diikuti Medical (26,8%) dan Home Improvement (26,2%).
3. **Gagal Bayar per Kelompok Pendapatan** – Pendapatan <30k paling berisiko (47,2%), sedangkan 100k+ paling aman (8,95%).
4. **Gagal Bayar per Status Rumah** – Peminjang yang menyewa (RENT) memiliki risiko 31,61%, jauh lebih tinggi dari pemilik rumah (OWN) 7,49%.

* * *

## 📑 Sintesis Analitis & Rekomendasi Bisnis

Versi ringkas: 👉 [**Laporan Bisnis 10 Halaman (PDF)**](docs/laporan_bisnis.pdf) · Versi rinci: [**Kesimpulan Bisnis & Rekomendasi**](docs/kesimpulan_bisnis.md)

- **Temuan 1 — Grade adalah pemisah terkuat**: default rate naik dari 9,96% (grade A) ke 98,44% (grade G), dengan "tepi jurang" antara grade C (20,76%) dan grade D (59,05%). Grade D–G hanya 15% portofolio tetapi menyumbang **42,2% seluruh gagal bayar**.
- **Temuan 2 — Risiko melonjak tepat di atas LTI 30%**: default rate 24,11% pada LTI 30%, lalu **68,62%** pada LTI 31%. Lonjakan terbesarnya ada pada penyewa.
- **Temuan 3 — Riwayat gagal bayar tidak menambah risiko pada grade yang sama**: di seluruh portofolio tampak 2,1x lipat (37,86% vs 18,44%), tetapi di grade C–G hasilnya hampir sama (37,86% vs 38,58%). Grade A dan B tidak punya peminjam dengan riwayat gagal bayar.
- **Temuan 4 — Segmen RENT + pendapatan <30k adalah titik terpanas**: default rate **54,39%**, atau 7,3x pemilik rumah (7,49%).
- **Temuan 5 — Suku bunga tampaknya sulit menutup risiko grade D–G**: bunga rata-ratanya 15,9%, sedangkan default rate-nya 61,2%. Kepastiannya perlu data tenor dan nilai kerugian.

**Simulasi:** menolak pinjaman dengan LTI di atas 30% atau grade D–G menurunkan default rate dari 21,87% menjadi **8,48%**, tetapi 11,4% pinjaman lancar ikut tertolak.

**Rekomendasi prioritas** (9 rekomendasi lengkap di laporan rinci): tegakkan batas **LTI maksimal 30%** mulai dari penyewa, tinjau ulang penyaluran **grade D–G**, wajibkan verifikasi ekstra untuk **RENT + <30k**, dan gunakan **skor risiko gabungan** (grade + LTI + status rumah) untuk *risk-based pricing*.

> **Uji stabilitas (Fase 6):** metrik kunci dibandingkan dengan *train/test split* 70/30, dan **16 dari 17 metrik stabil**. Uji ini mengukur konsistensi antar sampel acak, bukan sebab-akibat. Rincian di [**docs/uji_stabilitas.md**](docs/uji_stabilitas.md).

> **Batas data:** beberapa pola terlalu sempurna untuk data nyata (misalnya 2.339 dari 2.339 penyewa dengan LTI di atas 30% gagal bayar), jadi dataset ini mungkin sebagian disimulasikan.

* * *

## 🚀 Cara Menjalankan Proyek Secara Lokal (Reproducibility)

1. **Clone Repositori**:

   ```
   git clone https://github.com/Dimasadityaf/credit-risk-analysis.git
   cd credit-risk-analysis
   ```

2. **Siapkan Dataset Mentah** (opsional, hanya untuk mengulang pembersihan dari awal): unduh [*Credit Risk Dataset* dari Kaggle](https://www.kaggle.com/datasets/laotse/credit-risk-dataset), lalu simpan sebagai `data_raw/credit_risk_dataset.csv` (folder `data_raw/` tidak disertakan di repositori).

3. **Jalankan Pembersihan Data & Pembuatan Database**:

   ```
   pip install -r requirements.txt
   python scripts/clean_data.py
   ```

   *Skrip ini membuat database `data/credit_risk.db` dengan tabel `credit_risk`. Bila data mentah tersedia, `data/credit_risk_clean.csv` dibuat ulang; bila tidak, skrip memakai CSV bersih yang sudah ada di repo. Keluaran yang benar: 32.409 baris.*

4. **Jalankan Query SQL**: gunakan CLI SQLite atau ekstensi DB Browser/DBeaver untuk menjalankan skrip di folder `sql/`:

   - `sql/level1_dasar.sql`
   - `sql/level2_segmentasi.sql`
   - `sql/level3_cte_subquery.sql`
   - `sql/level4_window_function.sql`
   - `sql/level5_validasi_temuan.sql`

5. **Uji Stabilitas Temuan** (opsional):

   ```
   python scripts/stability_check.py
   ```

   *Membagi data 70/30 (seed tetap) dan membandingkan metrik kunci. Hasil yang diharapkan: 16 dari 17 metrik stabil — lihat [`docs/uji_stabilitas.md`](docs/uji_stabilitas.md).*

* * *

## 📈 Alur Kerja Proyek

- ✅ **Fase 0: Persiapan Proyek & Repositori Git**
- ✅ **Fase 1: Pemahaman Data & Rumusan Masalah Bisnis**
- ✅ **Fase 2: Pembersihan Data & Pembuatan Database SQLite (Python)**
- ✅ **Fase 3: Eksplorasi & Analisis Data Menggunakan SQL (Level 1-5)**
- ✅ **Fase 4: Perancangan Dashboard Interaktif (Google Apps Script)**
- ✅ **Fase 5: Sintesis Temuan & Rekomendasi Bisnis**
- ✅ **Fase 6: Finalisasi & Publikasi Portofolio**
