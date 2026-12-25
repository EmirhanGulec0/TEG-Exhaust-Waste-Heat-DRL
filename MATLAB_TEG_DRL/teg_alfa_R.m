function [alpha, R] = teg_alfa_R(Th, Tc)
%TEG_ALFA_R  Blok 3: sıcaklığa bağlı Seebeck katsayısı ve iç direnç (SPG216-56)
%   [alpha, R] = teg_alfa_R(Th, Tc)      Th, Tc [°C]  ->  alpha [V/K], R [ohm]
%
%   Üstüner vd. (2022) yaklaşımı: alpha ve R_iç sabit alınmaz; üreticinin
%   "Open Circuit Voltage vs Th" ve "Matched Load Resistance vs Th" eğrileri
%   (Tc = 30/50/80/100 °C) sayısallaştırılıp en küçük kareler ile uydurulmuş,
%   katalog noktasından (300/30 °C: 14,4 V, 2,4 ohm) geçecek şekilde sabitlenmiştir.
%   Geçerlilik: Th 30–300 °C, Tc 30–100 °C.  Bağımsız kontrol (uyumlu yük akımı): ≤ %4.
%   >>> DENEY: İP2'de V–I taramasından ölçülen alpha(T) ve R(T) ile güncellenecek.
Tm = (Th + Tc)/2;
alpha = 14.4/270 + 4.05e-5*(Tm - 165);
R = 1.6125 + 1.5092e-3*Th + 1.2608e-5*Th.^2 - 2.9629e-8*Th.^3 + 0.00795*(Tc - 30);
end
