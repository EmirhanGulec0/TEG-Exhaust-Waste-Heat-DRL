%% TEG_DENEY_INIT  TEG_Deney_Tek.slx (tek TEG fizibilite deneyi) modelinin değişkenleri
%  Bakır sıcaklığı T1 ve fan hızı, araç eşdeğeri beş noktada 20'şer dakika basamak olarak verilir.
%  Author: Emirhan
p = teg_param();
T1_hedef  = [119.3 113.2 158.1 205.1 217.1];   % >>> DENEY: PID ayar noktaları [°C] (s5 çıktısı)
fan_hedef = [0 5.6 6.9 8.3 8.7];               % >>> DENEY: fan ile verilen hava hızı [m/s]
t_adim = 1200;                                 % her noktada bekleme [s]
t = [];  u = [];
for k = 1:numel(T1_hedef)
    t = [t; (k-1)*t_adim; k*t_adim - 1e-3];            %#ok<AGROW>
    u = [u; T1_hedef(k) fan_hedef(k); T1_hedef(k) fan_hedef(k)];   %#ok<AGROW>
end
deney_ts = [t u];
t_son = numel(T1_hedef)*t_adim;
C_h = 20;      % >>> DENEY: TEG sıcak tarafı ısıl kapasitesi [J/K] (seramik + ped, tahmin)
C_c = 150;     % >>> DENEY: soğuk taraf (soğutucu 154 g Al + seramik) ısıl kapasitesi [J/K]
% isil_par = [K R_ch R_cc T_lab C_h C_c S_hs eta_hs G0 G1]
isil_par = [p.K p.R_ch p.R_cc p.T_lab C_h C_c p.S_hs p.eta_hs p.G0 p.G1];
Ts_mppt  = 0.5;    % P&O MPPT örnekleme süresi [s]
RL_mppt  = 20;     % yükseltici çıkışındaki eşdeğer yük [ohm] (R_L > R_iç olmalı)
eta_yuks = 0.80;   % >>> DENEY: yükseltici modül verimi
P_LED    = 3.0;    % >>> SEÇİM: LED yükü [W]
pil_par  = [p.C_Wh p.SOC_min p.SOC_max p.SOC_geri p.eta_sarj p.eta_desarj 1 0.50];
