%% TEG_DRL_ARAC_INIT  TEG_DRL_Arac.slx Simulink modelinin değişkenleri (taban çalışma alanı)
%  Model açılırken ve her simülasyon başında otomatik çalışır (PreLoadFcn / InitFcn).
%  Author: Emirhan
p = teg_param();
n_TEG   = 4;     % >>> SEÇİM: seri TEG (kelepçe birimi) sayısı, 1–8
senaryo = 2;     % >>> SEÇİM: 1 = WLTC, 2 = WLTC + 30 dk 110 km/h, 3 = 60 dk 120 km/h
if ~exist('TB', 'var') || numel(TB) < 8
    if ~exist('pnet_tablolari.mat', 'file'), tablolari_hesapla; end
    load('pnet_tablolari.mat', 'TB');
end
tb = TB{n_TEG};
switch senaryo
    case 1, hiz = wltc_sinif3b();
    case 2, hiz = [wltc_sinif3b(); 110*ones(1800,1)];
    otherwise, hiz = 120*ones(3600,1);
end
hiz_ts = [(0:numel(hiz)-1)', hiz(:)];
t_son = numel(hiz) - 1;
% pil_par = [C_Wh SOC_min SOC_max SOC_geri eta_sarj eta_desarj dt SOC0]
pil_par = [p.C_Wh p.SOC_min p.SOC_max p.SOC_geri p.eta_sarj p.eta_desarj 1 0.25];   % >>> SEÇİM: SOC0
