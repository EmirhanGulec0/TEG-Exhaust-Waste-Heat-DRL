function p = teg_param()
%TEG_PARAM  Egzoz TEG – DRL projesinin tüm parametreleri (tek yerde).
%   p = teg_param()
%
%   ">>> DENEY" ile işaretli satırlar, tek TEG deneyinden (İP2–İP3) ölçülen
%   değerlerle GÜNCELLENECEK varsayımlardır. Diğerleri katalog, literatür
%   veya tasarım kararıdır.
%
%   Kaynaklar: Same Sky SPG216-56 veri sayfası (2024); Kanimba ve Tian (2016);
%   Üstüner vd. (2022); Quan vd. (2018); Incropera vd. (2011); AB 2016/587.
%   Author: Emirhan

%% --- TEG modülü (katalog, T_h = 300 °C, T_c = 30 °C) -----------------------
p.Voc_kat = 14.4;  p.R_kat = 2.4;  p.Qh_kat = 365;  p.I_kat = 3.0;  p.dT_kat = 270;
% İletim iletkenliği K: Kanimba ve Tian (2016) sıcak yüz dengesinin katalog
% noktasında tersine çözülmesi  ->  1,052 W/K
p.K = (p.Qh_kat - (p.Voc_kat/p.dT_kat)*p.I_kat*(300+273.15) ...
       + 0.5*p.I_kat^2*p.R_kat) / p.dT_kat;
p.Th_max = 300;  p.Tc_max = 180;               % sürekli çalışma sınırları [°C]

%% --- Isıl dirençler ---------------------------------------------------------
p.R_ch = 0.08;     % >>> DENEY: sıcak taraf temas direnci (bakır–ped–TEG) [K/W]
p.R_cc = 0.04;     % >>> DENEY: soğuk taraf temas direnci (TEG–soğutucu) [K/W]
p.eta_hs = 0.80;   % >>> DENEY: soğutucu kanat/yayılma verimi [-]
p.k_hava = 0.25;   % araç altı etkin hava hızı / araç hızı [-] (varsayım)
p.S_hs = (150*60)/(40*40);      % soğutucu taban alanı oranı (150x60 / 40x40)
p.G0 = 1/7.8;  p.G1 = 0.343;    % referans soğutucu G = G0 + G1*v^0,8 [W/K]

%% --- Egzoz borusu ve kelepçe ----------------------------------------------
p.d_o = 0.0508;  p.t_w = 0.0015;  p.d_i = p.d_o - 2*p.t_w;   % 2 inç boru [m]
p.k_w = 25;                     % boru ısıl iletkenliği (AISI 409) [W/(m K)]
p.L = 0.150;  p.theta = 2*pi;   % kelepçe boyu [m], sarma açısı [rad] (360°)
p.aralik = 0.030;               % art arda birimler arası boşluk [m]

%% --- Motor ve egzoz (Quan vd., 2018 referans aracı) -----------------------
p.V_d = 3.9e-3;  p.eta_v = 0.90;  p.rho_a = 1.16;            % [m^3], [-], [kg/m^3]
p.eta_b = 0.33;  p.H_u = 42.5e6;  p.cp_g = 1030;             % [-], [J/kg], [J/(kg K)]
p.N_rol = 750;   p.P_rol = 1.0;                              % rölanti [d/d], [kW]
p.v_tab = [80 100 120 125];  p.P_tab = [19 30 42 47];       % yol testi noktaları
p.T_rol = 145;                                               % 80 km/h altı gaz [°C]
% Hava özellikleri (Incropera, Tablo A.4): T [K], mu [Pa s], k [W/(m K)], Pr
p.TA = [400 450 500 550 600];
p.MU = [230.1 250.7 270.1 288.4 305.8]*1e-7;
p.KA = [33.8 37.3 40.7 43.9 46.9]*1e-3;
p.PR = [0.690 0.686 0.684 0.683 0.685];

%% --- Ortam ----------------------------------------------------------------
p.T_amb = 35;      % araç altı hava [°C] (varsayım)
p.T_lab = 25;      % laboratuvar ortamı [°C]

%% --- Dönüştürücü (yalnızca simülasyon; MPPT'li alçaltıcı-yükseltici) -----
p.eta_d = 0.85;  p.P_yrd = 0.15;   % verim [-], yardımcı tüketim (MCU+CAN+BMS izleme) [W]
p.V_min = 3.0;   p.V_max = 36;     % giriş gerilimi sınırları [V]

%% --- Yük: LED gündüz farı -------------------------------------------------
p.P_DRL = 5.8;     % ana senaryo [W]
p.P_DRL2 = 15.8;   % karşılaştırma senaryosu [W]

%% --- Yedek pil (4S LiFePO4) ve enerji yönetimi ---------------------------
p.C_Wh = 19.2;                     % 4 x 3,2 V x 1,5 Ah [Wh]
p.SOC_min = 0.15;  p.SOC_max = 0.95;  p.SOC_geri = 0.25;   % pencere ve histerezis
p.eta_sarj = 0.97;  p.eta_desarj = 0.97;
p.tau = 120;       % >>> DENEY: ısıl zaman sabiti [s] (basamak deneyiyle ölçülecek)

%% --- CO2 (AB eko-inovasyon yöntemi, 2016/587) ----------------------------
p.eta_A = 0.67;                    % alternatör verimi
p.VPe_dizel = 0.220;  p.CF_dizel = 2640;     % [l/kWh], [g CO2/l]
p.VPe_benzin = 0.264; p.CF_benzin = 2330;
p.km_yil = 15000;                  % yıllık yol (varsayım) [km]
end
