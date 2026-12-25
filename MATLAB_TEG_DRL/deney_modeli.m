function d = deney_modeli(T_cu, v_fan, yuk, p, RL)
%DENEY_MODELI  Fizibilite deneyi: silindirik rezistans + bakır kelepçe + 1 TEG + soğutucu
%   d = deney_modeli(T_cu, v_fan, yuk, p)
%   d = deney_modeli(T_cu, v_fan, 'R', p, RL)
%   T_cu : PID ile ayarlanan bakır kelepçe (ısıtıcı yüzeyi) sıcaklığı [°C]
%   v_fan: soğutucu üzerindeki hava hızı [m/s] (araç altı akışı temsil eden fan)
%   yuk  : 'mpp' (R_L = R_iç), 'R' (verilen yük direnci RL), 'acik' (yüksüz)
%
%   Isıl yol: ısıtıcı -> bakır (T_cu) -> R_ch -> TEG (Th, Tc) -> R_cc + R_hs(v) -> T_lab
%   Araçtaki gaz tarafı direnci (R_g) bu düzenekte yoktur; T_cu, araç modelinin
%   hesapladığı boru dış yüzeyi sıcaklığına ayarlanarak her araç hızı temsil edilir.
%   Isıtıcı gücü: P_isitici = Qh + (T_cu − T_lab)/R_kayip  (kayıp, kalibrasyon deneyiyle bulunur)
if nargin < 5, RL = []; end
R_kayip = 6.0;     % >>> DENEY: yalıtılmış kelepçenin ortama kayıp direnci [K/W] (kalibrasyonla)
R_sicak = p.R_ch;
R_soguk = p.R_cc + R_sogutucu(v_fan, p);
I = 0;  Th = 0.8*T_cu + 0.2*p.T_lab;  Tc = p.T_lab + 10;
for k = 1:400
    u = teg_birim_isil(I, T_cu, R_sicak, R_soguk, p.T_lab, Th, Tc);
    Th = u.Th;  Tc = u.Tc;
    switch yuk
        case 'mpp',  I_yeni = u.Voc/(2*u.R);
        case 'R',    I_yeni = u.Voc/(u.R + RL);
        otherwise,   I_yeni = 0;
    end
    if abs(I_yeni - I) < 1e-10, I = I_yeni; break; end
    I = 0.5*I + 0.5*I_yeni;
end
u = teg_birim_isil(I, T_cu, R_sicak, R_soguk, p.T_lab, Th, Tc);
d.T_cu = T_cu;  d.v_fan = v_fan;  d.Th = u.Th;  d.Tc = u.Tc;  d.dT = u.dT;
d.alpha = u.alpha;  d.R = u.R;  d.Voc = u.Voc;  d.I = I;  d.V = u.Voc - I*u.R;
d.P = d.V*I;  d.Qh = u.Qh;  d.Qc = u.Qc;  d.eta_TEG = d.P/max(u.Qh, eps);
d.Q_kayip = (T_cu - p.T_lab)/R_kayip;
d.P_isitici = u.Qh + d.Q_kayip;
d.eta_duzenek = d.P/d.P_isitici;
% Carnot sınırı ve modül ZT'si (karşılaştırma için)
ThK = u.Th + 273.15;  TcK = u.Tc + 273.15;  Tort = (ThK + TcK)/2;
d.ZT = u.alpha^2/(u.R*p.K)*Tort;
d.eta_carnot = 1 - TcK/ThK;
d.eta_max = d.eta_carnot*(sqrt(1 + d.ZT) - 1)/(sqrt(1 + d.ZT) + TcK/ThK);
end
