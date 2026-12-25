%% HEPSINI_CALISTIR  Başvurudaki tüm tabloları ve şekilleri sırayla üretir.
%  Çıktılar: komut penceresinde tablolar, 'sekiller' klasöründe Şekil 1–8 (PNG, 200 dpi)
%  Süre: MATLAB'da ~1–2 dk (Octave'da ~10 dk). pnet_tablolari.mat varsa yeniden hesaplanmaz.
%  Simulink modelleri için ayrıca: simulink_modelleri_olustur  (MATLAB + Simulink gerekir)
%  Author: Emirhan
clear; close all; clc;
fprintf('=== Şekil 1, 2, 4: şemalar ===\n');                   s0_semalar;
fprintf('\n=== Şekil 3: tek TEG ön çalışma + hesap kontrolü ===\n'); s1_tek_teg;
fprintf('\n=== Şekil 5: tek TEG fizibilite deneyi tahmini ===\n'); s5_fizibilite_deney;
fprintf('\n=== Şekil 6: gereken TEG sayısı ===\n');               s2_teg_sayisi;
if ~exist('pnet_tablolari.mat', 'file'), tablolari_hesapla; end
fprintf('\n=== Şekil 7: sürüş senaryoları ve yedek pil ===\n');   s3_wltc_yedek_pil;
fprintf('\n=== Şekil 8: egzoz enerjisi ve CO2 ===\n');           s4_co2;
fprintf('\n=== Ek: Simulink deney modelinin MATLAB eşdeğeri ===\n'); s7_deney_gecici;
fprintf('\nTamamlandı. Ölçümlerden sonra: s6_deney_degerlendirme (ornek_veri = false)\n');
