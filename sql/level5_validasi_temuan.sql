-- ============================================================================
-- LEVEL 5: VALIDASI TEMUAN & SIMULASI KEBIJAKAN
-- File: sql/level5_validasi_temuan.sql
-- Deskripsi: Menguji temuan Level 1-4 sebelum dijadikan rekomendasi. Semua angka
--            di docs/laporan_bisnis.pdf berasal dari file ini atau Level 1-4.
-- Istilah  : LTI = loan_percent_income (pinjaman / pendapatan tahunan).
--            Nilainya sudah dibulatkan 2 desimal, jadi "di atas 30%" = > 0.30.
-- ============================================================================

-- 9. KPI utama, termasuk nilai pinjaman yang gagal bayar.
SELECT
    COUNT(*) AS total_pinjaman,
    SUM(loan_status) AS jumlah_gagal_bayar,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen,
    SUM(loan_amnt) AS total_nilai,
    SUM(loan_amnt * loan_status) AS nilai_gagal_bayar,
    ROUND(100.0 * SUM(loan_amnt * loan_status) / SUM(loan_amnt), 2) AS porsi_nilai_gagal_persen,
    ROUND(AVG(loan_int_rate), 2) AS rata_rata_bunga
FROM credit_risk;

-- 10. Di titik LTI mana risiko melonjak? Per 1 poin, tanpa pembulatan bin
--     seperti Query 5b (bin 0,30 di sana mencampur LTI 28% sampai 32%).
SELECT
    CAST(ROUND(loan_percent_income * 100) AS INTEGER) AS lti_persen,
    COUNT(*) AS total_pinjaman,
    SUM(loan_status) AS jumlah_gagal_bayar,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen
FROM credit_risk
WHERE loan_percent_income BETWEEN 0.20 AND 0.40
GROUP BY lti_persen
ORDER BY lti_persen;

-- 10b. Kelompok LTI yang sama dengan dashboard (batas atas ikut termasuk).
SELECT
    CASE WHEN loan_percent_income <= 0.10 THEN '1. 0-10%'
         WHEN loan_percent_income <= 0.20 THEN '2. 11-20%'
         WHEN loan_percent_income <= 0.30 THEN '3. 21-30%'
         WHEN loan_percent_income <= 0.40 THEN '4. 31-40%'
         ELSE '5. >40%' END AS kelompok_lti,
    COUNT(*) AS total_pinjaman,
    SUM(loan_status) AS jumlah_gagal_bayar,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen
FROM credit_risk
GROUP BY kelompok_lti
ORDER BY kelompok_lti;

-- 11. Apakah lonjakan LTI berlaku untuk semua status rumah?
SELECT
    person_home_ownership,
    CASE WHEN loan_percent_income > 0.30 THEN 'LTI > 30%' ELSE 'LTI <= 30%' END AS kelompok_lti,
    COUNT(*) AS total_pinjaman,
    SUM(loan_status) AS jumlah_gagal_bayar,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen
FROM credit_risk
GROUP BY person_home_ownership, kelompok_lti
ORDER BY person_home_ownership, kelompok_lti;

-- 11b. Ringkasan LTI > 30% untuk semua peminjam dan untuk bukan penyewa.
SELECT
    CASE WHEN loan_percent_income > 0.30 THEN 'LTI > 30%' ELSE 'LTI <= 30%' END AS kelompok_lti,
    COUNT(*) AS total_pinjaman,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen,
    SUM(person_home_ownership <> 'RENT') AS pinjaman_bukan_penyewa,
    ROUND(100.0 * AVG(CASE WHEN person_home_ownership <> 'RENT' THEN loan_status END), 2) AS default_rate_bukan_penyewa
FROM credit_risk
GROUP BY kelompok_lti;

-- 12. Porsi pinjaman, porsi gagal bayar, dan bunga per grade.
SELECT
    loan_grade,
    COUNT(*) AS total_pinjaman,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS porsi_pinjaman_persen,
    ROUND(100.0 * SUM(loan_status) / SUM(SUM(loan_status)) OVER (), 1) AS porsi_gagal_persen,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen,
    ROUND(AVG(loan_int_rate), 2) AS rata_rata_bunga
FROM credit_risk
GROUP BY loan_grade
ORDER BY loan_grade;

-- 13. Tujuan pinjaman di grade A-C dan D-G.
SELECT
    loan_intent,
    CASE WHEN loan_grade >= 'D' THEN 'D-G' ELSE 'A-C' END AS kelompok_grade,
    COUNT(*) AS total_pinjaman,
    SUM(loan_status) AS jumlah_gagal_bayar,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen
FROM credit_risk
GROUP BY loan_intent, kelompok_grade
ORDER BY kelompok_grade, default_rate_persen DESC;

-- 14. Apakah riwayat gagal bayar tetap berpengaruh pada grade yang sama?
SELECT
    loan_grade,
    SUM(cb_person_default_on_file = 'N') AS pinjaman_tanpa_riwayat,
    SUM(cb_person_default_on_file = 'Y') AS pinjaman_dengan_riwayat,
    ROUND(100.0 * AVG(CASE WHEN cb_person_default_on_file = 'N' THEN loan_status END), 2) AS default_rate_n,
    ROUND(100.0 * AVG(CASE WHEN cb_person_default_on_file = 'Y' THEN loan_status END), 2) AS default_rate_y
FROM credit_risk
GROUP BY loan_grade
ORDER BY loan_grade;

-- 14b. Perbandingan yang setara: hanya grade C-G, karena grade A dan B tidak
--      punya satu pun peminjam dengan riwayat gagal bayar.
SELECT
    cb_person_default_on_file,
    COUNT(*) AS total_pinjaman,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen
FROM credit_risk
WHERE loan_grade >= 'C'
GROUP BY cb_person_default_on_file;

-- 15. Faktor lain: umur, masa kerja, lama riwayat kredit.
SELECT 'Umur' AS faktor, age_group AS kelompok, COUNT(*) AS total_pinjaman,
       ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen
FROM credit_risk GROUP BY age_group
UNION ALL
SELECT 'Masa kerja',
       CASE WHEN person_emp_length IS NULL THEN 'Kosong'
            WHEN person_emp_length < 1 THEN '< 1 tahun'
            WHEN person_emp_length < 5 THEN '1-4 tahun'
            WHEN person_emp_length < 10 THEN '5-9 tahun'
            ELSE '10+ tahun' END AS kelompok,
       COUNT(*), ROUND(100.0 * AVG(loan_status), 2)
FROM credit_risk GROUP BY kelompok
UNION ALL
SELECT 'Lama riwayat kredit',
       CASE WHEN cb_person_cred_hist_length <= 4 THEN '2-4 tahun'
            WHEN cb_person_cred_hist_length <= 10 THEN '5-10 tahun'
            ELSE '> 10 tahun' END AS kelompok,
       COUNT(*), ROUND(100.0 * AVG(loan_status), 2)
FROM credit_risk GROUP BY kelompok;

-- 16. Pemilik rumah: pendapatan di bawah dan mulai 30 ribu.
SELECT
    CASE WHEN person_income < 30000 THEN '< 30 ribu' ELSE '>= 30 ribu' END AS pendapatan,
    COUNT(*) AS total_pinjaman,
    SUM(loan_status) AS jumlah_gagal_bayar,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen
FROM credit_risk
WHERE person_home_ownership = 'OWN'
GROUP BY pendapatan;

-- 17. Simulasi kebijakan: apa yang terjadi bila kelompok ini tidak disetujui?
--     Memakai data historis, tanpa memperhitungkan perubahan perilaku peminjam.
WITH aturan AS (
    SELECT '1 Penyewa LTI > 30%' AS skenario, loan_status, loan_amnt,
           person_home_ownership = 'RENT' AND loan_percent_income > 0.30 AS ditolak FROM credit_risk
    UNION ALL
    SELECT '2 Semua LTI > 30%', loan_status, loan_amnt,
           loan_percent_income > 0.30 FROM credit_risk
    UNION ALL
    SELECT '3 LTI > 30% atau grade D-G', loan_status, loan_amnt,
           loan_percent_income > 0.30 OR loan_grade >= 'D' FROM credit_risk
    UNION ALL
    SELECT 'Pembanding: grade D-G saja', loan_status, loan_amnt,
           loan_grade >= 'D' FROM credit_risk
)
SELECT
    skenario,
    SUM(ditolak) AS pinjaman_ditolak,
    ROUND(100.0 * AVG(ditolak), 1) AS porsi_ditolak_persen,
    SUM(ditolak * loan_status) AS gagal_dihindari,
    ROUND(100.0 * SUM(ditolak * loan_status) / SUM(loan_status), 1) AS gagal_dihindari_persen,
    SUM(ditolak * (1 - loan_status)) AS lancar_hilang,
    ROUND(100.0 * SUM(ditolak * (1 - loan_status)) / SUM(1 - loan_status), 1) AS lancar_hilang_persen,
    ROUND(100.0 * SUM((1 - ditolak) * loan_status) / SUM(1 - ditolak), 2) AS default_rate_tersisa,
    SUM(ditolak * loan_status * loan_amnt) AS nilai_gagal_dihindari,
    SUM(ditolak * (1 - loan_status) * loan_amnt) AS nilai_lancar_hilang
FROM aturan
GROUP BY skenario
ORDER BY skenario;

-- 18. Uji ulang aturan gabungan pada dua kelompok pinjaman yang terpisah.
SELECT
    CASE WHEN loan_id % 10 < 3 THEN 'Kelompok uji (30%)' ELSE 'Kelompok utama (70%)' END AS kelompok,
    COUNT(*) AS total_pinjaman,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_awal,
    ROUND(100.0 * AVG(CASE WHEN NOT (loan_percent_income > 0.30 OR loan_grade >= 'D')
                           THEN loan_status END), 2) AS default_rate_tersisa
FROM credit_risk
GROUP BY kelompok;

-- 19. Apakah bunga cukup menutup risiko? Batas kerugian per pinjaman gagal
--     (persen dari pokok) sebelum bunga SATU tahun dari pinjaman lancar habis.
--     Tenor tidak ada di dataset, jadi ini ukuran kasar.
SELECT
    CASE WHEN loan_grade >= 'D' THEN 'D-G' ELSE loan_grade END AS kelompok_grade,
    ROUND(100.0 * AVG(loan_status), 2) AS default_rate_persen,
    ROUND(AVG(loan_int_rate), 2) AS rata_rata_bunga,
    ROUND((1 - AVG(loan_status)) * AVG(loan_int_rate) / AVG(loan_status), 1) AS batas_kerugian_persen
FROM credit_risk
GROUP BY kelompok_grade
ORDER BY kelompok_grade;

-- 20. Pola yang terlalu sempurna untuk data nyata: kelompok besar yang seluruh
--     pinjamannya gagal bayar tanpa kecuali.
SELECT 'Penyewa, LTI > 30%' AS kelompok, COUNT(*) AS total_pinjaman, SUM(loan_status) AS jumlah_gagal_bayar
FROM credit_risk WHERE person_home_ownership = 'RENT' AND loan_percent_income > 0.30
UNION ALL
SELECT 'KPR, grade D-G, konsolidasi utang atau medis', COUNT(*), SUM(loan_status)
FROM credit_risk WHERE person_home_ownership = 'MORTGAGE' AND loan_grade >= 'D'
  AND loan_intent IN ('DEBTCONSOLIDATION', 'MEDICAL')
UNION ALL
SELECT 'Penyewa, grade D-G, konsolidasi utang', COUNT(*), SUM(loan_status)
FROM credit_risk WHERE person_home_ownership = 'RENT' AND loan_grade >= 'D'
  AND loan_intent = 'DEBTCONSOLIDATION';
