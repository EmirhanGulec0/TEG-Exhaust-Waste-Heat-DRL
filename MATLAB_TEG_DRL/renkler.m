function c = renkler()
%RENKLER  Projede kullanılan ortak renk paleti (renk körlüğüne uygun).
c.mavi    = [0.122 0.388 0.722];
c.turuncu = [0.851 0.373 0.008];
c.yesil   = [0.106 0.620 0.467];
c.mor     = [0.459 0.439 0.702];
c.kirmizi = [0.800 0.200 0.200];
c.gri     = [0.45 0.45 0.45];
c.acikgri = [0.92 0.92 0.92];
c.sicak   = [0.992 0.878 0.792];   % ısıl yol kutuları
c.elek    = [0.859 0.910 0.969];   % elektriksel yol kutuları
c.kontrol = [0.894 0.953 0.882];   % denetim/ölçüm kutuları
c.bakir   = [0.800 0.475 0.255];
c.alu     = [0.780 0.800 0.820];
c.teg     = [0.30 0.30 0.32];
c.seri    = {c.mavi, c.turuncu, c.yesil, c.mor, c.kirmizi, c.gri, [0.6 0.4 0.2], [0.2 0.6 0.8]};
end
