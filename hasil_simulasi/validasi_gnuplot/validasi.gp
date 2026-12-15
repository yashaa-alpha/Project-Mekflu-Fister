# =====================================================================
# validasi.gp  -  Verifikasi independen paper "Flow Rate and Drop Frequency
# in Gravity Infusion" (Mahbubi & Himaseta, 2026) memakai gnuplot.
#
# Model (Eq. 1, 5-8 paper):
#   dP = rho g h ;  Q = pi r^4 dP / (8 mu L) ;  f = Q/Vd
#   v  = Q/(pi r^2) ;  Re = rho v (2r) / mu
#
# Isi:  A. Tabel 2   (hitung tangan vs Python, kasus acuan)
#       B. Tabel 3-5 (variasi h, variasi r, 9 kombinasi)
#       C. Klaim tambahan (rasio, sensitivitas, profil kecepatan, Sec. 6.3)
#       D. Silang-cek terhadap keluaran simulasi_infus.py (CSV)
#       E. Kemiringan log-log (Q ~ h^1, Q ~ r^4) lewat fit
#       F. Tujuh gambar PNG
#
# Kriteria LOLOS: |model - paper| <= 0.5 satuan digit terakhir yang dicetak
# paper (artinya selisih hanya berasal dari pembulatan di paper).
#
# Jalankan:  gnuplot validasi.gp
# =====================================================================
reset session
set macros
set fit quiet
set fit errorvariables
OUT = "hasil_validasi/"
set fit logfile OUT."fit.log"

# ---------------- parameter (Tabel 1 paper) --------------------------
g   = 9.81
rho = 1005.2
mu  = 1.07e-3
L   = 2.00
Vd  = 5e-8

# r dalam mm, h dalam m, Q dalam mL/s
dP(h)    = rho*g*h
Q(h,r)   = pi*(r*1e-3)**4*dP(h)/(8*mu*L)*1e6
vm(h,r)  = Q(h,r)*1e-6/(pi*(r*1e-3)**2)
Re(h,r)  = rho*vm(h,r)*2*(r*1e-3)/mu
fr(h,r)  = Q(h,r)*1e-6/Vd
u(s,r)   = (abs(s)<=r) ? dP(0.30)/(4*mu*L)*((r*1e-3)**2-(s*1e-3)**2) : 1/0

ok(m,p,d)  = (abs(m-p) <= 0.5*10.0**(-d)*1.0001) ? 1 : 0
rel(m,p)   = 100.0*abs(m-p)/abs(p)
line(l,m,p,d) = sprintf("  %-30s %14.7g %14.7g %10.2e%%  %s", l, m, p, rel(m,p), ok(m,p,d) ? "LOLOS" : "BEDA")
CHK = "print line(lbl,mv,pv,dd); ntot=ntot+1; npass=npass+ok(mv,pv,dd)"
HDR = "print sprintf('  %-30s %14s %14s %11s  %s','besaran','model(gnuplot)','paper','galat rel.','status')"

ntot = 0 ; npass = 0

# ---------------- data tabel paper -----------------------------------
T5 = "paper_tabel5.dat"
array H3[3]  = [0.20, 0.30, 0.40]
array T3P[3] = [1972.20, 2958.30, 3944.40]
array T3Q[3] = [1.8322, 2.7482, 3.6643]
array T3F[3] = [36.643, 54.965, 73.286]
array T3R[3] = [730.50, 1095.75, 1461.00]
array R4[3]  = [1.00, 1.25, 1.50]
array T4Q[3] = [0.5429, 1.3253, 2.7482]
array T4F[3] = [10.857, 26.507, 54.965]
array T4R[3] = [324.67, 634.11, 1095.75]

set print OUT."tabel3.dat"
do for [i=1:3] { print sprintf("%g %g %g %g %g", H3[i], T3P[i], T3Q[i], T3F[i], T3R[i]) }
set print OUT."tabel4.dat"
do for [i=1:3] { print sprintf("%g %g %g %g", R4[i], T4Q[i], T4F[i], T4R[i]) }

# ======================= LAPORAN TEKS ================================
set print OUT."laporan_validasi.txt"
print "================================================================"
print " VALIDASI GNUPLOT - Paper Aliran & Tetesan Infus (gravity-fed)"
print sprintf(" gnuplot %.1f", GPVAL_VERSION)."  |  rho=1005.2  mu=1.07e-3  L=2.00  Vd=5e-8"
print "================================================================"

# ---- A. Tabel 2 ----------------------------------------------------
print "\n[A] Tabel 2 - kasus acuan h=0.30 m, r=1.50 mm"
@HDR
h=0.30 ; r=1.50
lbl="dP (Pa)"       ; mv=dP(h)        ; pv=2958.3036 ; dd=4 ; @CHK
lbl="Q (mL/s)"      ; mv=Q(h,r)       ; pv=2.748235  ; dd=6 ; @CHK
lbl="v (m/s)"       ; mv=vm(h,r)      ; pv=0.388796  ; dd=6 ; @CHK
lbl="Re"            ; mv=Re(h,r)      ; pv=1095.7499 ; dd=4 ; @CHK
lbl="f (tetes/s)"   ; mv=fr(h,r)      ; pv=54.9647   ; dd=4 ; @CHK

# ---- B. Tabel 3 ----------------------------------------------------
print "\n[B1] Tabel 3 - variasi h (r = 1.50 mm)"
@HDR
do for [i=1:3] {
  h=H3[i] ; r=1.50
  lbl=sprintf("h=%.2f dP (Pa)",h)    ; mv=dP(h)    ; pv=T3P[i] ; dd=2 ; @CHK
  lbl=sprintf("h=%.2f Q (mL/s)",h)   ; mv=Q(h,r)   ; pv=T3Q[i] ; dd=4 ; @CHK
  lbl=sprintf("h=%.2f f (tetes/s)",h); mv=fr(h,r)  ; pv=T3F[i] ; dd=3 ; @CHK
  lbl=sprintf("h=%.2f Re",h)         ; mv=Re(h,r)  ; pv=T3R[i] ; dd=2 ; @CHK
}
# ---- Tabel 4 -------------------------------------------------------
print "\n[B2] Tabel 4 - variasi r (h = 0.30 m)"
@HDR
do for [i=1:3] {
  h=0.30 ; r=R4[i]
  lbl=sprintf("r=%.2f Q (mL/s)",r)    ; mv=Q(h,r)  ; pv=T4Q[i] ; dd=4 ; @CHK
  lbl=sprintf("r=%.2f f (tetes/s)",r) ; mv=fr(h,r) ; pv=T4F[i] ; dd=3 ; @CHK
  lbl=sprintf("r=%.2f Re",r)          ; mv=Re(h,r) ; pv=T4R[i] ; dd=2 ; @CHK
}
# ---- Tabel 5 -------------------------------------------------------
print "\n[B3] Tabel 5 - sembilan kombinasi h dan r"
@HDR
array EQ[9]; array EF[9]; array ER[9]; array BQ[9]; array BF[9]; array BR[9]
array HH[9]; array RR[9]; array QP[9]; array QM[9]; array FP[9]; array FM[9]; array RP[9]; array RM[9]
do for [i=0:8] {
  stats T5 every ::i::i using 1 nooutput ; h=STATS_max
  stats T5 every ::i::i using 2 nooutput ; r=STATS_max
  stats T5 every ::i::i using 3 nooutput ; qp=STATS_max
  stats T5 every ::i::i using 4 nooutput ; fp=STATS_max
  stats T5 every ::i::i using 5 nooutput ; rp=STATS_max
  lbl=sprintf("h=%.2f r=%.2f Q",h,r) ; mv=Q(h,r)  ; pv=qp ; dd=4 ; @CHK
  lbl=sprintf("h=%.2f r=%.2f f",h,r) ; mv=fr(h,r) ; pv=fp ; dd=3 ; @CHK
  lbl=sprintf("h=%.2f r=%.2f Re",h,r); mv=Re(h,r) ; pv=rp ; dd=2 ; @CHK
  HH[i+1]=h ; RR[i+1]=r ; QP[i+1]=qp ; QM[i+1]=Q(h,r) ; FP[i+1]=fp ; FM[i+1]=fr(h,r) ; RP[i+1]=rp ; RM[i+1]=Re(h,r)
  EQ[i+1]=rel(Q(h,r),qp) ; EF[i+1]=rel(fr(h,r),fp) ; ER[i+1]=rel(Re(h,r),rp)
  BQ[i+1]=100*0.5e-4/qp ; BF[i+1]=100*0.5e-3/fp ; BR[i+1]=100*0.5e-2/rp
}

# ---- C. Klaim tambahan ---------------------------------------------
print "\n[C] Klaim tambahan di teks paper"
@HDR
lbl="rasio Qmax/Qmin (Sec 5.3)"  ; mv=Q(0.4,1.5)/Q(0.2,1.0) ; pv=10.125 ; dd=3 ; @CHK
lbl="h 2x -> rasio Q (Sec 4.2)"  ; mv=Q(0.4,1.5)/Q(0.2,1.5) ; pv=2.0    ; dd=3 ; @CHK
lbl="r 1.5x -> rasio Q"          ; mv=Q(0.3,1.5)/Q(0.3,1.0) ; pv=5.0625 ; dd=4 ; @CHK
lbl="kenaikan Q akibat r +50 (%)"; mv=100*(Q(0.3,1.5)/Q(0.3,1.0)-1) ; pv=406.25 ; dd=2 ; @CHK
e=1e-6
lbl="sensitivitas S_h"           ; mv=(Q(0.3*(1+e),1.5)-Q(0.3*(1-e),1.5))/(2*e*Q(0.3,1.5)) ; pv=1 ; dd=3 ; @CHK
lbl="sensitivitas S_r"           ; mv=(Q(0.3,1.5*(1+e))-Q(0.3,1.5*(1-e)))/(2*e*Q(0.3,1.5)) ; pv=4 ; dd=3 ; @CHK
array VMX[3] = [0.3456, 0.5400, 0.7776]
array VMN[3] = [0.1728, 0.2700, 0.3888]
do for [i=1:3] {
  r=R4[i] ; h=0.30
  lbl=sprintf("r=%.2f v_maks (m/s)",r) ; mv=u(0,r)     ; pv=VMX[i] ; dd=4 ; @CHK
  lbl=sprintf("r=%.2f v_rata (m/s)",r) ; mv=vm(h,r)    ; pv=VMN[i] ; dd=4 ; @CHK
  lbl=sprintf("r=%.2f v_maks/v_rata",r); mv=u(0,r)/vm(h,r) ; pv=2.0 ; dd=3 ; @CHK
}
lbl="T_min = 1/f_maks (ms)"      ; mv=1000.0/fr(0.4,1.5)    ; pv=13.64 ; dd=2 ; @CHK
lbl="kuantisasi 0.1ms/Tmin (%)"  ; mv=100*0.1/(1000.0/fr(0.4,1.5)) ; pv=0.73 ; dd=2 ; @CHK
lbl="respons min 10*f_maks (Hz)" ; mv=10*fr(0.4,1.5)        ; pv=733   ; dd=0 ; @CHK
lbl="Re maksimum (< 2300)"       ; mv=Re(0.4,1.5)           ; pv=1461  ; dd=0 ; @CHK
lbl="f minimum (tetes/s)"        ; mv=fr(0.2,1.0)           ; pv=7.238 ; dd=3 ; @CHK
lbl="f maksimum (tetes/s)"       ; mv=fr(0.4,1.5)           ; pv=73.286; dd=3 ; @CHK

# ---- D. Silang-cek dengan simulasi_infus.py ------------------------
PY = "pyref/hasil_simulasi/kombinasi.csv"
print "\n[D] Silang-cek gnuplot vs keluaran simulasi_infus.py (kombinasi.csv, presisi penuh)"
print sprintf("  %-34s %14s %14s", "besaran", "maks galat rel (%)", "status")
set datafile separator comma
dq=0 ; dv=0 ; dr=0 ; df=0 ; dd_=0
do for [i=0:8] {
  stats PY skip 1 every ::i::i using 1 nooutput ; h=STATS_max
  stats PY skip 1 every ::i::i using 2 nooutput ; r=STATS_max
  stats PY skip 1 every ::i::i using 3 nooutput ; pdp=STATS_max
  stats PY skip 1 every ::i::i using 5 nooutput ; pq=STATS_max
  stats PY skip 1 every ::i::i using 6 nooutput ; pv_=STATS_max
  stats PY skip 1 every ::i::i using 7 nooutput ; pre=STATS_max
  stats PY skip 1 every ::i::i using 8 nooutput ; pf=STATS_max
  dd_ = (rel(dP(h),pdp) > dd_) ? rel(dP(h),pdp) : dd_
  dq  = (rel(Q(h,r),pq) > dq)  ? rel(Q(h,r),pq) : dq
  dv  = (rel(vm(h,r),pv_) > dv)? rel(vm(h,r),pv_) : dv
  dr  = (rel(Re(h,r),pre) > dr)? rel(Re(h,r),pre) : dr
  df  = (rel(fr(h,r),pf) > df) ? rel(fr(h,r),pf) : df
}
set datafile separator whitespace
tolpy = 1e-9
array DD[5] = [dd_, dq, dv, dr, df]
array NM[5] = ["dP", "Q", "v", "Re", "f"]
do for [i=1:5] {
  print sprintf("  %-34s %14.3e   %s", NM[i], DD[i], DD[i] < tolpy ? "LOLOS" : "BEDA")
  ntot = ntot+1 ; npass = npass + (DD[i] < tolpy ? 1 : 0)
}

# ---- E. Kemiringan log-log -----------------------------------------
set print OUT."slope_h.dat"
do for [i=1:3] { print sprintf("%g %g", H3[i], T3Q[i]) }
set print OUT."slope_r.dat"
do for [i=1:3] { print sprintf("%g %g", R4[i], T4Q[i]) }
set print OUT."laporan_validasi.txt" append
a1=0.5 ; b1=1.2 ; a2=-0.5 ; b2=3.5
fit a1+b1*x OUT."slope_h.dat" using (log10($1)):(log10($2)) via a1,b1
sbh = b1 ; sbh_e = b1_err
fit a2+b2*x OUT."slope_r.dat" using (log10($1)):(log10($2)) via a2,b2
sbr = b2 ; sbr_e = b2_err
print "\n[E] Eksponen dari fit log-log atas angka Q yang dicetak paper"
print sprintf("  Q ~ h^n : n = %.4f +/- %.4f   (teori 1)  %s", sbh, sbh_e, abs(sbh-1)<0.01 ? "LOLOS":"BEDA")
print sprintf("  Q ~ r^n : n = %.4f +/- %.4f   (teori 4)  %s", sbr, sbr_e, abs(sbr-4)<0.02 ? "LOLOS":"BEDA")
ntot = ntot+2 ; npass = npass + (abs(sbh-1)<0.01) + (abs(sbr-4)<0.02)

print "\n================================================================"
print sprintf(" RINGKASAN: %d dari %d pemeriksaan LOLOS", npass, ntot)
print "================================================================"
print " Catatan: ini verifikasi matematis-komputasional (implementasi ketiga"
print " yang independen), bukan validasi eksperimen. Validasi fisik butuh"
print " data Q hasil ukur (lihat Eq. 11 paper)."
set print

# ---- tabel perbandingan untuk plot ---------------------------------
set print OUT."perbandingan.dat"
print "# i h r Qpaper Qmodel fpaper fmodel Repaper Remodel errQ% errf% errRe% boundQ% boundf% boundRe%"
do for [i=1:9] {
  print sprintf("%d %g %g %g %.8g %g %.8g %g %.8g %.3e %.3e %.3e %.3e %.3e %.3e", i, HH[i], RR[i], QP[i], QM[i], FP[i], FM[i], RP[i], RM[i], EQ[i], EF[i], ER[i], BQ[i], BF[i], BR[i])
}
set print
CMP = OUT."perbandingan.dat"

# ======================= GAMBAR ======================================
set terminal pngcairo enhanced size 1100,520 font "Sans,11"
set grid lc rgb "#cccccc"
set key top left
set samples 300

# --- Gambar 1: variasi h -------------------------------------------
set output OUT."fig1_validasi_variasi_h.png"
set multiplot layout 1,2 title "Validasi Tabel 3: variasi h (r = 1.50 mm)"
set xlabel "h (m)" ; set ylabel "Q (mL/s)" ; set xrange [0.18:0.42]
plot Q(x,1.5) w l lw 2 lc rgb "#1f77b4" t "model (gnuplot)", \
     OUT."tabel3.dat" u 1:3 w p pt 6 ps 2 lw 2 lc rgb "#d62728" t "paper (Tabel 3)"
set ylabel "f (tetes/s)"
plot fr(x,1.5) w l lw 2 lc rgb "#2ca02c" t "model (gnuplot)", \
     OUT."tabel3.dat" u 1:4 w p pt 6 ps 2 lw 2 lc rgb "#d62728" t "paper (Tabel 3)"
unset multiplot

# --- Gambar 2: variasi r -------------------------------------------
set output OUT."fig2_validasi_variasi_r.png"
set multiplot layout 1,2 title "Validasi Tabel 4: variasi r (h = 0.30 m)"
set xlabel "r (mm)" ; set ylabel "Q (mL/s)" ; set xrange [0.95:1.55]
plot Q(0.3,x) w l lw 2 lc rgb "#1f77b4" t "model (gnuplot)", \
     OUT."tabel4.dat" u 1:2 w p pt 6 ps 2 lw 2 lc rgb "#d62728" t "paper (Tabel 4)"
set ylabel "f (tetes/s)"
plot fr(0.3,x) w l lw 2 lc rgb "#9467bd" t "model (gnuplot)", \
     OUT."tabel4.dat" u 1:3 w p pt 6 ps 2 lw 2 lc rgb "#d62728" t "paper (Tabel 4)"
unset multiplot

# --- Gambar 3: parity plot -----------------------------------------
set output OUT."fig3_parity_paper_vs_model.png"
set multiplot layout 1,2 title "Validasi Tabel 5: paper vs model (9 kombinasi)"
set logscale xy ; set autoscale ; set key top left
set xlabel "Q paper (mL/s)" ; set ylabel "Q model (mL/s)"
plot x w l dt 2 lc rgb "#555555" t "y = x", CMP u 4:5 w p pt 7 ps 1.6 lc rgb "#1f77b4" t "9 kombinasi"
set xlabel "f paper (tetes/s)" ; set ylabel "f model (tetes/s)"
plot x w l dt 2 lc rgb "#555555" t "y = x", CMP u 6:7 w p pt 7 ps 1.6 lc rgb "#2ca02c" t "9 kombinasi"
unset multiplot
unset logscale

# --- Gambar 4: galat relatif vs batas pembulatan -------------------
set terminal pngcairo enhanced size 1100,600 font "Sans,11"
set output OUT."fig4_galat_relatif.png"
set title "Galat relatif model terhadap paper vs batas pembulatan paper"
set logscale y ; set yrange [1e-7:1]
set xrange [0.5:9.5] ; set xtics rotate by -30
set xlabel "kombinasi (h/r)" ; set ylabel "galat relatif (%)"
set key outside right top
plot CMP u 1:10:xtic(sprintf("%.2f/%.2f",$2,$3)) w p pt 7 ps 1.4 lc rgb "#1f77b4" t "galat Q", \
     CMP u 1:11 w p pt 9 ps 1.4 lc rgb "#2ca02c" t "galat f", \
     CMP u 1:12 w p pt 11 ps 1.4 lc rgb "#d62728" t "galat Re", \
     CMP u 1:13 w l dt 2 lc rgb "#1f77b4" t "batas pembulatan Q", \
     CMP u 1:14 w l dt 2 lc rgb "#2ca02c" t "batas pembulatan f", \
     CMP u 1:15 w l dt 2 lc rgb "#d62728" t "batas pembulatan Re"
unset logscale y ; unset title ; set xtics norotate ; set xtics auto

# --- Gambar 5: Reynolds --------------------------------------------
set terminal pngcairo enhanced size 1000,560 font "Sans,11"
set output OUT."fig5_reynolds_vs_batas_laminar.png"
set title "Bilangan Reynolds 9 kombinasi (model) vs batas laminar"
set style fill solid 0.6 border -1 ; set boxwidth 0.6
set xrange [0.4:9.6] ; set yrange [0:2600] ; set xtics rotate by -30
set xlabel "kombinasi (h/r)" ; set ylabel "Re" ; set key top left
plot CMP u 1:9:xtic(sprintf("%.2f/%.2f",$2,$3)) w boxes lc rgb "#1f77b4" t "Re model", \
     2300 w l lw 2 lc rgb "#d62728" t "Re = 2300 (batas laminar)", \
     CMP u 1:8 w p pt 6 ps 1.6 lw 2 lc rgb "black" t "Re paper"
unset title ; set xtics norotate ; set xtics auto ; set autoscale y

# --- Gambar 6: profil kecepatan ------------------------------------
$VMAX << EOD
1.00 0.3456
1.25 0.5400
1.50 0.7776
EOD
set output OUT."fig6_profil_kecepatan.png"
set title "Profil kecepatan u(s) (h = 0.30 m): model vs v_{maks} paper"
set xlabel "posisi radial s (mm)" ; set ylabel "u (m/s)"
set xrange [-1.6:1.6] ; set yrange [0:0.85] ; set key top right
plot u(x,1.00) w l lw 2 lc rgb "#1f77b4" t "r = 1.00 mm", \
     u(x,1.25) w l lw 2 lc rgb "#ff7f0e" t "r = 1.25 mm", \
     u(x,1.50) w l lw 2 lc rgb "#2ca02c" t "r = 1.50 mm", \
     $VMAX u (0):2 w p pt 6 ps 2 lw 2 lc rgb "#d62728" t "v_{maks} paper (Sec. 5.5)"
unset title

# --- Gambar 7: kemiringan log-log ----------------------------------
set terminal pngcairo enhanced size 1100,520 font "Sans,11"
set output OUT."fig7_kemiringan_loglog.png"
set multiplot layout 1,2 title "Eksponen dari data paper (fit log-log)"
set autoscale ; set key top left
set xlabel "log_{10} h" ; set ylabel "log_{10} Q"
plot OUT."slope_h.dat" u (log10($1)):(log10($2)) w p pt 7 ps 1.8 lc rgb "#d62728" t "paper (Tabel 3)", \
     a1+b1*x w l lw 2 lc rgb "#1f77b4" t sprintf("fit: n = %.3f (teori 1)", sbh)
set xlabel "log_{10} r"
plot OUT."slope_r.dat" u (log10($1)):(log10($2)) w p pt 7 ps 1.8 lc rgb "#d62728" t "paper (Tabel 4)", \
     a2+b2*x w l lw 2 lc rgb "#9467bd" t sprintf("fit: n = %.3f (teori 4)", sbr)
unset multiplot
set output
