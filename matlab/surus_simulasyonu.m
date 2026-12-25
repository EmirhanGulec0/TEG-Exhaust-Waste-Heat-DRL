function [r, durum] = surus_simulasyonu(P_TEG, p, P_DRL, durum)
%SURUS_SIMULASYONU  Bir sürüşte yedek pil SOC'si ve DRL enerji dengesi (enerji yönetimi)
%   [r, durum] = surus_simulasyonu(P_TEG, p, P_DRL, durum)
%   P_TEG: 1 s adımlı net TEG çıkışı [W] (cevrim_ciktisi -> c.P)
%   durum.SOC, durum.mod3: önceki sürüşten devreden pil durumu
%
%   Enerji yönetimi (BMS ile haberleşme varsayımı):
%     Mod 1  P_TEG >= P_DRL             : DRL doğrudan TEG'den, fazlası pile
%     Mod 2  P_TEG <  P_DRL, SOC > %15  : DRL yedek pilden, TEG pili şarj eder
%     Mod 3  SOC <= %15 (SOC %25'e dek) : DRL araç aküsünden, TEG pili şarj eder
%   SOC(t+1) = SOC(t) + (eta_s P_sarj − P_desarj/eta_ds) dt / C_pil
if nargin < 4 || isempty(durum), durum.SOC = 0.5; durum.mod3 = false; end
N = numel(P_TEG);  dt = 1;  C = p.C_Wh*3600;
SOC = durum.SOC;  mod3 = durum.mod3;
r.SOC = zeros(N,1);  r.mod = zeros(N,1);
E_dog = 0;  E_pil = 0;  E_arac = 0;  E_kirp = 0;
for k = 1:N
    P = P_TEG(k);
    if SOC <= p.SOC_min, mod3 = true; end
    if mod3 && SOC >= p.SOC_geri, mod3 = false; end
    P_desarj = 0;
    if mod3
        md = 3;  E_arac = E_arac + P_DRL*dt;  P_sarj = P;
    elseif P >= P_DRL
        md = 1;  E_dog = E_dog + P_DRL*dt;  P_sarj = P - P_DRL;
    else
        md = 2;  E_pil = E_pil + P_DRL*dt;  P_sarj = P;  P_desarj = P_DRL;
    end
    if SOC >= p.SOC_max && P_sarj > 0          % pil dolu: fazlası kırpılır
        E_kirp = E_kirp + P_sarj*dt;  P_sarj = 0;
    end
    SOC = min(SOC + (p.eta_sarj*P_sarj - P_desarj/p.eta_desarj)*dt/C, 1);
    r.SOC(k) = SOC;  r.mod(k) = md;
end
durum.SOC = SOC;  durum.mod3 = mod3;
r.E_dog = E_dog/3600;  r.E_pil = E_pil/3600;  r.E_arac = E_arac/3600;  r.E_kirp = E_kirp/3600;
r.E_DRL = P_DRL*N*dt/3600;
r.pay = (r.E_dog + r.E_pil)/r.E_DRL;
end
