function u = teg_birim_isil(I, T_kaynak, R_sicak, R_soguk, T_ort, Th0, Tc0)
%TEG_BIRIM_ISIL  Blok 2 + 3: verilen akımda bir TEG biriminin yüz sıcaklıkları
%   u = teg_birim_isil(I, T_kaynak, R_sicak, R_soguk, T_ort, Th0, Tc0)
%   T_kaynak: egzoz gazı (araç) veya bakır kelepçe (deney) sıcaklığı [°C]
%   R_sicak, R_soguk: TEG'in sıcak ve soğuk tarafındaki dış dirençler [K/W]
%   T_ort: ortam [°C];  Th0, Tc0: ilk tahmin [°C]
%
%   Kanimba ve Tian (2016) enerji dengesi (Peltier terimlerinde T Kelvin):
%     Qh = (Tk − Th)/R_sicak = K (Th − Tc) + alpha I Th − ½ I² R
%     Qc = (Tc − To)/R_soguk = K (Th − Tc) + alpha I Tc + ½ I² R
%   I sabitken T_h ve T_c için 2x2 doğrusal sistemdir; alpha(T) ve R(T)
%   (Üstüner vd., 2022) her adımda güncellenir.
persistent K
if isempty(K)
    p = teg_param();  K = p.K;
end
TkK = T_kaynak + 273.15;  ToK = T_ort + 273.15;
Th = Th0 + 273.15;  Tc = Tc0 + 273.15;
for it = 1:50
    [alpha, R] = teg_alfa_R(Th - 273.15, Tc - 273.15);
    A = [1/R_sicak + K + alpha*I, -K; -K, 1/R_soguk + K - alpha*I];
    b = [TkK/R_sicak + 0.5*I^2*R; ToK/R_soguk + 0.5*I^2*R];
    T = A\b;
    if abs(T(1) - Th) < 1e-9 && abs(T(2) - Tc) < 1e-9
        Th = T(1); Tc = T(2); break;
    end
    Th = T(1);  Tc = T(2);
end
[alpha, R] = teg_alfa_R(Th - 273.15, Tc - 273.15);
u.Th = Th - 273.15;  u.Tc = Tc - 273.15;  u.dT = Th - Tc;
u.alpha = alpha;  u.R = R;  u.Voc = alpha*(Th - Tc);
u.Qh = K*(Th - Tc) + alpha*I*Th - 0.5*I^2*R;
u.Qc = K*(Th - Tc) + alpha*I*Tc + 0.5*I^2*R;
end
