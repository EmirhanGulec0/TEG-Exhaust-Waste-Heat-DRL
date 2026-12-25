function s = teg_dizi(v, n, mod, p, Tg_etkin)
%TEG_DIZI  Blok 1–4: egzoz borusunda art arda n kelepçe birimi (seri bağlı TEG)
%   s = teg_dizi(v, n, mod, p)
%   s = teg_dizi(v, n, mod, p, Tg_etkin)   % ısıl gecikmeli giriş gazı sıcaklığı [°C]
%
%   mod = 'mpp'          : ideal yük uyumu (R_L = R_iç), dönüştürücü kaybı yok
%         'donusturucu'  : kısıtlı MPPT'li alçaltıcı-yükseltici (simülasyon):
%                          V_ref = min(max(V_oc/2, V_min), V_max),
%                          I = (V_oc − V_ref)/R_dizi,  P_net = eta_d V_ref I − P_yrd
%         'acik'         : yüksüz (I = 0)
%   Her birim kendi 150 mm / 360° kelepçesinde; gaz birimden birime soğur:
%     Tg(k+1) = Tg(k) − Qh(k)/(ṁ cp)
e = egzoz_noktasi(v, p);
Tg_in = e.Tg;
if nargin >= 5 && ~isempty(Tg_etkin), Tg_in = Tg_etkin; end
I = 0;  Th0 = 0.6*Tg_in + 0.4*p.T_amb;  Tc0 = p.T_amb + 10;
Th = Th0*ones(1,n);  Tc = Tc0*ones(1,n);
calisiyor = true;
for k = 1:400
    Tg = Tg_in;  Voc = 0;  Rs = 0;  Qh = zeros(1,n);  Qc = zeros(1,n);  Tgk = zeros(1,n);
    for j = 1:n
        r = isil_direncler(Tg, e.mdot, e.v_hava, p);
        u = teg_birim_isil(I, Tg, r.R_sicak, r.R_soguk, p.T_amb, Th(j), Tc(j));
        Th(j) = u.Th;  Tc(j) = u.Tc;  Qh(j) = u.Qh;  Qc(j) = u.Qc;  Tgk(j) = Tg;
        Voc = Voc + u.Voc;  Rs = Rs + u.R;
        Tg = Tg - u.Qh/(e.mdot*p.cp_g);
    end
    switch mod
        case 'mpp'
            Vref = Voc/2;
        case 'donusturucu'
            if Voc <= p.V_min
                Vref = Voc;  calisiyor = false;
            else
                Vref = min(max(Voc/2, p.V_min), p.V_max);  calisiyor = true;
            end
        otherwise   % 'acik'
            Vref = Voc;
    end
    I_yeni = max((Voc - Vref)/Rs, 0);
    if abs(I_yeni - I) < 1e-10, I = I_yeni; break; end
    I = 0.5*I + 0.5*I_yeni;
end
s.v = v;  s.n = n;  s.e = e;  s.Tg_in = Tg_in;  s.Tg_birim = Tgk;
s.Th = Th;  s.Tc = Tc;  s.dT = Th - Tc;  s.Qh = Qh;  s.Qc = Qc;
s.Voc = Voc;  s.R = Rs;  s.I = I;  s.V = Voc - I*Rs;  s.P_in = s.V*I;
if strcmp(mod,'donusturucu')
    if calisiyor && I > 0
        s.P_net = max(p.eta_d*s.P_in - p.P_yrd, 0);
    else
        s.P_net = 0;
    end
else
    s.P_net = s.P_in;
end
s.eta_TEG = s.P_in/max(sum(Qh), eps);
s.Q_egz = e.mdot*p.cp_g*(Tg_in - p.T_amb);      % TEG konumunda egzoz ısıl gücü [W]
s.L_boru = n*p.L + (n-1)*p.aralik;              % gereken boru boyu [m]
end
