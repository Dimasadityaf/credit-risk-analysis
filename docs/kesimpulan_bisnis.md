# 📝 Kesimpulan Bisnis & Rekomendasi — Analisis Risiko Kredit

> **Fase 5: Sintesis Temuan & Rekomendasi Bisnis**
> Sumber data: `data/credit_risk.db` (tabel `credit_risk`, 32.409 pinjaman)
> Query: [`sql/level1_dasar.sql`](../sql/level1_dasar.sql) – [`sql/level5_validasi_temuan.sql`](../sql/level5_validasi_temuan.sql)
> Versi ringkas 10 halaman: [Laporan bisnis (PDF)](laporan_bisnis.pdf) · [PPTX](laporan_bisnis.pptx)
> Dashboard: [Live Interactive Dashboard](https://script.google.com/macros/s/AKfycbyKCTMJhE2ylDZ4no0P_csDjuMttsZsWC6EtzNj2hPJco_MzQ-nRZuXRjXFYIRxh4JC/exec)

* * *

## 1. Ringkasan Eksekutif

| KPI | Nilai |
|:----|------:|
| Total pinjaman | 32.409 |
| Total nilai pinjaman | $310,9 jt |
| Gagal bayar | 7.088 (**21,87%**) |
| Rata-rata suku bunga | 11,02% |
| Nilai pinjaman gagal bayar | $76,9 jt (**24,7%** nilai portofolio) |
| Rata-rata suku bunga pinjaman lancar vs gagal bayar | 10,44% vs 13,07% |

**Tiga pesan utama:**

1. **Risiko tidak terdistribusi merata** — 24.503 pinjaman (75,6%) dengan grade A–C dan LTI sampai 30% hanya gagal bayar 8,48%, sementara **15% pinjaman (grade D–G) menghasilkan 42,2% dari seluruh gagal bayar** (2.991 dari 7.088).
2. **Dua pemisah risiko terkuat** adalah *loan grade* (dari 9,96% → 98,44%) dan **rasio pinjaman terhadap pendapatan (LTI)**, yang melonjak dari 24,11% pada LTI 30% ke 68,62% pada LTI 31%. Riwayat gagal bayar tampak menggandakan risiko, tetapi bedanya hampir hilang pada grade yang sama.
3. **Suku bunga tampaknya sulit menutup risiko grade D–G** — bunga rata-ratanya 15,9%, sedangkan default rate-nya 61,2%. Bunga setahun dari pinjaman lancar habis bila tiap pinjaman gagal merugi lebih dari sekitar 10% pokok. Ini hitungan kasar, karena tenor dan nilai kerugian tidak ada di dataset.

* * *

## 2. Temuan Kunci

### 2.1 Level 1 — Risiko Dasar: Grade adalah Pemisah Terkuat

| Loan Grade | Pinjaman | Gagal Bayar | Default Rate | Suku Bunga Rata-rata |
|:--|--:|--:|--:|--:|
| A | 10.702 | 1.066 | 9,96% | 7,33% |
| B | 10.384 | 1.695 | 16,32% | 11,00% |
| C | 6.436 | 1.336 | 20,76% | 13,46% |
| D | 3.619 | 2.137 | **59,05%** | 15,36% |
| E | 963 | 621 | 64,49% | 17,01% |
| F | 241 | 170 | 70,54% | 18,61% |
| G | 64 | 63 | **98,44%** | 20,25% |

- **Terdapat "tepi jurang" (cliff) antara grade C dan D**: default rate melompat dari 20,76% ke 59,05% (+38,3 poin), jauh lebih besar daripada lonjakan antar grade lainnya.
- **Grade G praktis pasti gagal bayar**: 63 dari 64 pinjaman (98,44%).
- Grade D–G hanya 4.887 pinjaman (15,1% portofolio) tetapi menyumbang **42,2% seluruh gagal bayar** dan memikul bunga tertinggi.

**Tujuan pinjaman (loan intent):**

| Loan Intent | Pinjaman | Default Rate |
|:--|--:|--:|
| DEBTCONSOLIDATION | 5.189 | **28,68%** |
| MEDICAL | 6.042 | 26,76% |
| HOMEIMPROVEMENT | 3.594 | 26,15% |
| PERSONAL | 5.496 | 19,89% |
| EDUCATION | 6.409 | 17,26% |
| VENTURE | 5.679 | 14,86% |

- *Debt consolidation* — yang notabene melunasi utang lama — justru paling berisiko (28,68%), diikuti pinjaman medis dan renovasi rumah.
- *Venture* (modal usaha) dan *education* paling aman.

### 2.2 Level 2 — Segmen Peminjam: Rumah, Pendapatan, Umur

**Status kepemilikan rumah:**

| Status | Pinjaman | Default Rate |
|:--|--:|--:|
| RENT (menyewa) | 16.374 | **31,61%** |
| OTHER | 106 | 31,13% |
| MORTGAGE | 13.366 | 12,62% |
| OWN (milik sendiri) | 2.563 | **7,49%** |

Peminjam penyewa gagal bayar **4,2x lebih sering** daripada pemilik rumah.

**Kelompok pendapatan:**

| Income Band | Pinjaman | Default Rate |
|:--|--:|--:|
| <30k | 3.642 | **47,20%** |
| 30-50k | 9.585 | 28,21% |
| 50-75k | 9.779 | 17,65% |
| 75-100k | 4.856 | 10,96% |
| 100k+ | 4.547 | **8,95%** |

Risiko turun konsisten seiring naiknya pendapatan — peminjam <30k berisiko **5,3x** lipat dibanding 100k+.

**Kelompok umur:** relatif datar (20–23% di semua kelompok), sehingga **umur bukan pembeda risiko yang kuat**. Namun volume terbesar ada pada usia 20–25 tahun (15.243 pinjaman, 23,13% default) — segmen muda dengan risiko sedikit di atas rata-rata.

**Segmen kombinasi (income × umur):** semua kombinasi dengan default rate ≥40% didominasi kelompok pendapatan **<30k** di semua umur — **pendapatan menengahkan pengaruh umur**.

### 2.3 Level 3 & 5 — Loan-to-Income & Riwayat Kredit

**LTI (loan_percent_income) vs risiko:**

| Kelompok LTI | Pinjaman | Default Rate |
|:--|--:|--:|
| 0–10% | 10.426 | 11,76% |
| 11–20% | 11.999 | 15,13% |
| 21–30% | 6.166 | 22,02% |
| 31–40% | 2.700 | **68,89%** |
| >40% | 1.118 | 74,15% |

- **Risiko melonjak tepat di atas LTI 30%.** Pinjaman dengan LTI 30% gagal bayar **24,11%**, sedangkan LTI 31% **68,62%**. Batasnya adalah "di atas 30%", bukan "mulai 30%". *(Query 10, 10b)*
- **Lonjakan terbesarnya ada pada penyewa**: dari 20,21% menjadi 100% (2.339 dari 2.339 pinjaman). Pada peminjam yang bukan penyewa, kenaikannya dari 10,73% menjadi 23,66%. *(Query 11, 11b)*
- Bin 0,30 pada Query 5b (39,52%) mencampur LTI 28% sampai 32%, jadi tidak dipakai untuk menentukan batas.

**Riwayat gagal bayar sebelumnya:**

| Pernah Gagal Bayar | Pinjaman | Default Rate | Selisih |
|:--|--:|--:|--:|
| Y (ya) | 5.729 | **37,86%** | +19,42 poin |
| N (tidak) | 26.680 | 18,44% | — |

Di seluruh portofolio selisihnya tampak **2,1x lipat**, tetapi pada grade yang sama selisih itu **hampir hilang** *(Query 6b, 14, 14b)*:

| Loan Grade | Tanpa riwayat | Pernah gagal bayar |
|:--|--:|--:|
| A | 9,96% | tidak ada peminjam |
| B | 16,32% | tidak ada peminjam |
| C | 21,81% | 19,72% |
| D | 57,93% | 60,10% |
| E | 66,13% | 62,72% |
| F | 71,32% | 69,64% |
| G | 100,00% | 97,22% |
| **C–G gabungan** | **38,58%** | **37,86%** |

Semua peminjam dengan riwayat gagal bayar ada di grade C–G, yang memang lebih berisiko. Jadi pengaruh riwayat sudah tercermin di grade dan tidak perlu dihitung dua kali.

**Masa kerja & riwayat kredit (temuan tambahan):**

- Masa kerja <1 tahun: 27,97% vs ≥10 tahun: 16,38% — semakin lama bekerja, semakin stabil.
- Data masa kerja yang **kosong justru paling berisiko (31,68%)** — kekosongan data sendiri adalah sinyal risiko.
- Lama riwayat kredit berpengaruh kecil (20,6%–22,8%). *(Query 15)*

### 2.4 Level 4 — Peringkat Risiko

**Top 5 segmen paling berisiko (status rumah × pendapatan, n ≥ 50):**

| Peringkat | Segmen | Pinjaman | Default Rate |
|:--:|:--|--:|--:|
| 1 | RENT + <30k | 2.585 | **54,39%** |
| 2 | RENT + 30-50k | 6.030 | 36,80% |
| 3 | MORTGAGE + <30k | 479 | 30,69% |
| 4 | OWN + <30k | 566 | 27,92% |
| 5 | RENT + 50-75k | 4.738 | 23,47% |

**Peringkat dalam grade (RANK per loan grade):**
- Di **grade A–C**, tujuan paling berisiko adalah **HOMEIMPROVEMENT** (12,83%, 21,62%, dan 27,35%).
- Di **grade D–F**, dua teratas selalu **DEBTCONSOLIDATION** (92,81%–100%) dan **MEDICAL** (87,94%–96,15%).
- Urutan tujuan lainnya berubah antar grade. Contohnya di grade E, VENTURE (51,98%) sedikit di atas HOMEIMPROVEMENT (51,75%).
- Grade G hanya 64 pinjaman dan hampir semuanya gagal bayar, sehingga peringkat tujuannya tidak bermakna.

* * *

## 3. Rekomendasi Bisnis

### Prioritas 1 — Kebijakan Penyaluran (Underwriting)

| # | Rekomendasi | Dasar Analisis | Dampak Estimasi |
|:--:|:--|:--|:--|
| 1 | **Tegakkan batas LTI maksimal 30%**, mulai dari penyewa — di atas 30% wajib penjaminan/agunan tambahan | Default rate 24,11% pada LTI 30%, 68,62% pada LTI 31% | Penyewa saja: 2.339 gagal bayar terhindar, 0 pinjaman lancar tertolak. Semua peminjam: 3.818 pinjaman tersaring (default 70,43%), 1.129 di antaranya lancar |
| 2 | **Tinjau ulang penyaluran grade D–G**, terutama grade G (98,44%) — hentikan atau wajibkan agunan | 15% portofolio = 42% gagal bayar | 2.991 dari 7.088 gagal bayar terhindar, tetapi 1.896 pinjaman lancar ikut tertolak |
| 3 | **Perlakukan "data kosong masa kerja" sebagai flag risiko tambahan** (31,68%), bukan nilai netral | Kekosongan data informatif | Meningkatkan deteksi tanpa tambahan kolom |
| 4 | **Wajibkan verifikasi ekstra untuk segmen RENT + pendapatan <30k** (54,39%) | Segmen risiko #1 | Menekan default di 2.585 pinjaman terberisiko |

**Simulasi gabungan** *(Query 17, 18)*: menolak pinjaman dengan LTI di atas 30% **atau** grade D–G menurunkan default rate pinjaman yang tersisa dari 21,87% menjadi **8,48%**. Sebanyak 70,7% gagal bayar terhindar, tetapi 24,4% pinjaman ditolak, termasuk 11,4% dari seluruh pinjaman lancar. Angka ini berasal dari data historis dan menganggap perilaku peminjam tidak berubah.

### Prioritas 2 — Risk-Based Pricing & Produk

| # | Rekomendasi | Dasar Analisis |
|:--:|:--|:--|
| 5 | **Gunakan skor risiko gabungan** (grade + LTI + status rumah) untuk harga bunga, bukan grade saja. Riwayat gagal bayar tidak perlu ditambahkan karena sudah tercermin di grade | Pada grade yang sama, LTI dan status rumah masih memisahkan risiko, sedangkan riwayat gagal bayar tidak |
| 6 | **Prioritaskan akuisisi segmen rendah risiko**: *venture* (14,9%), pemilik rumah (7,5%), pendapatan ≥75k (10,0%), LTI sampai 20% (13,6%) | Portofolio aman yang besar menurunkan rata-rata rugi |
| 7 | **Waspadai produk *debt consolidation***: perlu fitur uji kelayakan (ratio utang-lama/baru) karena menjadi tujuan paling berisiko di grade D–F | 28,68% overall; 92,8–100% pada grade D–G |

### Prioritas 3 — Pemantauan (Monitoring)

| # | Rekomendasi | Dasar Analisis |
|:--:|:--|:--|
| 8 | Pantau **portofolio RENT + <50k** secara bulanan (8.615 pinjaman, 26,6% portofolio) | Dua segmen teratas daftar risiko, menghasilkan 51,1% gagal bayar |
| 9 | Bangun *early-warning* berbasis **kenaikan LTI dan penurunan grade** pada saat *restructuring* | Dua pemisah risiko terkuat |

* * *

## 4. Keterbatasan Analisis

1. **Bukan model kausal** — semua temuan adalah korelasi; tidak ada bukti bahwa menurunkan LTI/menyewa rumah *menyebabkan* perubahan risiko.
2. **Dataset statis tanpa dimensi waktu** — tidak ada tanggal vintage, tenor, atau jadwal cicilan, sehingga tidak bisa menghitung *loss given default* (LGD), ECL, atau kurva kohort.
3. **Mata uang tidak dispesifikasikan** dataset sumber, sehingga nilai pinjaman ditampilkan sebagai angka absolut ($).
4. **Rasio LTI dihitung terhadap total pinjaman/pendapatan tahunan**, bukan cicilan bulanan/pendapatan, sehingga tidak bisa dibandingkan langsung dengan DTI yang umum dipakai industri.
5. **Suku bunga kosong pada 3.094 baris dan masa kerja kosong pada 887 baris** sengaja tidak diimputasi; hasil rata-rata dihitung dari baris terisi.
6. **Belum ada validasi data luar** — temuan perlu diuji pada portofolio baru sebelum dijadikan kebijakan produksi.
7. **Dataset mungkin sebagian disimulasikan** — tiga kelompok gagal bayar 100% tanpa kecuali: 2.339 penyewa dengan LTI di atas 30%, 572 peminjam KPR grade D–G untuk konsolidasi utang atau medis, dan 445 penyewa grade D–G untuk konsolidasi utang *(Query 20)*. Pola sesempurna ini jarang ada di data nyata.

**Langkah lanjutan (Fase 6 — selesai):** uji stabilitas temuan dengan *train/test split* 70/30 dilakukan di [`scripts/stability_check.py`](../scripts/stability_check.py) — **14 dari 15 metrik kunci terbukti stabil** (hanya grade E yang menyimpang karena sampel kecil). Uji ini mengukur konsistensi antar sampel acak, bukan membuktikan sebab-akibat. Hasil lengkap: [`docs/uji_stabilitas.md`](uji_stabilitas.md). Laporan ini juga sudah didokumentasikan di README dan portofolio dipublikasikan.

* * *

## 5. Referensi

| Artefak | Lokasi |
|:--|:--|
| Query Level 1 — Dasar | [`sql/level1_dasar.sql`](../sql/level1_dasar.sql) |
| Query Level 2 — Segmentasi | [`sql/level2_segmentasi.sql`](../sql/level2_segmentasi.sql) |
| Query Level 3 — CTE & Subquery | [`sql/level3_cte_subquery.sql`](../sql/level3_cte_subquery.sql) |
| Query Level 4 — Window Functions | [`sql/level4_window_function.sql`](../sql/level4_window_function.sql) |
| Query Level 5 — Validasi & Simulasi | [`sql/level5_validasi_temuan.sql`](../sql/level5_validasi_temuan.sql) |
| Laporan Bisnis 10 Halaman | [PDF](laporan_bisnis.pdf) · [PPTX](laporan_bisnis.pptx) |
| Dashboard Interaktif | [Live Dashboard (Google Apps Script)](https://script.google.com/macros/s/AKfycbyKCTMJhE2ylDZ4no0P_csDjuMttsZsWC6EtzNj2hPJco_MzQ-nRZuXRjXFYIRxh4JC/exec) |
| Skrip Pembersihan | [`scripts/clean_data.py`](../scripts/clean_data.py) |
