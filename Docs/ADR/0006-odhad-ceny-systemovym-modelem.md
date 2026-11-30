# ADR 0006 — Odhad ceny systémovým modelem místo katalogu

Datum: 2026-11-06 · Stav: přijato · Nahrazuje cenovou část ADR 0004 a zdroj ceny v ADR 0005

## Kontext

Ruční katalog (131 generací) pokrýval jen zlomek aut, která uživatelé fotí, a rychle zastarával. Auta mimo katalog měla jen cenovou kategorii a 25 XP. Vlastník produktu chce cenu pro každé potvrzené auto. Chce také volbu měny.

První verze se ptala systémového modelu přímo na rozpětí v CZK a výsledky byly řádově špatně: Rolls-Royce asi za 120 tis. € a Ferrari 488 za 180 tis. Kč. Výpočet navíc běžel při každém otevření detailu.

Měření `fm respond --greedy` na macOS 27 se stejným systémovým modelem (ojetá auta, horní hranice):

| Dotaz | Rolls-Royce Phantom | Bugatti Chiron | Ferrari 488 | Dacia Sandero |
|---|---|---|---|---|
| CZK, bez kotvy | 2,5 mil. Kč | 15 mil. Kč | 180 tis. Kč | 25 tis. Kč |
| EUR, bez kotvy | 250 tis. € | 250 tis. € | 120 tis. € | 1 200 € |
| EUR, nejdřív segment s cenovými pásmy a příklady | 250 tis. € | 2 mil. € | 350 tis. € | 12 tis. € |

## Rozhodnutí

1. `SystemModelPriceEstimator` žádá strukturovanou odpověď v pořadí **segment → nová cena → rozpětí ojetých v EUR**. Instrukce obsahují typické nové ceny segmentů s příklady aut. Model zná ceny v eurech výrazně lépe než v korunách.
2. `VehicleMarketSegment` odpověď ošetří: prohodí obrácené meze, zahodí nekladné hodnoty a obě meze sevře do věrohodného pásma segmentu. Výsledek se převede pevným kurzem 25 Kč/€ (`PriceCurrency.czkPerEUR`) na CZK, ve kterých dál pracují prahy vzácnosti.
3. Odhad se **ukládá se spotem** (SchemaV3: `estimatedPriceLowerCZK`, `estimatedPriceUpperCZK`). Počítá se jednou při potvrzení auta, při uložení importu a při změně identity. V rámci běhu aplikace se sdílí přes `VehiclePriceEstimates`. Detail jen zobrazuje uloženou hodnotu. Nový výpočet spustí uživatel tlačítkem.
4. Odměna dál vychází z horní meze a po uložení se nemění (ADR 0005). Spot bez odhadu dostane 25 XP. Jakmile se k němu poprvé uloží odhad, odměna se dopočítá.
5. Měna zobrazení (EUR výchozí, USD, CZK) je jen zobrazovací volba s pevnými offline kurzy.

## Důsledky

- Řád ceny je věrohodný. Konkrétní částka je ale hrubá a model neumí zohlednit stáří: Golf IV i Škoda Favorit dostanou ceny jako nová auta běžné třídy. UI proto uvádí, že jde o odhad Apple Intelligence.
- Kalibrační pásma a příklady v instrukcích je potřeba při změně modelu v nové verzi OS znovu změřit (`fm respond`).
- Bez Apple Intelligence (iOS < 26, nepodporované zařízení) se odhad nevytvoří a spot má neurčenou vzácnost.
- Starší spoty po migraci nemají odhad; uživatel ho vytvoří v detailu.
