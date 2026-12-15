"""
Simulasi Aliran dan Tetesan Cairan Infus (Tahap 4)
Proyek Fisika Terapan - Mekanika Fluida

Model ideal:
    dP = rho * g * h
    Q  = pi * r^4 * dP / (8 * mu * L)      (Hagen-Poiseuille)
    f  = Q / Vd
    v  = Q / (pi * r^2)
    Re = rho * v * (2r) / mu

Cara menjalankan:
    pip install numpy pandas matplotlib
    python simulasi_infus.py

Keluaran disimpan di folder "hasil_simulasi" (CSV dan PNG).

BATAS MODEL: model pipa tunggal ideal untuk pembelajaran. Bukan panduan
pengaturan laju atau dosis infus pasien.
"""

from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

# ============================================================
# 1. PARAMETER INPUT (ubah di sini)
# ============================================================
G = 9.81            # percepatan gravitasi (m/s^2)
RHO = 1005.2        # massa jenis NaCl 0,9% (kg/m^3)
MU = 0.00107        # viskositas dinamis (Pa.s)
L = 2.00            # panjang selang (m)
VD = 5e-8           # volume satu tetes (m^3), faktor tetes 20 tetes/mL

H_ACUAN = 0.30                          # m
R_ACUAN = 1.50e-3                       # m
VARIASI_H = [0.20, 0.30, 0.40]          # m
VARIASI_R = [1.00e-3, 1.25e-3, 1.50e-3]  # m

FOLDER_HASIL = Path("hasil_simulasi")
TAMPILKAN_GRAFIK = False  # False jika hanya ingin menyimpan PNG


# ============================================================
# 2. FUNGSI PERHITUNGAN
# ============================================================
def tekanan_hidrostatik(rho, g, h):
    """Tekanan pendorong (Pa)."""
    return rho * g * h


def debit(r, dP, mu, L):
    """Debit aliran Hagen-Poiseuille (m^3/s)."""
    return np.pi * r**4 * dP / (8 * mu * L)


def kecepatan_rata(Q, r):
    """Kecepatan rata-rata (m/s)."""
    return Q / (np.pi * r**2)


def reynolds(rho, v, r, mu):
    """Bilangan Reynolds."""
    return rho * v * (2 * r) / mu


def frekuensi_tetes(Q, Vd):
    """Frekuensi tetesan teoritis (tetes/s)."""
    return Q / Vd


def rezim_aliran(Re):
    """Pedoman praktis rezim aliran dalam pipa."""
    if Re < 2300:
        return "Laminar"
    if Re <= 4000:
        return "Transisi"
    return "Turbulen"


def validasi_input(**parameter):
    """Menolak parameter bernilai nol, negatif, atau tidak berhingga."""
    for nama, nilai in parameter.items():
        if not np.all(np.isfinite(nilai)) or np.any(np.asarray(nilai) <= 0):
            raise ValueError(f"Parameter '{nama}' harus bernilai positif: {nilai}")


def simulasi(h, r):
    """Menghitung seluruh besaran untuk satu pasangan h dan r."""
    validasi_input(h=h, r=r, rho=RHO, g=G, mu=MU, L=L, Vd=VD)
    dP = tekanan_hidrostatik(RHO, G, h)
    Q = debit(r, dP, MU, L)
    v = kecepatan_rata(Q, r)
    Re = reynolds(RHO, v, r, MU)
    return {
        "h (m)": h,
        "r (mm)": r * 1000,
        "dP (Pa)": dP,
        "Q (m^3/s)": Q,
        "Q (mL/s)": Q * 1e6,
        "v (m/s)": v,
        "Re": Re,
        "f (tetes/s)": frekuensi_tetes(Q, VD),
        "Rezim": rezim_aliran(Re),
    }


def tabel_skenario(daftar_h, daftar_r):
    """Tabel hasil untuk semua kombinasi h dan r."""
    return pd.DataFrame([simulasi(h, r) for r in daftar_r for h in daftar_h])


def cetak_tabel(judul, df):
    format_kolom = {
        "h (m)": "{:.2f}".format,
        "r (mm)": "{:.2f}".format,
        "dP (Pa)": "{:.2f}".format,
        "Q (m^3/s)": "{:.3e}".format,
        "Q (mL/s)": "{:.3f}".format,
        "v (m/s)": "{:.4f}".format,
        "Re": "{:.2f}".format,
        "f (tetes/s)": "{:.2f}".format,
    }
    print(f"\n=== {judul} ===")
    print(df.to_string(index=False, formatters=format_kolom))


# ============================================================
# 3. VERIFIKASI PROGRAM
# ============================================================
def verifikasi():
    """Mencocokkan program dengan perhitungan acuan dan sifat model."""
    acuan = simulasi(0.30, 1.50e-3)
    uji = [
        ("Q acuan = 2,748 mL/s", np.isclose(acuan["Q (mL/s)"], 2.748, atol=0.002)),
        ("Re acuan = 1095,75", np.isclose(acuan["Re"], 1095.75, atol=0.5)),
        ("f acuan = 54,96 tetes/s", np.isclose(acuan["f (tetes/s)"], 54.96, atol=0.02)),
        ("h 2x -> Q 2x",
         np.isclose(simulasi(0.40, R_ACUAN)["Q (mL/s)"]
                    / simulasi(0.20, R_ACUAN)["Q (mL/s)"], 2.0)),
        ("r 1,5x -> Q 1,5^4x",
         np.isclose(simulasi(H_ACUAN, 1.50e-3)["Q (mL/s)"]
                    / simulasi(H_ACUAN, 1.00e-3)["Q (mL/s)"], 1.5**4)),
    ]
    print("\n=== Verifikasi (parameter dokumen) ===")
    for nama, lolos in uji:
        print(f"[{'LOLOS' if lolos else 'BEDA '}] {nama}")
    print("Catatan: tiga uji pertama akan BEDA jika parameter kontrol diubah.")


# ============================================================
# 4. GRAFIK
# ============================================================
def simpan(fig, nama):
    fig.tight_layout()
    fig.savefig(FOLDER_HASIL / nama, dpi=200)


def grafik_variasi_h():
    h = np.linspace(min(VARIASI_H), max(VARIASI_H), 200)
    Q = debit(R_ACUAN, tekanan_hidrostatik(RHO, G, h), MU, L)
    titik = tabel_skenario(VARIASI_H, [R_ACUAN])

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11, 4.5))
    ax1.plot(h, Q * 1e6)
    ax1.plot(titik["h (m)"], titik["Q (mL/s)"], "o")
    ax1.set(title="Debit terhadap ketinggian", xlabel="h (m)", ylabel="Q (mL/s)")
    ax2.plot(h, frekuensi_tetes(Q, VD), color="tab:green")
    ax2.plot(titik["h (m)"], titik["f (tetes/s)"], "o", color="tab:green")
    ax2.set(title="Frekuensi tetesan teoritis", xlabel="h (m)", ylabel="f (tetes/s)")
    for ax in (ax1, ax2):
        ax.grid(alpha=0.3)
    fig.suptitle(f"Variasi h (r = {R_ACUAN * 1000:.2f} mm)")
    simpan(fig, "grafik_variasi_h.png")


def grafik_variasi_r():
    r = np.linspace(min(VARIASI_R), max(VARIASI_R), 200)
    Q = debit(r, tekanan_hidrostatik(RHO, G, H_ACUAN), MU, L)
    titik = tabel_skenario([H_ACUAN], VARIASI_R)

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11, 4.5))
    ax1.plot(r * 1000, Q * 1e6, color="tab:red")
    ax1.plot(titik["r (mm)"], titik["Q (mL/s)"], "o", color="tab:red")
    ax1.set(title="Debit terhadap jari-jari", xlabel="r (mm)", ylabel="Q (mL/s)")
    ax2.plot(r * 1000, frekuensi_tetes(Q, VD), color="tab:purple")
    ax2.plot(titik["r (mm)"], titik["f (tetes/s)"], "o", color="tab:purple")
    ax2.set(title="Frekuensi tetesan teoritis", xlabel="r (mm)", ylabel="f (tetes/s)")
    for ax in (ax1, ax2):
        ax.grid(alpha=0.3)
    fig.suptitle(f"Variasi r (h = {H_ACUAN:.2f} m)")
    simpan(fig, "grafik_variasi_r.png")


def grafik_profil_kecepatan():
    """u(s) = dP / (4 mu L) * (r^2 - s^2)"""
    fig, ax = plt.subplots(figsize=(7, 4.5))
    dP = tekanan_hidrostatik(RHO, G, H_ACUAN)
    for r in VARIASI_R:
        s = np.linspace(-r, r, 200)
        u = dP / (4 * MU * L) * (r**2 - s**2)
        ax.plot(s * 1000, u, label=f"r = {r * 1000:.2f} mm")
    ax.set(title=f"Profil kecepatan (h = {H_ACUAN:.2f} m)",
           xlabel="posisi radial s (mm)", ylabel="u (m/s)")
    ax.grid(alpha=0.3)
    ax.legend()
    simpan(fig, "grafik_profil_kecepatan.png")


# ============================================================
# 5. PROGRAM UTAMA
# ============================================================
def main():
    FOLDER_HASIL.mkdir(exist_ok=True)

    skenario = {
        "kasus_acuan": ("Kasus acuan", tabel_skenario([H_ACUAN], [R_ACUAN])),
        "variasi_h": ("Variasi h (r tetap)", tabel_skenario(VARIASI_H, [R_ACUAN])),
        "variasi_r": ("Variasi r (h tetap)", tabel_skenario([H_ACUAN], VARIASI_R)),
        "kombinasi": ("Kombinasi h dan r", tabel_skenario(VARIASI_H, VARIASI_R)),
    }
    for nama_file, (judul, df) in skenario.items():
        cetak_tabel(judul, df)
        df.to_csv(FOLDER_HASIL / f"{nama_file}.csv", index=False)

    Re_maks = skenario["kombinasi"][1]["Re"].max()
    print(f"\nRe maksimum: {Re_maks:.0f} ({rezim_aliran(Re_maks)})")

    verifikasi()
    grafik_variasi_h()
    grafik_variasi_r()
    grafik_profil_kecepatan()

    print(f"\nHasil tersimpan di folder: {FOLDER_HASIL.resolve()}")
    print("Hasil adalah model ideal, bukan prediksi klinis.")

    if TAMPILKAN_GRAFIK:
        plt.show()


if __name__ == "__main__":
    main()
