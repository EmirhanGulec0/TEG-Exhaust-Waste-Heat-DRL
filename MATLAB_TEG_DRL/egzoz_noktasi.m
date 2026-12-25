function e = egzoz_noktasi(v, p)
%EGZOZ_NOKTASI  Blok 1: araç hızından egzoz gazı sıcaklığı, devir, güç ve debi
%   e = egzoz_noktasi(v, p)     v [km/h] (skaler)
%
%   80–125 km/h: Quan vd. (2018) yol testi, Tg = 0,1371 N − 74,1 ve V = N/20
%                ->  Tg = 2,742 V − 74,1  (R² = 0,9995)
%   V < 80 km/h: Tg = 145 °C alt sınırı (García-Contreras vd., 2019);
%                N ve P rölanti (750 d/d, 1 kW) ile 80 km/h noktası arasında doğrusal.
%   V > 125 km/h: veri yok, Tg 268,7 °C'de sabit.
%   Debi: ṁ = eta_v rho_a V_d N/120 + P/(eta_b H_u)  (Heywood, 2018)
if v < 80
    e.Tg = p.T_rol;
    e.N = p.N_rol + (1600 - p.N_rol)*v/80;
    e.P_kW = p.P_rol + (19 - p.P_rol)*v/80;
elseif v <= 125
    e.Tg = 2.742*v - 74.1;
    e.N = 20*v;
    e.P_kW = interp1(p.v_tab, p.P_tab, v);
else
    e.Tg = 2.742*125 - 74.1;
    e.N = 20*v;
    e.P_kW = 47;
end
e.mdot = p.eta_v*p.rho_a*p.V_d*e.N/120 + e.P_kW*1e3/(p.eta_b*p.H_u);   % kg/s
e.v_hava = p.k_hava*v/3.6;                                               % m/s
e.Q_yakit = e.P_kW*1e3/p.eta_b;                                          % yakıt gücü [W]
end
