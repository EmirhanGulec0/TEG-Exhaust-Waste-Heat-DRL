function c = cevrim_ciktisi(v_prof, tb, p, Tg0)
%CEVRIM_CIKTISI  Hız profili boyunca TEG dizisinin net çıkışı (ısıl gecikmeli)
%   c = cevrim_ciktisi(v_prof, tb, p, Tg0)
%   v_prof: 1 s adımlı hız [km/h]; tb: pnet_tablosu çıktısı; Tg0: başlangıç Tg_etkin [°C]
%   Isıl atalet (Massaguer vd., 2017): dTg_etkin/dt = (Tg − Tg_etkin)/tau
if nargin < 4, Tg0 = p.T_rol; end
v_prof = v_prof(:);  N = numel(v_prof);  dt = 1;
Tg = zeros(N,1);  mdot = zeros(N,1);  Qy = zeros(N,1);
for k = 1:N
    e = egzoz_noktasi(v_prof(k), p);
    Tg(k) = e.Tg;  mdot(k) = e.mdot;  Qy(k) = e.Q_yakit;
end
Tge = zeros(N,1);  x = Tg0;
for k = 1:N
    x = x + (Tg(k) - x)*dt/p.tau;
    Tge(k) = x;
end
vq = min(max(v_prof, tb.v(1)), tb.v(end));
Tq = min(max(Tge, tb.Tg(1)), tb.Tg(end));
c.P  = interp2(tb.Tg, tb.v, tb.P,  Tq, vq);
c.Qh = interp2(tb.Tg, tb.v, tb.Qh, Tq, vq);
c.Qegz = mdot*p.cp_g.*max(Tge - p.T_amb, 0);
c.Qyakit = Qy;  c.Tg = Tg;  c.Tg_etkin = Tge;  c.v = v_prof;
c.E_TEG = sum(c.P)*dt/3600;  c.E_Qh = sum(c.Qh)*dt/3600;
c.E_egz = sum(c.Qegz)*dt/3600;  c.E_yakit = sum(Qy)*dt/3600;
c.km = sum(v_prof)*dt/3600;  c.t = (0:N-1)';
end
