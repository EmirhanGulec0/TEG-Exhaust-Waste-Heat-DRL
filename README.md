# TEG Exhaust Waste-Heat Recovery for Daytime Running Lights

**Converting exhaust waste heat into electricity with a thermoelectric generator (TEG) and using it to power a vehicle's daytime running lights (DRL).**

Engineering design project, Electrical-Electronics Engineering, Sakarya University. It contains a MATLAB/Simulink model of the whole chain, from exhaust gas to LED load, and is the basis of a research proposal prepared for the TÜBİTAK 2209-A undergraduate research programme (2026, term 1).

![System architecture](docs/figures/system-architecture.png)

> **Status:** all results below are **model predictions**. The single-unit prototype and the laboratory tests are planned in the proposal and have not been carried out yet.

## The question

How much power can one TEG unit, clamped onto the outside of an exhaust pipe, really deliver, and how many units are needed to cover at least 90 % of the DRL energy?

The module datasheet gives 21.6 W at 300/30 °C face temperatures. On the pipe, the thermal resistances on both sides reduce the temperature difference a lot, so the catalogue power cannot be used directly.

## Key results

| Result | Value |
| --- | --- |
| Maximum power of one TEG at 100 / 120 / 125 km/h | 2.56 / 4.84 / 5.53 W |
| TEG efficiency at 125 km/h | 3.0 % |
| One TEG feeding a 5.8 W DRL directly | Not enough at any speed studied |
| Units for direct supply of 5.8 W at 100 / 120 km/h | 3 / 2 |
| Units for ≥ 90 % of the DRL energy with a backup battery | 8 in WLTC, 3 in WLTC + motorway, 2 at constant 120 km/h |
| CO₂ equivalent avoided with 4 units | 0.04–0.06 g/km |

- The concept suits **motorway driving**. At low speed the exhaust is too cool, and one unit covers only about 5 % of the DRL energy over the mixed WLTC cycle.
- The CO₂ effect is small, well below the 1 g/km threshold of the EU eco-innovation scheme. It is a scenario equivalent, not a measured fuel saving.
- With five or more modules in series, the open-circuit voltage can exceed the converter's 36 V input limit (39.4 V for five). The 8-unit case therefore needs a series-parallel layout or a converter with a wider input range.

## The TEG unit

![TEG unit](docs/figures/teg-unit.png)

A copper clamp surrounds a 2-inch pipe and carries the heat to one 56 × 56 mm TEG, which is cooled by a finned aluminium heat sink in the underbody air flow. The clamp sits outside the pipe, so it does not narrow the exhaust.

## How the model works

| Block | What it does | Main files |
| --- | --- | --- |
| 1. Exhaust | Vehicle speed → gas temperature, engine power, mass flow | `egzoz_noktasi.m` |
| 2. Heat path | Gas, pipe, contact and heat sink resistances | `isil_direncler.m`, `R_sogutucu.m` |
| 3. TEG | Energy balance with Peltier and Joule terms, temperature-dependent α and R | `teg_birim_isil.m`, `teg_alfa_R.m` |
| 4. Array and converter | n series units, MPPT buck-boost with 3–36 V input | `teg_dizi.m` |
| 5. Energy management | Drive cycle, thermal lag, 19.2 Wh LiFePO₄ battery, BMS limits | `cevrim_ciktisi.m`, `surus_simulasyonu.m`, `periyodik_rejim.m` |

The hot and cold sides are solved together:

```
Qh = K (Th − Tc) + α I Th − ½ I² R
Qc = K (Th − Tc) + α I Tc + ½ I² R
P  = Qh − Qc
```

All parameters are in one file, `teg_param.m`. Lines marked `>>> DENEY` are assumptions that will be replaced by measured values.

## Results

### One TEG

![Single TEG](docs/figures/single-teg.png)

| Speed (km/h) | Gas (°C) | Hot face (°C) | Cold face (°C) | Vmpp (V) | Pmax (W) | Efficiency (%) |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Idle | 145.0 | 116.8 | 91.4 | 0.65 | 0.17 | 0.54 |
| 80 | 145.3 | 107.2 | 48.9 | 1.45 | 1.04 | 1.39 |
| 100 | 200.1 | 148.5 | 54.7 | 2.38 | 2.56 | 2.12 |
| 120 | 254.9 | 191.5 | 60.0 | 3.40 | 4.84 | 2.84 |
| 125 | 268.6 | 202.5 | 61.3 | 3.67 | 5.53 | 3.02 |

### Number of TEGs

![Number of TEGs](docs/figures/number-of-tegs.png)

Minimum number of units that supply the load directly, without a battery:

| Load | 80 km/h | 90 | 100 | 110 | 120 | 125 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 5.8 W | 8 | 5 | 3 | 2 | 2 | 2 |
| 11.6 W | > 12 | 9 | 6 | 4 | 3 | 3 |
| 15.8 W | > 12 | > 12 | 8 | 6 | 4 | 4 |

### Drive cycles and backup battery

![Drive cycle and battery](docs/figures/drive-cycle-battery.png)

Share of the 5.8 W DRL energy covered by the TEGs. The same trip is repeated every day until the battery reaches a periodic state:

| Units | S1: WLTC class 3b | S2: WLTC + 30 min at 110 km/h | S3: 60 min at 120 km/h |
| ---: | ---: | ---: | ---: |
| 1 | 5.1 % | 25.8 % | 62.4 % |
| 2 | 23.7 % | 60.2 % | 100 % |
| 3 | 37.2 % | **92.0 %** | 100 % |
| 4 | 50.1 % | 100 % | 100 % |
| 8 | **98.9 %** | 100 % | 100 % |

### Energy flow and CO₂

![Energy and CO2](docs/figures/energy-co2.png)

## Planned laboratory test

![Test bench](docs/figures/test-bench.png)

The proposal plans a 12-month study in five work packages with one TEG unit. A cartridge heater replaces the exhaust, and a fan replaces the underbody air flow.

- **Test matrix:** copper at 100–220 °C in 7 steps, air speed of about 0, 4 and 8 m/s, 21 conditions, each repeated at least 3 times.
- **Measured:** hot and cold face temperatures, open-circuit voltage, internal resistance, V–I curve, maximum power, transient response, and converter efficiency with LED loads.
- **Targets on separate validation data:** power error (MAPE) of at most 15 % and hot-face error (RMSE) of at most 5 °C.
- **In simulation only:** the multi-unit array, the backup battery and the BMS.

What the model expects from the bench:

![Test predictions](docs/figures/test-predictions.png)

Step test with a perturb-and-observe MPPT. The tracker settles on the steady-state maximum power at every step:

![Step test](docs/figures/step-test-mppt.png)

## Running it

Open the `matlab/` folder in MATLAB and run:

```matlab
hepsini_calistir
```

This prints all tables and saves the figures to `matlab/sekiller/`. Simulink is not needed for this step, and the scripts also run in GNU Octave.

| Script | Output |
| --- | --- |
| `s0_semalar` | Schematics |
| `s1_tek_teg` | Single TEG results |
| `s2_teg_sayisi` | Number of TEGs |
| `s3_wltc_yedek_pil` | Drive cycles with backup battery |
| `s4_co2` | Energy flow and CO₂ |
| `s5_fizibilite_deney` | Bench predictions |
| `s6_deney_degerlendirme` | Evaluation of measurements. Until real data exists it runs on **synthetic sample data**, so its output is not a result |
| `s7_deney_gecici` | Step test and MPPT |

Simulink models (saved in R2023b):

- `TEG_DRL_Arac.slx`: vehicle scale, with drive cycle, TEG array, battery and energy management
- `TEG_Deney_Tek.slx`: single-unit test bench with transient thermal model and MPPT

`simulink_modelleri_olustur.m` rebuilds both models from code.

## Repository structure

```
├── matlab/            Model, scripts, Simulink files and saved results
│   └── sekiller/      Original figures (Turkish labels)
└── docs/figures/      The same figures with English labels
```

Code comments and script names are in Turkish.

## Main assumptions

- Exhaust temperature between 80 and 125 km/h follows road-test data of one reference vehicle (Quan et al., 2018). Below 80 km/h a constant 145 °C is used.
- The air speed at the heat sink is 25 % of the vehicle speed.
- Contact resistances, heat sink efficiency and the 120 s thermal time constant are estimates until they are measured.
- The converter has 85 % efficiency and 0.15 W auxiliary consumption.

## References

- Quan, R. et al. (2018). Performance investigation of an exhaust thermoelectric generator for military SUV application. *Coatings*, 8(1), 45. [doi:10.3390/coatings8010045](https://doi.org/10.3390/coatings8010045)
- Kanimba, E., Tian, Z. (2016). Modeling of a thermoelectric generator device. *Thermoelectrics for Power Generation*. [doi:10.5772/65741](https://doi.org/10.5772/65741)
- Üstüner, M. A., Mamur, H., Taşkın, S. (2022). Modeling and validation of the thermoelectric generator with considering the change of the Seebeck effect and internal resistance. *Turkish J. Elec. Eng. & Comp. Sci.*, 30(7), 2688–2706. [doi:10.55730/1300-0632.3963](https://doi.org/10.55730/1300-0632.3963)
- Massaguer, A. et al. (2017). Transient behavior under a normalized driving cycle of an automotive thermoelectric generator. *Applied Energy*, 206, 1282–1296. [doi:10.1016/j.apenergy.2017.10.015](https://doi.org/10.1016/j.apenergy.2017.10.015)
- Same Sky (2024). SPG216-56 thermoelectric generator datasheet.
- UNECE. Global Technical Regulation No. 15 (WLTP).
- European Commission. Implementing Decision (EU) 2016/587.

## Author

Emirhan Güleç, Sakarya University, Electrical-Electronics Engineering
