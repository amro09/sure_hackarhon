# Evidence register — Zakat in Sure

Checked on **4 December 2026**. For each source: what it establishes (paraphrased), where it is used, and how it was checked.
- **W** = original page re-opened on 4 Dec 2026.
- **S** = supplied file, with the page cited.

The originals are saved by `save_evidence.ps1`; its MANIFEST.csv holds a SHA-256 hash of every saved file.

## Palestinian sources (primary authority)

| ID | Source | What it establishes | Used by | Check |
|---|---|---|---|---|
| PS02 | Dar al-Ifta, Fatwa 886 "تقدير نصاب زكاة النقود" | The monetary nisab is the value of about 85 g of gold, not silver. Cites Council decision 1/225 (20 Feb 2025): JOD 5,600 for 2025. | NIS-01 | W |
| PS03 | Higher Fatwa Council announcement, 23 Feb 2026 | Nisab for 1447/2026 = JOD 7,000, from 24K gold averaging JOD 83/g × 85 g (7,055, rounded down) | NIS-01 display | W |
| PS05 | Dar al-Ifta, Fatwa 891 "حكم زكاة المال المختلط" | Zakat is assessed at the completion of the lunar year. Non-current obligations do not prevent zakat once wealth exceeds nisab, basic needs and currently due debts (Council 2/95, 23 Feb 2012). | DEBT-01, 5B | W |
| PS06 | Dar al-Ifta, Fatwa 887 "زكاة الأرض المعدة للتجارة" | Land held for trade: zakat on market value each year (Council 2/163, 10 May 2018) | A04 | W (team v0.5); in script |
| PS11 | Council decision 1/133 (22 Oct 2015), shares | Trading shares: market value. Income shares in fixed-asset companies: the Council adopts zakat on the profits, not on the shares. Shares join the existing hawl. | A05, A06, D6 | W |
| PS13 | Fatwa collection vol. 6 (2022), pp 65–67 | Customary jewellery exempt; savings/trade gold zakatable. Personal home exempt; trade land at market value. Rental asset exempt, rent zakatable. Business fixed assets exempt; inventory at market value after debts. | A02–A04, A08–A09, A40 | W |
| PS-BTC | Higher Fatwa Council, 2017, on Bitcoin | Dealing in, buying and selling virtual currency is prohibited "as long as its reality is as described" (gharar, gambling, unknown issuer). Original text quoted verbatim by Jordan's General Iftaa' Department (Research 231) and by Ramallah News; reported by al-Iqtisadi and al-Hayat al-Jadida. | D7, A07 | W (verbatim quotation by an official iftaa' body; the Dar al-Ifta page itself was not located) |

## International and comparative sources

| ID | Source | What it establishes | Used by | Check |
|---|---|---|---|---|
| IIFA-1 | Resolution 1 (1/2), 1985, debts | Debt owed by a solvent, willing debtor → zakat each year; insolvent or procrastinating debtor → one year after receipt | A14, 8A | W; also quoted in B1 p61 (S) |
| IIFA-2 | Resolution 2 (2/2), 1985, leased real estate | No zakat on the leased asset; 2.5% on the yield one year after receipt | A03 | W |
| IIFA-28 | Resolution 28 (3/4), 1988, shares | Company may pay on shareholders' behalf. Trading shares → market value. Income shares → zakat on dividends only (2.5% one year after receipt). | A24, D6 | W |
| IIFA-121 | Resolution 121 (3/13), 2001 | Income-share owners may compute their share of the company's zakatable assets; if none, income only | A06 alternative | W |
| IIFA-143 | Resolution 143 (1/16), 2005 | Restricted accounts and end-of-service benefits; zakat on principal, not on prohibited interest | A13, A21 | W (via quotation) |
| NZF-C | NZF, zakat on cryptocurrencies (Mufti Amjad, 13 Aug 2023) | Coin-type crypto and crypto held for resale are zakatable at market value; other tokens depend on their rights | A07 | W |
| NZF-S | NZF, zakat on shares (8 Aug 2023) | Resale shares at market value; long-term holdings via underlying zakatable assets (25% proxy) | A06 alternative | W |
| NZF-P | NZF, pensions (8 Aug 2023) | Defined benefit: not zakatable. Defined contribution: zakatable portion via proxies (26/15/27/50/100%; also a 25% rule of thumb) | A12, D3 | W |
| NZF-Y | NZF, solar year | Lunar year recommended; solar-year rate 2.577% | §3 (documented only) | W |
| ZATCA | Saudi Zakat, Tax and Customs Authority, Zakat guide for individuals §3.1.1, §3.2 | Gold 20 mithqal = 85 g; silver 200 dirham = 595 g; cash nisab = the lower of the two (not adopted locally) | Silver info | W |
| IBZ | Ibn Baz fatwas 5710, 5789 | Salary: paying on all savings when the first amount completes its year is valid, with the rest counted as advance payment | HWL-02 | W |
| EG-24319 | Egypt's Dar al-Ifta, fatwa 24319 | End-of-service benefit: no zakat before receipt; hawl from receipt | A28/A41 (comparative) | W |

## Books supplied by the team

| ID | Book | Pages used | Check |
|---|---|---|---|
| B1 | al-Juhani, *Al-Usul fi Masa'il al-Fiqh – Kitab al-Zakat* | 2, 4–17, 55–65 (full list in reference §17) | S (OCR'd; figures checked on the page images) |
| B2 | Syrian Higher Hajj Committee, *Sharh Kitab al-Zakat* (1444/2023) | printed 13–42, 72–95, 137–143 | S |

## Market data

| ID | Source | What it provides | Check |
|---|---|---|---|
| WB-PS | World Bank Pink Sheets, Jan, May and Dec 2026 | Monthly average gold price, Oct 2025 – Nov 2026, plus quarterly averages | W |
| MC-D | metalcharts.org XAU/USD daily OHLC CSV, 2025 and 2026 | Daily close, 1 Jan 2025 – 4 Dec 2026 (501 trading days) | W. Fetched in the built-in browser on 4 Dec 2026 ≈ 16:50 UTC. Monthly means of the daily closes agree with the World Bank averages within 0.2% for 13 of 14 months, and within 0.7% for Jan 2026. |
| KITCO | Kitco live gold | Spot bid USD 3,609.30/oz, USD 116.04/g, 1 Dec 2026 14:03 NY | W |
