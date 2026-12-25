function o = periyodik_rejim(P_TEG, p, P_DRL, gun, ort)
%PERIYODIK_REJIM  Aynı sürüş her gün bir kez yapılır; pil durumu günden güne devreder.
%   o = periyodik_rejim(P_TEG, p, P_DRL, gun, ort)
%   gun: toplam gün (vars. 40), ort: ortalaması alınan son gün sayısı (vars. 20)
%   o.pay: son 'ort' günde DRL enerjisinin TEG'den karşılanan payı. Pencere başı ve
%   sonundaki SOC farkı (pilde biriken/eksilen enerji) enerji dengesiyle düzeltilir;
%   böylece başlangıçtaki pil enerjisi TEG'e yazılmaz.
if nargin < 4, gun = 40; end
if nargin < 5, ort = 20; end
durum.SOC = 0.5;  durum.mod3 = false;
Ed = 0;  Ep = 0;  Et = 0;  SOC_a = NaN;
for g = 1:gun
    if g == gun - ort + 1, SOC_a = durum.SOC; end
    [r, durum] = surus_simulasyonu(P_TEG, p, P_DRL, durum);
    if g > gun - ort
        Ed = Ed + r.E_dog;  Ep = Ep + r.E_pil;  Et = Et + r.E_DRL;
    end
end
dE = (durum.SOC - SOC_a)*p.C_Wh*p.eta_desarj;     % pencerede pilde biriken enerji [Wh]
o.pay = min(max((Ed + Ep + dE)/Et, 0), 1);
o.son = r;  o.E_dog = Ed/ort;  o.E_pil = Ep/ort;
end
