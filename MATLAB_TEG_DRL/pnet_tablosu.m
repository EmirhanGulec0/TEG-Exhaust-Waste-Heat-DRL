function tb = pnet_tablosu(n, p)
%PNET_TABLOSU  Hız ve etkin gaz sıcaklığına göre net çıkış tablosu (2-B arama tablosu)
%   tb = pnet_tablosu(n, p)
%   Sürüş çevrimi analizi ve Simulink'teki "2-D Lookup Table" bloğu için
%   P_net(v, Tg_etkin) ve sıcak yüze giren toplam ısı Qh(v, Tg_etkin) hesaplanır.
%   n: seri TEG (kelepçe birimi) sayısı.
tb.v  = [0 10 20 30 40 50 60 70 80 85 90 95 100 105 110 115 120 125 132];
tb.Tg = [35 50 75 100 125 145 165 185 205 225 245 260 270];
tb.P  = zeros(numel(tb.v), numel(tb.Tg));
tb.Qh = tb.P;  tb.Pin = tb.P;
for i = 1:numel(tb.v)
    for j = 1:numel(tb.Tg)
        if tb.Tg(j) <= p.T_amb + 0.5
            continue;
        end
        s = teg_dizi(tb.v(i), n, 'donusturucu', p, tb.Tg(j));
        tb.P(i,j) = s.P_net;  tb.Qh(i,j) = sum(s.Qh);  tb.Pin(i,j) = s.P_in;
    end
end
tb.n = n;
end
