# Zakat comparative research — merged (Parts A + B)

**Sure / Zakat in Sure — 4 December 2026 — evidence register, not a fatwa.**

This file merges Part A (nisab, hawl, jewellery: N1–N4, H1–H6, J1–J3) and Part B (debts, receivables, investments, trade, rent, pensions, crypto: D1–D4, R1–R2, S1–S2, T1–T2, P1, C1), both at revision 2. It supplements `ZAKAT_MASTER_REFERENCE_v0.7.md`, which defines the policy the app actually calculates (`ps_local_v1`). Contemporary institutions are not madhhabs. Consensus (إجماع) is recorded only where a cited source itself states it.

**Status tags:** PRIMARY_VERIFIED (P) = the official or original page was opened, in this pass or as recorded in v0.7 · SECONDARY_VERIFIED (S) = through a comparative book (B1/B2), Dorar or a transcription citing the original · REQUIRES_EXPERT_REVIEW (R) = partial evidence or inference · DISPUTED (D) = the source reports competing views without a relied-upon one · NOT_FOUND (·) = not established in this research, not proof that no ruling exists.

**Books:** B1 = al-Juhani, *الأصول في مسائل الفقه – كتاب الزكاة* (PDF page = printed page). B2 = *شرح كتاب الزكاة*, Syrian Higher Hajj Committee, 1444/2023 (PDF page = printed page + 3). Page numbers below are printed pages.

## 1. How this maps to the app

The app's default policy stays `ps_local_v1` (v0.7). These are the only rules where a verified difference between schools changes the computed amount; they are the candidates for a school selector:

| Switch | Hanafi | Maliki | Shafi'i | Hanbali | ps_local_v1 | Evidence |
|---|---|---|---|---|---|---|
| Debts reduce the zakat base (D1) | Yes, debts with a human claimant, incl. deferred | Yes, for monetary (hidden) wealth; not livestock/crops | No | Yes, human debts outright | Only currently due debts | D1 |
| Nisab dip during the year (H2) | Only start and end matter; total loss resets | Continuous for money | Continuous; any dip resets | Continuous | Continuous (majority) | H2 |
| Customary personal jewellery (J1) | Zakatable | Exempt | Exempt | Exempt (one narration: zakatable) | Exempt | J1 |
| Combining gold and silver for nisab (N4) | Yes | Yes | No | Yes | Value-based (all cash-like wealth together) | N4 |
| Unpaid prior zakat as a debt (D4) | Deducted | Reported deducted (review) | Not deducted | Disputed | Not modelled | D4 |

Everything else is either the same across schools or concerns modern instruments with no classical text; those follow v0.7 and are listed under Limits in `docs/zakat.md`.

## 2. Coverage matrix

| Rule | Topic | Han | Mal | Sha | Hnb | IIFA | MWL | AAOIFI | KZH | PS | NZF |
|---|---|---|---|---|---|---|---|---|---|---|---|
| N1 | Metal benchmark for cash nisab | R | R | R | R | R | S | S | · | P | P |
| N2 | Metal weights and metrological conversions | S | S | S | S | · | R | S | · | P | P |
| N3 | Purity and karat | S | S | S | S | · | · | S | · | P | P |
| N4 | Combining gold, silver, cash and trade goods | S | S | S | S | · | S | · | · | · | P |
| H1 | Beginning of hawl | S | S | S | S | · | · | · | · | · | · |
| H2 | Nisab continuity, dips and depletion | S | S | S | S | · | · | · | · | · | · |
| H3 | Independent mid-year acquisitions | S | S | S | S | · | · | · | · | · | · |
| H4 | Growth, trade profit, bank profit, dividends and rent | R | R | R | R | P | · | · | · | P | P |
| H5 | Advance payment and pooled annual date | R | S | R | R | · | · | · | · | · | · |
| H6 | Lunar versus Gregorian year | S | S | S | S | · | · | S | · | P | P |
| J1 | Customary permissible personal jewellery | S | S | S | S | · | · | · | · | P | P |
| J2 | Excessive, savings, rental or expense-sale jewellery | R | R | R | R | · | · | · | · | P | P |
| J3 | Forbidden items, white gold, gemstones and gold funds | R | R | R | R | · | · | · | S | · | P |
| D1 | Debt as a bar to Zakat | S | S | S | S | · | · | S | · | S | P |
| D2 | Debt deduction horizon and modern loans | R | R | S | R | · | · | S | · | S | P |
| D3 | Surplus assets, borrowing purpose and Hawl | R | R | S | R | · | · | · | · | R | P |
| D4 | Unpaid prior Zakat as debt | S | R | S | D | · | · | · | · | · | · |
| R1 | Receivables and collection | S | R | S | S | S | · | S | P | · | P |
| R2 | Unpaid wages, deferred dowry, end-of-service benefits | R | · | · | · | P | · | · | · | · | P |
| S1 | Shares: trading, income, company payment and dividends | R | R | R | R | S | · | · | · | S | S |
| S2 | Funds, ETFs, REITs, sukuk, bonds and unlawful returns | R | R | R | R | R | · | · | · | · | R |
| T1 | Trade goods valuation and change of intention | S | S | S | S | · | · | · | · | S | · |
| T2 | Rental assets and vehicles | R | R | R | R | S | · | · | P | S | · |
| P1 | Pensions and locked retirement wealth | R | R | R | R | P | · | · | · | · | S |
| C1 | Crypto permissibility versus Zakat | R | R | R | R | R | · | · | · | S | S |

Totals over 25 rules × 10 authorities: NOT_FOUND 99, SECONDARY_VERIFIED 70, REQUIRES_EXPERT_REVIEW 54, PRIMARY_VERIFIED 26, DISPUTED 1.

---

# Part A — Nisab, hawl and jewellery

## N1 — Metal benchmark for cash nisab

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | No classical text on fiat; analogy to monetary metals and favorable trade valuation. | Exact modern school-specific benchmark not established. | D-M: Dorar editorial team, ضم أحد النقدين إلى الآخر في تكميل النصاب,  ; D-T: Ibn Qudama, المغني, بلوغ النصاب, 3 36 | [D-M](https://dorar.net/feqhia/2155); [D-T](https://dorar.net/feqhia/2178) | — | REQUIRES_EXPERT_REVIEW |
| Maliki | No classical text on fiat; analogy to monetary metals. | Exact modern school-specific benchmark not established. | D-M: Dorar editorial team, ضم أحد النقدين إلى الآخر في تكميل النصاب,  ; D-T: Ibn Qudama, المغني, بلوغ النصاب, 3 36 | [D-M](https://dorar.net/feqhia/2155); [D-T](https://dorar.net/feqhia/2178) | — | REQUIRES_EXPERT_REVIEW |
| Shafi’i | No classical text on fiat; separate metallic thresholds inform analogy. | Exact modern school-specific benchmark not established. | D-M: Dorar editorial team, ضم أحد النقدين إلى الآخر في تكميل النصاب,  ; D-T: Ibn Qudama, المغني, بلوغ النصاب, 3 36 | [D-M](https://dorar.net/feqhia/2155); [D-T](https://dorar.net/feqhia/2178) | — | REQUIRES_EXPERT_REVIEW |
| Hanbali | No classical text on fiat; analogy to monetary metals and favorable trade valuation. | Exact modern school-specific benchmark not established. | D-M: Dorar editorial team, ضم أحد النقدين إلى الآخر في تكميل النصاب,  ; D-T: Ibn Qudama, المغني, بلوغ النصاب, 3 36 | [D-M](https://dorar.net/feqhia/2155); [D-T](https://dorar.net/feqhia/2178) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | Fiat has monetary status; benchmark metal not specified in resolution 21. | No gold-only or lower-of-two conclusion follows. | I21: IIFA, أحكام النقود الورقية وتغير قيمة العملة,  21 (3/9), 1986-10-16 | [I21](https://iifa-aifi.org/ar/1679.html) | نقود اعتبارية فيها صفة الثمنية كاملة | REQUIRES_EXPERT_REVIEW |
| MWL Fiqh Council | Paper money is zakatable once its value reaches the lower of the gold and silver nisabs, or completes nisab with other monetary assets and trade goods. | Benchmark = lower of the two thresholds. | MWL1: MWL Islamic Fiqh Council, 5th session (1402 AH), Resolution 6 on paper currency, item 3 — text via Shamela | [MWL1](https://shamela.ws/book/968/1830) | إذا بلغت قيمتها أدنى النصابين من ذهب أو فضة | SECONDARY_VERIFIED |
| AAOIFI Standard 35 | Gold nisab (85 g pure) or its equivalent in currency; gold nisab described as widely applied to trade goods. | Standard does not explicitly choose gold over silver for cash; clause 3/2/2. | AA2: AAOIFI Shari'ah Standard 35, via islamicmarkets.com transcription, cl. 3/2/2 | [AA2](https://islamicmarkets.com/publications/zakah-scope-of-standard) | — | SECONDARY_VERIFIED |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Gold only, 85 g; official 2026 threshold JOD 7,000. | Official annual amount differs from live valuation. | PS02: Muhammad Ahmad Hussein / Palestinian Dar al-Ifta, تقدير نصاب زكاة النقود,  Fatwa 886; Council 1/225, 2025-02-20; PS03: Palestinian Higher Fatwa Council, مقادير صدقة الفطر وفدية الصوم ونصاب زكاة المال 1447/2026,  2026-02-23 | [PS02](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=%D8%AA%D9%82%D8%AF%D9%8A%D8%B1+%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%86%D9%82%D9%88%D8%AF); [PS03](https://www.darifta.ps/news/shownew.php?title=%EF%BB%BF%D9%85%D9%82%D8%A7%D8%AF%D9%8A%D8%B1+%D8%B5%D8%AF%D9%82%D8%A9+%D8%A7%D9%84%D9%81%D8%B7%D8%B1%D8%8C+%D9%88%D9%81%D8%AF%D9%8A%D8%A9+%D8%A7%D9%84%D8%B5%D9%88%D9%85%D8%8C+%D9%88%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%85%D8%A7%D9%84+%D9%84%D9%87%D8%B0%D8%A7+%D8%A7%D9%84%D8%B9%D8%A7%D9%85+1447%D9%87%D9%80%2F2026%D9%85) | — | PRIMARY_VERIFIED |
| NZF | Gold-only holdings use gold; mixed wealth uses silver. | Silver preferred for mixed assets; gold alternative acknowledged. | NZ-N: National Zakat Foundation, Today’s Nisab rates,  undated | [NZ-N](https://nzf.org.uk/knowledge/todays-nisab-rates/) | — | PRIMARY_VERIFIED |

**Software implication:** Select an explicitly sourced monetary benchmark; do not infer fiat thresholds from school labels.

## N2 — Metal weights and metrological conversions

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | 20 mithqal gold / 200 dirham silver | Modern grams are conversions, not direct classical units; school-specific metrology not established. | B1N: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  8–10; B2N: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  21, 76; D-N: Ibn Uthaymin, مجموع فتاوى ورسائل, حساب نصاب الذهب والفضة بالمقاييس الحديثة, 18 138; D-G: Dorar 2149 citing al-Shafi'i, الأم 2/43 (no disagreement on 20 mithqal) | [D-N](https://dorar.net/feqhia/2153); [D-G](https://dorar.net/feqhia/2149) | لا أعلم اختلافًا في أنْ ليس في الذَّهَب صدقة حتى تبلُغَ عشرينَ | SECONDARY_VERIFIED |
| Maliki | 20 mithqal gold / 200 dirham silver | Modern grams are conversions, not direct classical units; school-specific metrology not established. | B1N: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  8–10; B2N: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  21, 76; D-N: Ibn Uthaymin, مجموع فتاوى ورسائل, حساب نصاب الذهب والفضة بالمقاييس الحديثة, 18 138; D-G: Dorar 2149 citing al-Shafi'i, الأم 2/43 (no disagreement on 20 mithqal) | [D-N](https://dorar.net/feqhia/2153); [D-G](https://dorar.net/feqhia/2149) | لا أعلم اختلافًا في أنْ ليس في الذَّهَب صدقة حتى تبلُغَ عشرينَ | SECONDARY_VERIFIED |
| Shafi’i | 20 mithqal gold / 200 dirham silver | Modern grams are conversions, not direct classical units; school-specific metrology not established. | B1N: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  8–10; B2N: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  21, 76; D-N: Ibn Uthaymin, مجموع فتاوى ورسائل, حساب نصاب الذهب والفضة بالمقاييس الحديثة, 18 138; D-G: Dorar 2149 citing al-Shafi'i, الأم 2/43 (no disagreement on 20 mithqal) | [D-N](https://dorar.net/feqhia/2153); [D-G](https://dorar.net/feqhia/2149) | لا أعلم اختلافًا في أنْ ليس في الذَّهَب صدقة حتى تبلُغَ عشرينَ | SECONDARY_VERIFIED |
| Hanbali | 20 mithqal gold / 200 dirham silver | Modern grams are conversions, not direct classical units; school-specific metrology not established. | B1N: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  8–10; B2N: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  21, 76; D-N: Ibn Uthaymin, مجموع فتاوى ورسائل, حساب نصاب الذهب والفضة بالمقاييس الحديثة, 18 138; D-G: Dorar 2149 citing al-Shafi'i, الأم 2/43 (no disagreement on 20 mithqal) | [D-N](https://dorar.net/feqhia/2153); [D-G](https://dorar.net/feqhia/2149) | لا أعلم اختلافًا في أنْ ليس في الذَّهَب صدقة حتى تبلُغَ عشرينَ | SECONDARY_VERIFIED |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | Lower of the two nisabs (weights not stated in the retrieved item). | See N1. | MWL1: MWL Islamic Fiqh Council, 5th session (1402 AH), Resolution 6 on paper currency, item 3 — text via Shamela | [MWL1](https://shamela.ws/book/968/1830) | — | REQUIRES_EXPERT_REVIEW |
| AAOIFI Standard 35 | 85 g pure gold; 595 g pure silver. | Clause 3/2/2. | AA2: AAOIFI Shari'ah Standard 35, via islamicmarkets.com transcription, cl. 3/2/2 | [AA2](https://islamicmarkets.com/publications/zakah-scope-of-standard) | — | SECONDARY_VERIFIED |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | 85 g gold; silver conversion not established for this authority. | Cash threshold only. | PS02: Muhammad Ahmad Hussein / Palestinian Dar al-Ifta, تقدير نصاب زكاة النقود,  Fatwa 886; Council 1/225, 2025-02-20; PS03: Palestinian Higher Fatwa Council, مقادير صدقة الفطر وفدية الصوم ونصاب زكاة المال 1447/2026,  2026-02-23 | [PS02](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=%D8%AA%D9%82%D8%AF%D9%8A%D8%B1+%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%86%D9%82%D9%88%D8%AF); [PS03](https://www.darifta.ps/news/shownew.php?title=%EF%BB%BF%D9%85%D9%82%D8%A7%D8%AF%D9%8A%D8%B1+%D8%B5%D8%AF%D9%82%D8%A9+%D8%A7%D9%84%D9%81%D8%B7%D8%B1%D8%8C+%D9%88%D9%81%D8%AF%D9%8A%D8%A9+%D8%A7%D9%84%D8%B5%D9%88%D9%85%D8%8C+%D9%88%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%85%D8%A7%D9%84+%D9%84%D9%87%D8%B0%D8%A7+%D8%A7%D9%84%D8%B9%D8%A7%D9%85+1447%D9%87%D9%80%2F2026%D9%85) | — | PRIMARY_VERIFIED |
| NZF | 87.48 g gold; 612.36 g silver. | Equivalent to 4.374 g/mithqal and 3.0618 g/dirham by arithmetic. | NZ-N: National Zakat Foundation, Today’s Nisab rates,  undated | [NZ-N](https://nzf.org.uk/knowledge/todays-nisab-rates/) | — | PRIMARY_VERIFIED |

Conversion note: 20 × 4.25 = 85; 200 × 2.975 = 595. The 87.48/612.36 convention uses different historical unit estimates, maintaining the 7:10 dirham-to-mithqal ratio. 600 corresponds arithmetically to 3 g/dirham; B2 p21 reports 600 but p76 reports 595. Whether rounding explains that particular discrepancy is unverified. ZATCA §3.2 supports 595 (reused v0.7).

**Software implication:** Keep weight conventions explicit and independent of school labels; do not silently round 595 to 600.

## N3 — Purity and karat

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Predominant silver in minted coins treated as silver; predominant alloy treated differently. | Classical coin rules must not automatically be generalized to modern jewellery. | B2P: B2 printed p78 (PDF 81), question on adulterated gold/silver; D-P: Dorar 2144 citing Ibn al-Mundhir (via الإقناع لابن القطان 2/628) and Ibn Hazm, مراتب الإجماع p35 | [D-P](https://dorar.net/feqhia/2144) | — | SECONDARY_VERIFIED |
| Maliki | Debased circulating coins treated as full coins if equally current; otherwise fine content. | Classical coin rules must not automatically be generalized to modern jewellery. | B2P: B2 printed p78 (PDF 81), question on adulterated gold/silver; D-P: Dorar 2144 citing Ibn al-Mundhir (via الإقناع لابن القطان 2/628) and Ibn Hazm, مراتب الإجماع p35 | [D-P](https://dorar.net/feqhia/2144) | — | SECONDARY_VERIFIED |
| Shafi’i | Fine metal must reach nisab. | Classical coin rules must not automatically be generalized to modern jewellery. | B2P: B2 printed p78 (PDF 81), question on adulterated gold/silver; D-P: Dorar 2144 citing Ibn al-Mundhir (via الإقناع لابن القطان 2/628) and Ibn Hazm, مراتب الإجماع p35 | [D-P](https://dorar.net/feqhia/2144) | لا تجب الزكاة في المغشوش من النقدين حتى يبلغ خالصه نصابا | SECONDARY_VERIFIED |
| Hanbali | Fine metal must reach nisab. | Classical coin rules must not automatically be generalized to modern jewellery. | B2P: B2 printed p78 (PDF 81), question on adulterated gold/silver; D-P: Dorar 2144 citing Ibn al-Mundhir (via الإقناع لابن القطان 2/628) and Ibn Hazm, مراتب الإجماع p35 | [D-P](https://dorar.net/feqhia/2144) | لا تجب الزكاة في المغشوش من النقدين حتى يبلغ خالصه نصابا | SECONDARY_VERIFIED |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | Gold and silver in any form assessed on net (pure) weight or cash value. | Clause 5/1/2. | AA2: AAOIFI Shari'ah Standard 35, via islamicmarkets.com transcription, cl. 5/1/2 | [AA2](https://islamicmarkets.com/publications/zakah-scope-of-standard) | — | SECONDARY_VERIFIED |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | 24K gold reference for monetary threshold. | Does not establish every alloy rule. | PS03: Palestinian Higher Fatwa Council, مقادير صدقة الفطر وفدية الصوم ونصاب زكاة المال 1447/2026,  2026-02-23 | [PS03](https://www.darifta.ps/news/shownew.php?title=%EF%BB%BF%D9%85%D9%82%D8%A7%D8%AF%D9%8A%D8%B1+%D8%B5%D8%AF%D9%82%D8%A9+%D8%A7%D9%84%D9%81%D8%B7%D8%B1%D8%8C+%D9%88%D9%81%D8%AF%D9%8A%D8%A9+%D8%A7%D9%84%D8%B5%D9%88%D9%85%D8%8C+%D9%88%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%85%D8%A7%D9%84+%D9%84%D9%87%D8%B0%D8%A7+%D8%A7%D9%84%D8%B9%D8%A7%D9%85+1447%D9%87%D9%80%2F2026%D9%85) | — | PRIMARY_VERIFIED |
| NZF | Metal content liable; below 12 karat generally excluded, precautionary inclusion advised. | Use actual karat-specific valuation; avoid double purity discount. | NZ-J: National Zakat Foundation, Zakat on Gold and Silver,  undated | [NZ-J](https://nzf.org.uk/knowledge/zakat-on-gold-silver-jewellery/) | — | PRIMARY_VERIFIED |

Consensus note (stated by the source, not inferred): Dorar 2144 reports Ibn al-Mundhir and Ibn Hazm stating agreement that mixed coins/jewellery are zakatable when their pure gold or silver content reaches nisab. The Hanafi and Maliki rows concern minted, circulating coins only.

**Software implication:** Track gross mass, fine mass and alloy rules separately; coin circulation exceptions need review.

## N4 — Combining gold, silver, cash and trade goods

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Combine metals; value method attributed to Hanafi school; internal alternatives require confirmation. | Combining is verified for these three; the method (by value vs by parts) and the fiat allocation still need review. | B2M: B2 printed p31 (PDF 34); B1: al-Juhani p11; D-M: Dorar 2155 citing المبسوط 2/177, فتح القدير 2/221 (Hanafi); بداية المجتهد 1/257, التاج والإكليل 2/290 (Maliki); الإنصاف 3/97, كشاف القناع 2/233 (Hanbali) | [D-M](https://dorar.net/feqhia/2155) | ويضم أحدهما إلى الآخر عند الجمهور من الحنفية والمالكية والحنابلة | SECONDARY_VERIFIED |
| Maliki | Combine metals; proportional method needs original confirmation. | Combining is verified for these three; the method (by value vs by parts) and the fiat allocation still need review. | B2M: B2 printed p31 (PDF 34); B1: al-Juhani p11; D-M: Dorar 2155 citing المبسوط 2/177, فتح القدير 2/221 (Hanafi); بداية المجتهد 1/257, التاج والإكليل 2/290 (Maliki); الإنصاف 3/97, كشاف القناع 2/233 (Hanbali) | [D-M](https://dorar.net/feqhia/2155) | ويضم أحدهما إلى الآخر عند الجمهور من الحنفية والمالكية والحنابلة | SECONDARY_VERIFIED |
| Shafi’i | Gold and silver are never combined for nisab. | Trade goods valued against either metal is a separate question. | B2M: B2 printed p31 (PDF 34), quoting al-Nawawi; B1: al-Juhani p11 (second view) | — | لا يضم الذهب إلى الفضة ولا هي إليه في إتمام النصاب بلا خلاف | SECONDARY_VERIFIED |
| Hanbali | Combine metals in standard account; alternative narration does not combine. | Combining is verified for these three; the method (by value vs by parts) and the fiat allocation still need review. | B2M: B2 printed p31 (PDF 34); B1: al-Juhani p11; D-M: Dorar 2155 citing المبسوط 2/177, فتح القدير 2/221 (Hanafi); بداية المجتهد 1/257, التاج والإكليل 2/290 (Maliki); الإنصاف 3/97, كشاف القناع 2/233 (Hanbali) | [D-M](https://dorar.net/feqhia/2155) | ويضم أحدهما إلى الآخر عند الجمهور من الحنفية والمالكية والحنابلة | SECONDARY_VERIFIED |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | Paper money combines with other monetary assets and trade goods to complete nisab. | Same resolution item as N1. | MWL1: MWL Islamic Fiqh Council, 5th session (1402 AH), Resolution 6 on paper currency, item 3 — text via Shamela | [MWL1](https://shamela.ws/book/968/1830) | أو كانت تكمل النصاب مع غيرها من الأثمان والعروض المعدة للتجارة | SECONDARY_VERIFIED |
| AAOIFI Standard 35 | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| NZF | Hanafi-oriented value aggregation for mixed holdings. | Silver benchmark for mixed assets. | NZ-J: National Zakat Foundation, Zakat on Gold and Silver,  undated; NZ-N: National Zakat Foundation, Today’s Nisab rates,  undated | [NZ-J](https://nzf.org.uk/knowledge/zakat-on-gold-silver-jewellery/); [NZ-N](https://nzf.org.uk/knowledge/todays-nisab-rates/) | — | PRIMARY_VERIFIED |

**Software implication:** Distinguish separate-metal, proportional and value aggregation; prevent allocating the same trade wealth twice.

## H1 — Beginning of hawl

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | At qualifying nisab ownership. | Financial wealth; not crops or other non-hawl categories. | B1H: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  4–7; B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26; D-H: Dorar editorial team, مضي الحول, | [D-H](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| Maliki | At qualifying nisab ownership; trade exception. | Financial wealth; not crops or other non-hawl categories. | B1H: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  4–7; B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26; D-H: Dorar editorial team, مضي الحول, | [D-H](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| Shafi’i | At qualifying nisab ownership; trade exception. | Financial wealth; not crops or other non-hawl categories. | B1H: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  4–7; B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26; D-H: Dorar editorial team, مضي الحول, | [D-H](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| Hanbali | At qualifying nisab ownership. | Financial wealth; not crops or other non-hawl categories. | B1H: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  4–7; B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26; D-H: Dorar editorial team, مضي الحول, | [D-H](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| NZF | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |

**Software implication:** Start when qualifying ownership and nisab are established; distinguish trade valuation exceptions and unknown prior history.

## H2 — Nisab continuity, dips and depletion

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Opening and closing nisab; interim dip tolerated unless wealth entirely disappears. | Total depletion of qualifying wealth interrupts the monetary hawl; evasion and exchange exceptions require separate review. | B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26 | — | — | SECONDARY_VERIFIED |
| Maliki | Continuous for money; trade goods generally end-of-year test. | Total depletion of qualifying wealth interrupts the monetary hawl; evasion and exchange exceptions require separate review. | B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26 | — | — | SECONDARY_VERIFIED |
| Shafi’i | Continuous for money; trade goods end-of-year test. | Total depletion of qualifying wealth interrupts the monetary hawl; evasion and exchange exceptions require separate review. | B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26; al-Nawawi, المجموع 5/491 as quoted by IslamQA 128168 | [IQ](https://islamqa.info/ar/answers/128168) | ثم نقصت ولو نقصاناً يسيراً ثم تمت بعد ساعة انقطع الحول الأول | SECONDARY_VERIFIED |
| Hanbali | Continuous for money and trade goods. | Total depletion of qualifying wealth interrupts the monetary hawl; evasion and exchange exceptions require separate review. | B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26 | — | — | SECONDARY_VERIFIED |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| NZF | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |

**Software implication:** Use endpoint checks for Hanafi; continuous checks for other monetary rules; separate trade-goods exceptions.

## H3 — Independent mid-year acquisitions

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Same-genus acquisitions join existing hawl. | Same-genus wealth may complete nisab; detailed sub-nisab lot rules require review. Salary/bonus application follows independent acquisition principle. | DH-K: al-Kasani, بدائع الصنائع, مضي الحول, 2 13; B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26 | [DH-K](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| Maliki | Independent acquisition starts own hawl. | Same-genus wealth may complete nisab; detailed sub-nisab lot rules require review. Salary/bonus application follows independent acquisition principle. | DH-M: al-Dasuqi, حاشية الدسوقي, مضي الحول, 1 432; B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26 | [DH-M](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| Shafi’i | Independent acquisition starts own hawl. | Same-genus wealth may complete nisab; detailed sub-nisab lot rules require review. Salary/bonus application follows independent acquisition principle. | DH-S: al-Nawawi, المجموع, مضي الحول, 5 367, 370; B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26 | [DH-S](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| Hanbali | Independent acquisition starts own hawl. | Same-genus wealth may complete nisab; detailed sub-nisab lot rules require review. Salary/bonus application follows independent acquisition principle. | DH-B: Ibn Qudama, المغني, مضي الحول, 2 468; B2H: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  30–32 Q23–26 | [DH-B](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| NZF | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |

**Software implication:** Separate acquired lots from growth; pooled obligation and advance payment are not equivalent.

## H4 — Growth, trade profit, bank profit, dividends and rent

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Trade profit follows principal hawl; no classical text on modern bank products or shares; inferred from growth principle. | Rent on excluded principal is not automatically trade profit; independent income follows H3; advance rent differs by school. | DH-K: al-Kasani, بدائع الصنائع, مضي الحول, 2 13; B2P: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  78–79 Q4–5; B2R: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  28 Q18 | [DH-K](https://dorar.net/feqhia/2113) | — | REQUIRES_EXPERT_REVIEW |
| Maliki | Trade profit follows principal hawl; no classical text on modern bank products or shares; inferred from growth principle. | Rent on excluded principal is not automatically trade profit; independent income follows H3; advance rent differs by school. | DH-M: al-Dasuqi, حاشية الدسوقي, مضي الحول, 1 432; B2P: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  78–79 Q4–5; B2R: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  28 Q18 | [DH-M](https://dorar.net/feqhia/2113) | — | REQUIRES_EXPERT_REVIEW |
| Shafi’i | Trade profit follows principal hawl; no classical text on modern bank products or shares; inferred from growth principle. | Rent on excluded principal is not automatically trade profit; independent income follows H3; advance rent differs by school. | DH-S: al-Nawawi, المجموع, مضي الحول, 5 367, 370; B2P: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  78–79 Q4–5; B2R: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  28 Q18 | [DH-S](https://dorar.net/feqhia/2113) | — | REQUIRES_EXPERT_REVIEW |
| Hanbali | Trade profit follows principal hawl; no classical text on modern bank products or shares; inferred from growth principle. | Rent on excluded principal is not automatically trade profit; independent income follows H3; advance rent differs by school. | DH-B: Ibn Qudama, المغني, مضي الحول, 2 468; B2P: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  78–79 Q4–5; B2R: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  28 Q18 | [DH-B](https://dorar.net/feqhia/2113) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | Rental income and income-share distributions have specific treatment; underlying-assets approach in later shares resolution. | Do not equate all dividends with trade profit. | I2: IIFA, Resolution on leased real estate,  2 (2/2), 1985-12-28; I28: IIFA, Resolution on shares,  28 (3/4), 1988 (exact date not established here); I121: IIFA, Resolution on shares,  121 (3/13), 2001-12-27 | [I2](https://iifa-aifi.org/en/32196.html); [I28](https://iifa-aifi.org/en/33247.html); [I121](https://iifa-aifi.org/en/2093.html) | — | PRIMARY_VERIFIED |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Trading shares follow existing hawl; fixed-asset income shares treated through dividends. | Bank profit and rent timing not fully established here. | PS11: Palestinian Higher Fatwa Council, Council decision on shares,  1/133, 2015-10-22, pp 1–2 | [PS11](https://www.darifta.ps/majles/show.php?id=240#page=2) | — | PRIMARY_VERIFIED |
| NZF | Resale investment value and retained cash included at anniversary. | Not a universal rule for all investment income. | NZ-I: National Zakat Foundation, What is Nisab?,  approved 2023-08-07 | [NZ-I](https://nzf.org.uk/knowledge/what-is-nisab/) | — | PRIMARY_VERIFIED |

**Software implication:** Distinguish growth of zakatable principal from income on excluded assets and avoid counting received income twice.

## H5 — Advance payment and pooled annual date

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Advance after nisab permitted; broader multi-year allowance requires precise limit confirmation. | Pooled payment is not universally permissible under all schools; trade exception in B2 p17. | B2A: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  17 Q3; D-A: Dorar 2432 citing البغوي شرح السنة 6/32, المغني 2/471, المجموع 6/146, الذخيرة 3/137 | [D-A](https://dorar.net/feqhia/2432) | — | REQUIRES_EXPERT_REVIEW |
| Maliki | Relied-upon: advance payment before the hawl is complete is not allowed; a narration from Malik permits it. | Short pre-due window still unconfirmed. Hence a pooled date justified as advance payment does not hold under the Maliki school. | MOJ: al-Jad'ani, التعجيل في إخراج الزكاة, مجلة العدل (Saudi MoJ) no. 67, 1436 AH, abstract; B2A: B2 printed p17 | [MOJ](https://adlm.moj.gov.sa/attach/1400.pdf) | — | SECONDARY_VERIFIED |
| Shafi’i | One year in sounder position; not two; conditions on payer, wealth and recipient. | Pooled payment is not universally permissible under all schools; trade exception in B2 p17. | B2A: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  17 Q3; D-A: Dorar 2432 citing البغوي شرح السنة 6/32, المغني 2/471, المجموع 6/146, الذخيرة 3/137 | [D-A](https://dorar.net/feqhia/2432) | — | REQUIRES_EXPERT_REVIEW |
| Hanbali | Advance after nisab permitted; exact two-year limit not independently verified. | Pooled payment is not universally permissible under all schools; trade exception in B2 p17. | B2A: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  17 Q3; D-A: Dorar 2432 citing البغوي شرح السنة 6/32, المغني 2/471, المجموع 6/146, الذخيرة 3/137 | [D-A](https://dorar.net/feqhia/2432) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| NZF | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |

Consensus note (stated by the source): no advance payment before owning nisab. Dorar 2432 reports this agreement from al-Baghawi, Ibn Qudama, al-Nawawi and al-Qarafi. After nisab is owned, the Hanafi, Shafi'i and Hanbali schools (and a narration from Malik) allow advance payment; the Maliki school's relied-upon view and one Shafi'i wajh forbid it (MOJ abstract).

**Software implication:** Label advance payment separately; respect school-specific limits and reconcile at actual due date.

## H6 — Lunar versus Gregorian year

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Lunar year; no classical text on 2.577% solar adjustment. | Financial wealth at 2.5% per lunar year. | B1H: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  4–7; D-H: Dorar editorial team, مضي الحول, | [D-H](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| Maliki | Lunar year; no classical text on 2.577% solar adjustment. | Financial wealth at 2.5% per lunar year. | B1H: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  4–7; D-H: Dorar editorial team, مضي الحول, | [D-H](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| Shafi’i | Lunar year; no classical text on 2.577% solar adjustment. | Financial wealth at 2.5% per lunar year. | B1H: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  4–7; D-H: Dorar editorial team, مضي الحول, | [D-H](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| Hanbali | Lunar year; no classical text on 2.577% solar adjustment. | Financial wealth at 2.5% per lunar year. | B1H: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  4–7; D-H: Dorar editorial team, مضي الحول, | [D-H](https://dorar.net/feqhia/2113) | — | SECONDARY_VERIFIED |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | Lunar year (354 days); if a solar year is used the rate is 2.577% (2.5775% in a leap year). | Clause 3/2/4 and footnote 2. | AA2: AAOIFI Shari'ah Standard 35, via islamicmarkets.com transcription, cl. 3/2/4 | [AA2](https://islamicmarkets.com/publications/zakah-scope-of-standard) | — | SECONDARY_VERIFIED |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Lunar months specified in annual announcement. | No solar alternative verified. | PS03: Palestinian Higher Fatwa Council, مقادير صدقة الفطر وفدية الصوم ونصاب زكاة المال 1447/2026,  2026-02-23 | [PS03](https://www.darifta.ps/news/shownew.php?title=%EF%BB%BF%D9%85%D9%82%D8%A7%D8%AF%D9%8A%D8%B1+%D8%B5%D8%AF%D9%82%D8%A9+%D8%A7%D9%84%D9%81%D8%B7%D8%B1%D8%8C+%D9%88%D9%81%D8%AF%D9%8A%D8%A9+%D8%A7%D9%84%D8%B5%D9%88%D9%85%D8%8C+%D9%88%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%85%D8%A7%D9%84+%D9%84%D9%87%D8%B0%D8%A7+%D8%A7%D9%84%D8%B9%D8%A7%D9%85+1447%D9%87%D9%80%2F2026%D9%85) | — | PRIMARY_VERIFIED |
| NZF | Lunar recommended; solar alternative 2.577% attributed to AAOIFI. | AAOIFI clause now confirmed via a transcription of the standard (see AAOIFI row). | NZ-S: National Zakat Foundation, Can a solar year be used for Zakat calculation?,  undated | [NZ-S](https://nzf.org.uk/knowledge/can-a-solar-year-be-used-for-zakat-calculation/) | — | PRIMARY_VERIFIED |

Arithmetic note: 2.5% × 365.2422 / 354.367 ≈ 2.577%. This is an annualized convention, not proof that delaying an already due payment is permissible.

**Software implication:** Use lunar anniversaries by default; solar adjustment is a separately sourced convention, not a classical school rate.

## J1 — Customary permissible personal jewellery

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Gold and silver jewellery included even if worn. | Nisab and hawl apply. Note: the Mabsut 2/176 pointer was not re-seen in this review; Tabyin and Fath al-Qadir were. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-J: al-Sarakhsi, المبسوط, زكاة الحلي المعد للاستعمال, 2 176; Dorar 2134 also cites تبيين الحقائق 1/277 and فتح القدير 2/215 | [D-J](https://dorar.net/feqhia/2134) | — | SECONDARY_VERIFIED |
| Maliki | Permissible customary use exempt. | Nisab and hawl apply where liable. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-J: al-Sarakhsi, المبسوط, زكاة الحلي المعد للاستعمال, 2 176 | [D-J](https://dorar.net/feqhia/2134) | — | SECONDARY_VERIFIED |
| Shafi’i | Permissible customary use exempt. | Nisab and hawl apply where liable. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-J: al-Sarakhsi, المبسوط, زكاة الحلي المعد للاستعمال, 2 176 | [D-J](https://dorar.net/feqhia/2134) | — | SECONDARY_VERIFIED |
| Hanbali | Permissible customary use exempt; alternative narration includes. | Nisab and hawl apply where liable. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-J: al-Sarakhsi, المبسوط, زكاة الحلي المعد للاستعمال, 2 176 | [D-J](https://dorar.net/feqhia/2134) | — | SECONDARY_VERIFIED |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Customary jewellery exempt. | Beyond custom differs. | PS13: Palestinian Dar al-Ifta, فتاوى دار الإفتاء الفلسطينية, 6 65 | [PS13](https://darifta.ps/press/fatawa6/fatawa6.pdf#page=65) | — | PRIMARY_VERIFIED |
| NZF | Personal gold and silver jewellery generally included; acknowledges disagreement. | Other metals not included merely for being valuable. | NZ-J: National Zakat Foundation, Zakat on Gold and Silver,  undated | [NZ-J](https://nzf.org.uk/knowledge/zakat-on-gold-silver-jewellery/) | — | PRIMARY_VERIFIED |

**Software implication:** Require purpose and school-specific exemption; do not apply a universal jewellery exclusion.

## J2 — Excessive, savings, rental or expense-sale jewellery

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Gold/silver included regardless of these purposes. | B1 p13 reports rental and expense-sale inclusion; exact school qualifications not fully verified. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-C: Ibn Juzayy, القوانين الفقهية, الحلي المتخذ للتجارة,  69 | [D-C](https://dorar.net/feqhia/2138) | — | REQUIRES_EXPERT_REVIEW |
| Maliki | Savings/trade not covered by use exemption; rental and excess details unresolved. | B1 p13 reports rental and expense-sale inclusion; exact school qualifications not fully verified. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-C: Ibn Juzayy, القوانين الفقهية, الحلي المتخذ للتجارة,  69 | [D-C](https://dorar.net/feqhia/2138) | — | REQUIRES_EXPERT_REVIEW |
| Shafi’i | Hoarded jewellery liable; rental and excess details unresolved. | B1 p13 reports rental and expense-sale inclusion; exact school qualifications not fully verified. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-C: Ibn Juzayy, القوانين الفقهية, الحلي المتخذ للتجارة,  69 | [D-C](https://dorar.net/feqhia/2138) | — | REQUIRES_EXPERT_REVIEW |
| Hanbali | Savings/trade not covered by use exemption; rental and excess details unresolved. | B1 p13 reports rental and expense-sale inclusion; exact school qualifications not fully verified. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-C: Ibn Juzayy, القوانين الفقهية, الحلي المتخذ للتجارة,  69 | [D-C](https://dorar.net/feqhia/2138) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Beyond customary amount liable; savings/trade gold liable. | Rental and expense-sale treatment not independently established. | PS13: Palestinian Dar al-Ifta, فتاوى دار الإفتاء الفلسطينية, 6 65 | [PS13](https://darifta.ps/press/fatawa6/fatawa6.pdf#page=65) | — | PRIMARY_VERIFIED |
| NZF | Investment gold and silver included. | Rental-specific rule not found. | NZ-J: National Zakat Foundation, Zakat on Gold and Silver,  undated | [NZ-J](https://nzf.org.uk/knowledge/zakat-on-gold-silver-jewellery/) | — | PRIMARY_VERIFIED |

**Software implication:** Separate actual use, hoarding, rental and resale; excess-only versus whole-item liability needs verification.

## J3 — Forbidden items, white gold, gemstones and gold funds

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Forbidden gold/silver liable; no classical text on ETFs; inferred from metal ownership and trade principles. | White gold follows actual gold content; gemstones excluded unless trade (B2 p78); fund-specific rulings unresolved. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-F: al-Nawawi, المجموع, الحلي المحرم, 6 35; D-G2: Dorar 2146 citing ابن عبد البر الاستذكار 3/153 and المغني 3/44 (gemstones); Dorar 2142 (gold/silver vessels zakatable) | [D-F](https://dorar.net/feqhia/2136); [D-G2](https://dorar.net/feqhia/2146) | أجمعوا أن لا زكاة في الحلي إذا كان جوهرا أو ياقوتا | REQUIRES_EXPERT_REVIEW |
| Maliki | Forbidden gold/silver liable; no classical text on ETFs; inferred from metal ownership and trade principles. | White gold follows actual gold content; gemstones excluded unless trade (B2 p78); fund-specific rulings unresolved. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-F: al-Nawawi, المجموع, الحلي المحرم, 6 35; D-G2: Dorar 2146 citing ابن عبد البر الاستذكار 3/153 and المغني 3/44 (gemstones); Dorar 2142 (gold/silver vessels zakatable) | [D-F](https://dorar.net/feqhia/2136); [D-G2](https://dorar.net/feqhia/2146) | أجمعوا أن لا زكاة في الحلي إذا كان جوهرا أو ياقوتا | REQUIRES_EXPERT_REVIEW |
| Shafi’i | Forbidden gold/silver liable; no classical text on ETFs; inferred from metal ownership and trade principles. | White gold follows actual gold content; gemstones excluded unless trade (B2 p78); fund-specific rulings unresolved. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-F: al-Nawawi, المجموع, الحلي المحرم, 6 35; D-G2: Dorar 2146 citing ابن عبد البر الاستذكار 3/153 and المغني 3/44 (gemstones); Dorar 2142 (gold/silver vessels zakatable) | [D-F](https://dorar.net/feqhia/2136); [D-G2](https://dorar.net/feqhia/2146) | أجمعوا أن لا زكاة في الحلي إذا كان جوهرا أو ياقوتا | REQUIRES_EXPERT_REVIEW |
| Hanbali | Forbidden gold/silver liable; no classical text on ETFs; inferred from metal ownership and trade principles. | White gold follows actual gold content; gemstones excluded unless trade (B2 p78); fund-specific rulings unresolved. | B1J: Abdullah bin Muhammad al-Juhani, الأصول في مسائل الفقه – كتاب الزكاة,  11, 13–14; B2J: Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, شرح كتاب الزكاة,  76–78; D-F: al-Nawawi, المجموع, الحلي المحرم, 6 35; D-G2: Dorar 2146 citing ابن عبد البر الاستذكار 3/153 and المغني 3/44 (gemstones); Dorar 2142 (gold/silver vessels zakatable) | [D-F](https://dorar.net/feqhia/2136); [D-G2](https://dorar.net/feqhia/2146) | أجمعوا أن لا زكاة في الحلي إذا كان جوهرا أو ياقوتا | REQUIRES_EXPERT_REVIEW |
| IIFA | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| AAOIFI Standard 35 | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| Kuwait Zakat House | White gold follows yellow gold rules. | Board ruling reported by Dorar; official original not obtained. | D-W: Kuwait Zakat House Sharia board, أحكام وفتاوى الزكاة والصدقات والنذور والكفارات, زكاة الذهب الأبيض,  29 | [D-W](https://dorar.net/feqhia/2140) | — | SECONDARY_VERIFIED |
| Palestinian Dar al-Ifta / Council | not_found | No sufficiently specific evidence retrieved. | — | — | — | NOT_FOUND |
| NZF | Gold/silver ornaments and bullion liable; mixed metals assessed by content. | ETF allocation and unallocated claims not established. | NZ-J: National Zakat Foundation, Zakat on Gold and Silver,  undated | [NZ-J](https://nzf.org.uk/knowledge/zakat-on-gold-silver-jewellery/) | — | PRIMARY_VERIFIED |

Consensus note (stated by the source): Ibn Abd al-Barr reports agreement that gemstone jewellery without gold or silver is not zakatable unless held for trade. The four-school rows stay REQUIRES_EXPERT_REVIEW only because of the ETF/fund part.

**Software implication:** Classify actual metal and ownership rights; distinguish physical gold from fund shares and contractual claims.

---

# Part B — Debts, receivables, investments, trade, pensions and crypto

## D1 — Debt as a bar to Zakat

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Deduct qualifying human-claim debts, including deferred debts. | Prior Zakat and kharaj also cited; vows and expiations excluded. Crop exception; exact apparent-wealth boundaries not fully verified. | B2D: شرح كتاب الزكاة (1444/2023), printed pp. 25–26 (PDF 28–29); K2H: Kuwait Zakat House symposium 2, PDF p197 | [K2H](https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=197) | الدين الذي يمنع وجوب الزكاة هو ما كان له مطالب من جهة العباد | SECONDARY_VERIFIED |
| Maliki | Debt affects hidden monetary wealth, not generally apparent livestock/crops. | Surplus assets may offset debt; deferred dowry and previous Zakat cited; expiation excluded in hosted comparative paper. | B1D: الأصول في مسائل الفقه – كتاب الزكاة — عبد الله بن محمد الجهني, 62–63; B2D: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 25–26; K2M: Second contemporary Zakat symposium proceedings — Research paper hosted by Kuwait Zakat House; author not established; cites al-Baji, المنتقى 2/117, PDF p199 | [K2M](https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=199) | — | SECONDARY_VERIFIED |
| Shafi’i | Relied-upon (أظهر الأقوال): debt does not prevent Zakat, whether due or deferred, human or divine. | Other opinions in the school exist (debt prevents); the أظهر is relied upon. Dorar 2115 cross-check retained, but its citation string mixes in كشاف القناع (a Hanbali book), so B2/مغني المحتاج is the primary pointer. | B2D: B2 printed p25, quoting مغني المحتاج 2/125 (al-Khatib al-Shirbini); DS: Dorar 2115 citing المجموع 5/344 | [DS](https://dorar.net/feqhia/2115) | ولا يمنع الدين وجوبها سواء كان حالا أم لا | SECONDARY_VERIFIED |
| Hanbali | Human-owed debt prevents Zakat outright (مطلقا); debt owed to God: two opinions. | B2 states the school position; original Hanbali text (e.g. كشاف القناع) not reopened in this pass. | B2D: شرح كتاب الزكاة (1444/2023), printed pp. 25–26 (PDF 28–29) | — (supplied file or unavailable) | دين الآدمي مطلقا يمنع وجوب الزكاة | SECONDARY_VERIFIED |
| IIFA | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | Debts that financed current zakatable (trade) assets are deducted; debts that financed non-zakatable fixed assets are not. | Institution/company-oriented standard; unpaid interest is never deducted (6/2/4). | AA2: AAOIFI Shari'ah Standard 35 (Zakah), clauses 6/2/1, 6/2/2, 6/2/4 and scope — via islamicmarkets.com transcription | [AA2](https://islamicmarkets.com/publications/zakah-scope-of-standard) | — (English text: “should be deducted from the Zakah base”) | SECONDARY_VERIFIED |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Currently due eligible debt reduces wealth. | Future obligations do not prevent Zakat; essential needs relevant. | PS05: حكم زكاة المال المختلط — Palestinian Dar al-Ifta; Muhammad Ahmad Hussein, Fatwa 891; Council 2/95, 2012-02-23 | [PS05](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=حكم+زكاة+المال+المختلط) | — | SECONDARY_VERIFIED |
| NZF | Qualifying debt reduces base. | Conditional upcoming principal; no interest. | NZD: Debts and liabilities in the context of paying Zakat — NZF; approved Mufti Amjad, 2023-08-09 | [NZD](https://nzf.org.uk/knowledge/payment-of-zakat-deductible-liabilities/) | — | PRIMARY_VERIFIED |

**Software implication:** Distinguish debt claimant, asset class and timing; never impose a universal deduction.

## D2 — Debt deduction horizon and modern loans

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Classical broad debt deduction; no classical text for modern loan products. | Inferred from debt principle; product-specific enforceability and deferred terms require review. | B2D: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 25–26 | — (supplied file or unavailable) | — | REQUIRES_EXPERT_REVIEW |
| Maliki | Qualifying debt may include deferred dowry; no classical text for mortgage or credit card. | Hidden wealth and offset restrictions; modern loan horizon unverified. | K2M: Second contemporary Zakat symposium proceedings — Research paper hosted by Kuwait Zakat House; author not established; cites al-Baji, المنتقى 2/117, PDF p199; B1D: الأصول في مسائل الفقه – كتاب الزكاة — عبد الله بن محمد الجهني, 62–63 | [K2M](https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=199) | — | REQUIRES_EXPERT_REVIEW |
| Shafi’i | No deduction under relied-upon principle; modern loan types are applications, not classical texts. | Alternative view not operationally verified. | DS: الموسوعة الفقهية: بلوغ النصاب — Dorar; cites al-Nawawi, المجموع 5/344; al-Mawardi, الحاوي 3/309; al-Buhuti, كشاف القناع 2/178, section 5 | [DS](https://dorar.net/feqhia/2115) | — | SECONDARY_VERIFIED |
| Hanbali | Classical broad debt deduction; no classical text for modern loan products. | Inferred from debt principle; product-specific enforceability and deferred terms require review. | B2D: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 25–26 | — (supplied file or unavailable) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | Deduction depends on what the debt financed (zakatable vs fixed assets), not on the loan label; interest excluded. | No personal mortgage/credit-card horizon rule in the retrieved clauses. | AA2: AAOIFI Shari'ah Standard 35 (Zakah), clauses 6/2/1, 6/2/2, 6/2/4 and scope — via islamicmarkets.com transcription | [AA2](https://islamicmarkets.com/publications/zakah-scope-of-standard) | — | SECONDARY_VERIFIED |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Due only, not future instalments. | Mortgage/card/personal/student loan labels alone do not establish eligibility. | PS05: حكم زكاة المال المختلط — Palestinian Dar al-Ifta; Muhammad Ahmad Hussein, Fatwa 891; Council 2/95, 2012-02-23 | [PS05](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=حكم+زكاة+المال+المختلط) | — | SECONDARY_VERIFIED |
| NZF | Recallable personal loans may be fully deducted; contractual loans up to 12 lunar months principal. | Arrears eligible; student loans not in repayment excluded; deduction discouraged unless repayment ability affected; no interest; credit-card-specific rule not retrieved. | NZD: Debts and liabilities in the context of paying Zakat — NZF; approved Mufti Amjad, 2023-08-09; NZD2: Which debts can be deducted from my Zakat calculation? — NZF, Date not established | [NZD](https://nzf.org.uk/knowledge/payment-of-zakat-deductible-liabilities/); [NZD2](https://nzf.org.uk/knowledge/which-debts-can-be-deducted-from-my-zakat-calculation/) | — | PRIMARY_VERIFIED |

**Software implication:** Separate outstanding principal, due amount and next lunar-year principal; apply only the selected verified rule.

## D3 — Surplus assets, borrowing purpose and Hawl

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Opening and closing monetary Nisab; qualifying debt can reduce base. | Exact interaction with mid-year debt and surplus assets unverified. | B2H: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 30–32; B2D: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 25–26 | — (supplied file or unavailable) | — | REQUIRES_EXPERT_REVIEW |
| Maliki | Surplus non-zakatable assets may cover debt before monetary deduction (reported in comparative paper only). | Correction: the earlier B2O citation (B2 p138) is the section on sea-extracted wealth and does not support this rule; removed. Only the Kuwait symposium paper remains. | K2M: Kuwait Zakat House symposium 2, PDF p199, citing al-Baji المنتقى 2/117 | [K2M](https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=199) | — | REQUIRES_EXPERT_REVIEW |
| Shafi’i | Debt does not affect Nisab through deduction under relied-upon view. | Continuous monetary Nisab; trade exception at year end. | DS: الموسوعة الفقهية: بلوغ النصاب — Dorar; cites al-Nawawi, المجموع 5/344; al-Mawardi, الحاوي 3/309; al-Buhuti, كشاف القناع 2/178, section 5; B2H: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 30–32 | [DS](https://dorar.net/feqhia/2115) | — | SECONDARY_VERIFIED |
| Hanbali | Continuous monetary Nisab and debt deduction reported. | Exact debt timing and offset conditions not established. | B2H: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 30–32; B2D: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 25–26 | — (supplied file or unavailable) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | not_found | No applicable verified passage retrieved. | AA: SS 35 Zakah — AAOIFI, Issued 2008-11-28; clauses inaccessible | [AA](https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah) | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Essential needs and due debt relevant at assessment. | No local historical Hawl or luxury/trade borrowing rule verified. B1 p63 restrictions are author preference, not automatically local or school doctrine. | PS05: حكم زكاة المال المختلط — Palestinian Dar al-Ifta; Muhammad Ahmad Hussein, Fatwa 891; Council 2/95, 2012-02-23; B1D: الأصول في مسائل الفقه – كتاب الزكاة — عبد الله بن محمد الجهني, 62–63 | [PS05](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=حكم+زكاة+المال+المختلط) | — | REQUIRES_EXPERT_REVIEW |
| NZF | Debt deduction discouraged if repayment unaffected. | Not a verified surplus-asset offset or Hawl continuity rule. | NZD: Debts and liabilities in the context of paying Zakat — NZF; approved Mufti Amjad, 2023-08-09 | [NZD](https://nzf.org.uk/knowledge/payment-of-zakat-deductible-liabilities/) | — | PRIMARY_VERIFIED |

**Software implication:** Record surplus assets and debt purpose separately; do not infer debt-adjusted historical Hawl from closing-date deductions.

## D4 — Unpaid prior Zakat as debt

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Prior unpaid Zakat reduces subsequent base. | Actual accrued obligation, not estimated or assumed unpaid amount. | B2D: شرح كتاب الزكاة (1444/2023), printed pp. 25–26 (PDF 28–29); K2H: Kuwait Zakat House symposium 2, PDF p197 | [K2H](https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=197) | سواء كان دينا لله كزكاة وخراج | SECONDARY_VERIFIED |
| Maliki | Prior Zakat listed among deductible debts in comparative proceedings. | Original school text and precise conditions not verified. | K2M: Second contemporary Zakat symposium proceedings — Research paper hosted by Kuwait Zakat House; author not established; cites al-Baji, المنتقى 2/117, PDF p199 | [K2M](https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=199) | — | REQUIRES_EXPERT_REVIEW |
| Shafi’i | Debt owed to God, including Zakat, does not prevent Zakat (أظهر الأقوال). | Same Mughni al-Muhtaj passage explicitly lists الزكاة among divine debts. | B2D: B2 printed p25, quoting مغني المحتاج 2/125 | [DS](https://dorar.net/feqhia/2115) | لله تعالى كالزكاة والكفارة والنذر أم لا في أظهر الأقوال | SECONDARY_VERIFIED |
| Hanbali | Debt owed to God (incl. prior Zakat): two opinions within the school. | B2 reports both opinions without stating the relied-upon one. | B2D: شرح كتاب الزكاة (1444/2023), printed pp. 25–26 (PDF 28–29) | — (supplied file or unavailable) | أما دين الله ففي قول يمنع وفي قول لا | DISPUTED |
| IIFA | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | not_found | No applicable verified passage retrieved. | AA: SS 35 Zakah — AAOIFI, Issued 2008-11-28; clauses inaccessible | [AA](https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah) | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| NZF | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |

**Software implication:** Track prior obligations separately; deduct only when the selected authority supports it.

## R1 — Receivables and collection

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Strong collectible loan/trade debt accrues annually; payment may await collection. | Denied debt without proof (mal dimar) has no prior-year Zakat; new Hawl on recovery. Do not equate every insolvent debtor with denied debt. Medium/weak debt collection thresholds unresolved. | B2Rb: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 24–25; DR: الموسوعة الفقهية: الملك التام — Dorar; cites Ibn Nujaym, البحر الرائق 2/223; al-Baji, المنتقى 2/114; Ulayش, منح الجليل 2/61, receivables section | [DR](https://dorar.net/feqhia/2111) | — | SECONDARY_VERIFIED |
| Maliki | One year on collection is reported for ordinary loan receivables. | Trading merchant (mudir) receivables and other debt origins differ; solvent annual treatment cannot be generalized. | B2Rb: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 24–25; K7: Seventh contemporary Zakat symposium proceedings — Research paper hosted by Kuwait Zakat House; author not established; cites Ibn Qudama, المغني 3/46–47; al-Dasuqi 1/466,474, printed 117 / PDF 118 | [K7](https://www.zakathouse.org.kw/pdfencyclopedia/nadwa7.pdf#page=118) | — | REQUIRES_EXPERT_REVIEW |
| Shafi’i | Collectible debt annually; inaccessible/deferred debt may be paid on recovery for prior years. | Alternative no-accrual view exists for uncollectible debt; precise maturity distinctions need original check. | B2Rb: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 24–25; B1R: الأصول في مسائل الفقه – كتاب الزكاة — عبد الله بن محمد الجهني, 61–62; K7: Seventh contemporary Zakat symposium proceedings — Research paper hosted by Kuwait Zakat House; author not established; cites Ibn Qudama, المغني 3/46–47; al-Dasuqi 1/466,474, printed 117 / PDF 118 | [K7](https://www.zakathouse.org.kw/pdfencyclopedia/nadwa7.pdf#page=118) | — | SECONDARY_VERIFIED |
| Hanbali | Collectible debt accrues annually, payment can await recovery. | Deferred/uncollectible debt: prior-year payment view reported; alternative no-accrual narration exists. | B2Rb: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 24–25; K7: Seventh contemporary Zakat symposium proceedings — Research paper hosted by Kuwait Zakat House; author not established; cites Ibn Qudama, المغني 3/46–47; al-Dasuqi 1/466,474, printed 117 / PDF 118 | [K7](https://www.zakathouse.org.kw/pdfencyclopedia/nadwa7.pdf#page=118) | — | SECONDARY_VERIFIED |
| IIFA | Solvent willing debtor: annual Zakat; insolvent/delaying debtor: one Hawl after recovery. | Do not confuse one Hawl after receipt with immediate one-year payment; deferred debt not separately settled by cited resolution. | I1: Zakat on debts — IIFA, 1 (1/2), 1985-12-28 | [I1](https://iifa-aifi.org/en/32192.html) | — | SECONDARY_VERIFIED |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | Receivables are zakatable after subtracting doubtful debts. | Scope statement; detailed receivable clauses not retrieved. | AA2: AAOIFI Shari'ah Standard 35 (Zakah), clauses 6/2/1, 6/2/2, 6/2/4 and scope — via islamicmarkets.com transcription | [AA2](https://islamicmarkets.com/publications/zakah-scope-of-standard) | — | SECONDARY_VERIFIED |
| Kuwait Zakat House | Collectible business receivables annual; written-off debt recovered later: one year on receipt. | Corporate guidance; not necessarily personal debt policy. | K22: أهم أحكام وفتاوى الزكاة — Kuwait Zakat House, printed 45 / PDF 46 (2022 filename); K19: دليل الإرشادات لحساب زكاة الشركات — Kuwait Zakat House, item 99, PDF 79 (2019 filename) | [K22](https://webapps.zakathouse.org.kw/pdf/ahamm2022.pdf#page=46); [K19](https://webapps.zakathouse.org.kw/pdf/ershad2019.pdf#page=79) | — | PRIMARY_VERIFIED |
| Palestinian Dar al-Ifta / Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| NZF | Strong debts expected to be repaid included. | Weak wage/dowry claims excluded before receipt; exact doubtful debt arrears not retrieved. | NZD: Debts and liabilities in the context of paying Zakat — NZF; approved Mufti Amjad, 2023-08-09 | [NZD](https://nzf.org.uk/knowledge/payment-of-zakat-deductible-liabilities/) | — | PRIMARY_VERIFIED |

**Software implication:** Distinguish debt origin, enforceability, maturity, collectibility, accrual and payment date.

## R2 — Unpaid wages, deferred dowry, end-of-service benefits

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| Hanafi | Weak debt principle relevant to dowry and wages; modern severance has no classical text. | Exact collection threshold and Hawl require original confirmation. | B2Mb: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 35–39; B2Rb: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 24–25 | — (supplied file or unavailable) | — | REQUIRES_EXPERT_REVIEW |
| Maliki | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Shafi’i | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Hanbali | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| IIFA | End-of-service benefit not zakatable during service; add to assets once determined and made payable. | Resolution VI(a); not a blanket ruling on unpaid wages or deferred dowry. | I143: زكاة الحسابات المقيدة وشركات التأمين الإسلامية والتأمينات النقدية ومكافآت نهاية الخدمة — IIFA, 143 (1/16), 2005-04-14, clauses I, II, VI | [I143](https://iifa-aifi.org/ar/2171.html) | لعدم تحقق الملك التام | PRIMARY_VERIFIED |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | not_found | No applicable verified passage retrieved. | AA: SS 35 Zakah — AAOIFI, Issued 2008-11-28; clauses inaccessible | [AA](https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah) | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| NZF | Outstanding wages and dowry excluded from strong receivables. | Severance not addressed in retrieved page. | NZD: Debts and liabilities in the context of paying Zakat — NZF; approved Mufti Amjad, 2023-08-09 | [NZD](https://nzf.org.uk/knowledge/payment-of-zakat-deductible-liabilities/) | — | PRIMARY_VERIFIED |

**Software implication:** Separate earned enforceable claims from contingent benefits and actual receipt.

## S1 — Shares: trading, income, company payment and dividends

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| All four schools (Hanafi, Maliki, Shafi’i, Hanbali) | No classical text; inferred from trade intention and ownership of underlying wealth. | No school-specific corporate-share formula established. | DT: الموسوعة الفقهية: نية التجارة عند التملك — Dorar; cites al-Babarti, العناية 2/218; al-Mawwaq, التاج والإكليل 2/318; al-Nawawi, المجموع 6/48; al-Buhuti, كشاف القناع 2/240–241, intention section; DU: الموسوعة الفقهية: العروض غير المعدة للتجارة — Dorar; cites al-Nawawi, شرح صحيح مسلم 7/55, non-trade assets section | [DT](https://dorar.net/feqhia/2174); [DU](https://dorar.net/feqhia/2169) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | Trading shares at market value; income shares look through to eligible company assets. | Resolution 28 allows authorized company payment; 121 clarifies income-only treatment when no eligible underlying assets. Avoid double payment; dividend conditions apply. | I28: Zakat on shares — IIFA, 28 (3/4), 1988-02-11; I121: Zakat on shares held for income — IIFA, 121 (3/13), 2001-12-27 | [I28](https://iifa-aifi.org/en/33247.html); [I121](https://iifa-aifi.org/en/2093.html) | — | SECONDARY_VERIFIED |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | not_found | No applicable verified passage retrieved. | AA: SS 35 Zakah — AAOIFI, Issued 2008-11-28; clauses inaccessible | [AA](https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah) | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Trading shares at market value; fixed-asset income companies: profits-only preferred. | Profits subject to Nisab and Hawl; not all income portfolios qualify. | PS11: Council decision on shares — Palestinian Higher Fatwa Council, 1/133, 2015-10-22, sections 4–5 | [PS11](https://www.darifta.ps/majles/show.php?id=240#page=2) | — | SECONDARY_VERIFIED |
| NZF | Trading at market value; long-term holdings underlying eligible assets. | 25% proxy where appropriate, not a universal percentage. | NZS: Zakat on shares — NZF, Approved 2023-08-08 | [NZS](https://nzf.org.uk/knowledge/zakat-on-shares/) | — | SECONDARY_VERIFIED |

**Software implication:** Separate trading valuation, underlying assets, dividend-only conditions and company-paid Zakat.

## S2 — Funds, ETFs, REITs, sukuk, bonds and unlawful returns

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| All four schools (Hanafi, Maliki, Shafi’i, Hanbali) | No classical text; inferred from partnership, trade goods, receivables and ownership. | No school-specific fund, REIT or sukuk percentage verified. | DT: الموسوعة الفقهية: نية التجارة عند التملك — Dorar; cites al-Babarti, العناية 2/218; al-Mawwaq, التاج والإكليل 2/318; al-Nawawi, المجموع 6/48; al-Buhuti, كشاف القناع 2/240–241, intention section; B2S: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 92–95 | [DT](https://dorar.net/feqhia/2174) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | Investment-account balances and profits subject to conditions even when withdrawal restricted. | 143 I(a) is not a universal fund/bond rule; share look-through under 121 is relevant by analogy only. | I143: زكاة الحسابات المقيدة وشركات التأمين الإسلامية والتأمينات النقدية ومكافآت نهاية الخدمة — IIFA, 143 (1/16), 2005-04-14, clauses I, II, VI; I121: Zakat on shares held for income — IIFA, 121 (3/13), 2001-12-27 | [I143](https://iifa-aifi.org/ar/2171.html); [I121](https://iifa-aifi.org/en/2093.html) | — | REQUIRES_EXPERT_REVIEW |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | not_found | No applicable verified passage retrieved. | AA: SS 35 Zakah — AAOIFI, Issued 2008-11-28; clauses inaccessible | [AA](https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah) | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| NZF | Underlying-asset approach and pension fund proxies are relevant. | No verified universal ETF/REIT/sukuk rule; fixed-interest capital proxy 100% in pension context only; unlawful returns separate. | NZS: Zakat on shares — NZF, Approved 2023-08-08; NZP: Pensions — NZF, Approved 2023-08-08 | [NZS](https://nzf.org.uk/knowledge/zakat-on-shares/); [NZP](https://nzf.org.uk/knowledge/pensions/) | — | REQUIRES_EXPERT_REVIEW |

**Software implication:** Classify instrument ownership and underlying assets; separate lawful principal from impermissible income.

## T1 — Trade goods valuation and change of intention

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| All four schools (Hanafi, Maliki, Shafi’i, Hanbali) | Trade intention at acquisition is the standard position; switching to personal use removes trade status. | Shafii Karabisi and a Hanbali narration allow later intention alone; market valuation at obligation date supported generally, school-specific wholesale/retail details unverified. | DT: الموسوعة الفقهية: نية التجارة عند التملك — Dorar; cites al-Babarti, العناية 2/218; al-Mawwaq, التاج والإكليل 2/318; al-Nawawi, المجموع 6/48; al-Buhuti, كشاف القناع 2/240–241, intention section; DV: الموسوعة الفقهية: السعر الذي تقوم عليه عروض التجارة — Dorar; cites Kuwaiti Fiqh Encyclopedia 23/275; Ibn Baz 14/251, valuation section; DI: الموسوعة الفقهية: ما يقوم من موجودات التاجر — Dorar, inventory section | [DT](https://dorar.net/feqhia/2174); [DV](https://dorar.net/feqhia/2194); [DI](https://dorar.net/feqhia/2186) | — | SECONDARY_VERIFIED |
| IIFA | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | not_found | No applicable verified passage retrieved. | AA: SS 35 Zakah — AAOIFI, Issued 2008-11-28; clauses inaccessible | [AA](https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah) | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | Resale land at annual market value; business inventory included, fixed equipment excluded. | Wholesale/retail and later intention changes not established by cited local passages. | PS06: زكاة الأرض المعدة للتجارة — Palestinian Dar al-Ifta, Fatwa 887; Council 2/163, 2018-05-10; PS13: Fatwa collection — Palestinian Dar al-Ifta, 6 / 65–67 (2022) | [PS06](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=زكاة+الأرض+المعدة+للتجارة); [PS13](https://darifta.ps/press/fatawa6/fatawa6.pdf#page=65) | — | SECONDARY_VERIFIED |
| NZF | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |

**Software implication:** Use dated trade valuation, distinguish inventory from equipment, and retain intention history.

## T2 — Rental assets and vehicles

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| All four schools (Hanafi, Maliki, Shafi’i, Hanbali) | Non-trade personal-use property excluded; resale goods treated as trade inventory. | Rental principal follows productive-use principle; precise rent accrual per school not independently verified. | DU: الموسوعة الفقهية: العروض غير المعدة للتجارة — Dorar; cites al-Nawawi, شرح صحيح مسلم 7/55, non-trade assets section; DT: الموسوعة الفقهية: نية التجارة عند التملك — Dorar; cites al-Babarti, العناية 2/218; al-Mawwaq, التاج والإكليل 2/318; al-Nawawi, المجموع 6/48; al-Buhuti, كشاف القناع 2/240–241, intention section; B1T: الأصول في مسائل الفقه – كتاب الزكاة — عبد الله بن محمد الجهني, 15–17; B2S: شرح كتاب الزكاة (1444/2023) — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, 92–95 | [DU](https://dorar.net/feqhia/2169); [DT](https://dorar.net/feqhia/2174) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | Leased real estate principal not zakatable; rent subject to Zakat. | Resolution 2; Hawl and other conditions on income; no automatic levy on property market value. | I2: Zakat on leased real estate — IIFA, 2 (2/2), 1985-12-28 | [I2](https://iifa-aifi.org/en/32196.html) | — | SECONDARY_VERIFIED |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | not_found | No applicable verified passage retrieved. | AA: SS 35 Zakah — AAOIFI, Issued 2008-11-28; clauses inaccessible | [AA](https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah) | — | NOT_FOUND |
| Kuwait Zakat House | Fixed income-producing assets excluded from base; proceeds classified by resulting asset type. | Corporate guidance, not a complete personal rental Hawl ruling. | K22: أهم أحكام وفتاوى الزكاة — Kuwait Zakat House, printed 45 / PDF 46 (2022 filename) | [K22](https://webapps.zakathouse.org.kw/pdf/ahamm2022.pdf#page=46) | — | PRIMARY_VERIFIED |
| Palestinian Dar al-Ifta / Council | Rental principal and personal-use home/car excluded; retained rent and resale assets assessed. | Nisab/Hawl apply to rent; no double counting. | PS13: Fatwa collection — Palestinian Dar al-Ifta, 6 / 65–67 (2022); PS06: زكاة الأرض المعدة للتجارة — Palestinian Dar al-Ifta, Fatwa 887; Council 2/163, 2018-05-10 | [PS13](https://darifta.ps/press/fatawa6/fatawa6.pdf#page=65); [PS06](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=زكاة+الأرض+المعدة+للتجارة) | — | SECONDARY_VERIFIED |
| NZF | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |

**Software implication:** Exclude productive/personal-use principal where applicable; assess rent and resale inventory separately.

## P1 — Pensions and locked retirement wealth

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| All four schools (Hanafi, Maliki, Shafi’i, Hanbali) | No classical text; inferred from full ownership and recoverable debt principles. | DB/DC and early withdrawal tax/penalty rules not established for this school. | DR: الموسوعة الفقهية: الملك التام — Dorar; cites Ibn Nujaym, البحر الرائق 2/223; al-Baji, المنتقى 2/114; Ulayش, منح الجليل 2/61, receivables section; B1R: الأصول في مسائل الفقه – كتاب الزكاة — عبد الله بن محمد الجهني, 61–62 | [DR](https://dorar.net/feqhia/2111) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | Contingent pension/severance excluded during service; employee-controlled savings included. | VI(d): no control over savings account means one year on receipt; I(a) owned restricted investment accounts remain eligible. Tax/penalties not addressed. | I143: زكاة الحسابات المقيدة وشركات التأمين الإسلامية والتأمينات النقدية ومكافآت نهاية الخدمة — IIFA, 143 (1/16), 2005-04-14, clauses I, II, VI | [I143](https://iifa-aifi.org/ar/2171.html) | — | PRIMARY_VERIFIED |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | not_found | No applicable verified passage retrieved. | AA: SS 35 Zakah — AAOIFI, Issued 2008-11-28; clauses inaccessible | [AA](https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah) | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| NZF | Defined benefit excluded; defined contribution assessed on underlying eligible assets. | Published proxies: Shariah 26%, property 15%, equity 27% (also 25% rule of thumb), mixed 50%, fixed-interest capital 100%; UK context; penalty/tax rule not verified. | NZP: Pensions — NZF, Approved 2023-08-08 | [NZP](https://nzf.org.uk/knowledge/pensions/) | — | SECONDARY_VERIFIED |

**Software implication:** Distinguish contingent benefits from owned investment balances; do not automatically deduct hypothetical tax or penalties.

## C1 — Crypto permissibility versus Zakat

| Authority | Position (short) | Conditions | Source + vol/page or resolution | URL | Arabic quote | Status |
|---|---|---|---|---|---|---|
| All four schools (Hanafi, Maliki, Shafi’i, Hanbali) | No classical text; inferred from monetary wealth, trade goods and full ownership. | No classical ruling on coins, stablecoins, staking, token rights or lost keys. | DT: الموسوعة الفقهية: نية التجارة عند التملك — Dorar; cites al-Babarti, العناية 2/218; al-Mawwaq, التاج والإكليل 2/318; al-Nawawi, المجموع 6/48; al-Buhuti, كشاف القناع 2/240–241, intention section; DR: الموسوعة الفقهية: الملك التام — Dorar; cites Ibn Nujaym, البحر الرائق 2/223; al-Baji, المنتقى 2/114; Ulayش, منح الجليل 2/61, receivables section | [DT](https://dorar.net/feqhia/2174); [DR](https://dorar.net/feqhia/2111) | — | REQUIRES_EXPERT_REVIEW |
| IIFA | 2019 electronic-currency resolution is relevant to permissibility debate, not verified Zakat formula. | No definitive token-specific Zakat ruling established here. | I237: Electronic currencies — IIFA, 237 (8/24), November 2019; compilation p640 | [I237](https://iifa-aifi.org/wp-content/uploads/2024/12/IIFA-Resolutions-2024.pdf#page=640) | — | REQUIRES_EXPERT_REVIEW |
| MWL Fiqh Council | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| AAOIFI SS 35 | not_found | No applicable verified passage retrieved. | AA: SS 35 Zakah — AAOIFI, Issued 2008-11-28; clauses inaccessible | [AA](https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah) | — | NOT_FOUND |
| Kuwait Zakat House | not_found | No applicable verified passage retrieved. | — | — (supplied file or unavailable) | — | NOT_FOUND |
| Palestinian Dar al-Ifta / Council | 2017 reported prohibition on dealing in virtual currencies as then described. | Original council page not located; no holding-Zakat ruling established. | PSCR: Virtual currency ruling (2017), reported text — Palestinian Higher Fatwa Council, Original number/date not established; Jordan Iftaa Research 231 cited by v0.7 | [PSCR](https://bnews.ps/ar/node/17799) | ما دام واقعها كما وصف | SECONDARY_VERIFIED |
| NZF | Coin-type and resale crypto valued at market value for Zakat. | Stablecoin, staking, locked/lost wallet specifics not verified; not a blanket permissibility endorsement. | NZC: Zakat on cryptocurrencies — NZF, Approved 2023-08-13 | [NZC](https://nzf.org.uk/knowledge/zakat-on-cryptocurrencies/) | — | SECONDARY_VERIFIED |

**Software implication:** Separate permissibility warning from Zakat eligibility; unsupported tokens and inaccessible wallets require review.

---

## Gaps (combined)

**Part A**
- AAOIFI read only via a third-party transcription; MWL only resolution 5/6; Kuwait Zakat House official originals not obtained.
- Shamela original editions and exact school-specific volume/page references remain incomplete; no claim of exhaustive relied-upon positions.
- Exact proportional versus value aggregation, alloy thresholds, Maliki short advance window and Hanbali multi-year limit need primary confirmation.
- Institutional hawl continuity, independent acquisitions, and jewellery subcases remain incomplete; gold ETF and allocated/unallocated ownership rulings not verified.
- Palestinian continuous hawl and pooled salary are not established by the cited local rulings. The Maliki advance-payment qualification is particularly important for v0.7.
- No new source verification is claimed for inherited v0.7 evidence.
- Note for v0.7: continuous hawl and pooled salary are school/majority positions, not Palestinian rulings — the docs must label them that way.

**Part B**
- AAOIFI SS 35: only clauses 3/2/2, 3/2/4, 5/1/2 and 6/2/x were read (third-party transcription); receivable, pension, share and crypto clauses not retrieved. MWL rulings on Part B topics not retrieved.
- Original classical Shamela texts and exact relied-upon qualifications remain unverified for debt categories, receivables, dowry, arrears and rent. B1/B2 page references are inherited from v0.7, not a new full-page audit.
- Kuwait symposium research papers are not adopted institutional decisions; corporate guidance must not be generalized to personal Zakat.
- Missing authority rows and unverified subcases: deferred and divine debts, debt/Hawl interaction, salary and dowry per school, funds/REITs/sukuk/bonds, wholesale/retail per school, pension taxes/penalties, stablecoins/staking/lost wallets.
- Palestinian crypto original and direct holding-Zakat ruling not obtained. No verified local historical debt/Hawl rule.
- No consensus or full multi-school policy certification claimed.
- Arabic quotations are still missing for most cells; only the B2 pp25–26 and IIFA 143 passages were quoted.

## Source register

- **AA** — AAOIFI, *SS 35 Zakah*; Issued 2008-11-28; clauses inaccessible; https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah; NOT_FOUND. Landing page opened; substantive clauses require sign-in.
- **AA2** — AAOIFI, *Shari'ah Standard No. 35: Zakah*; cl. 3/2/2, 3/2/4 (+fn 2), 5/1/2, 6/2/1–6/2/4 (Part A); clauses 3/2/2, 3/2/4, 5/1/2, 6/2/1, 6/2/2, 6/2/4 (Part B); https://islamicmarkets.com/publications/zakah-scope-of-standard; SECONDARY_VERIFIED. Third-party transcription; official site requires sign-in.
- **B1D** — عبد الله بن محمد الجهني, *الأصول في مسائل الفقه – كتاب الزكاة*; 62–63; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied book, page reference reused from v0.7; not an original classical text. PDF page = printed page
- **B1H** — Abdullah bin Muhammad al-Juhani, *الأصول في مسائل الفقه – كتاب الزكاة*; 4–7; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B1; printed = PDF page; reused v0.7 page register; secondary comparative account.
- **B1J** — Abdullah bin Muhammad al-Juhani, *الأصول في مسائل الفقه – كتاب الزكاة*; 11, 13–14; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B1; printed = PDF page; reused v0.7 page register; secondary comparative account.
- **B1N** — Abdullah bin Muhammad al-Juhani, *الأصول في مسائل الفقه – كتاب الزكاة*; 8–10; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B1; printed = PDF page; reused v0.7 page register; secondary comparative account.
- **B1R** — عبد الله بن محمد الجهني, *الأصول في مسائل الفقه – كتاب الزكاة*; 61–62; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied book, page reference reused from v0.7; not an original classical text. PDF page = printed page
- **B1T** — عبد الله بن محمد الجهني, *الأصول في مسائل الفقه – كتاب الزكاة*; 15–17; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied book, page reference reused from v0.7; not an original classical text. PDF page = printed page
- **B2A** — Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, *شرح كتاب الزكاة*; 17 Q3; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied.
- **B2D** — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, *شرح كتاب الزكاة (1444/2023)*; 25–26 (PDF 28–29); supplied book (B1/B2); SECONDARY_VERIFIED. Re-checked against the book in this pass: p25 Shafi'i (quoting مغني المحتاج 2/125), p26 Hanafi and Hanbali.
- **B2H** — Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, *شرح كتاب الزكاة*; 30–32 Q23–26 (Part A); 30–32 (Part B); supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied.
- **B2J** — Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, *شرح كتاب الزكاة*; 76–78; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied.
- **B2M** — Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, *شرح كتاب الزكاة*; 30–31 Q24; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied.
- **B2Mb** — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, *شرح كتاب الزكاة (1444/2023)*; 35–39; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied book, page reference reused from v0.7; PDF page = printed page + 3.
- **B2N** — Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, *شرح كتاب الزكاة*; 21, 76; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied.
- **B2P** — Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, *شرح كتاب الزكاة*; 78 (PDF 81); supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied. Corrected: adulterated-metal question is on printed p78; p79 concerns bank deposits.
- **B2R** — Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023, *شرح كتاب الزكاة*; 28 Q18; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied.
- **B2Rb** — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, *شرح كتاب الزكاة (1444/2023)*; 24–25; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied book, page reference reused from v0.7; PDF page = printed page + 3.
- **B2S** — قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي, *شرح كتاب الزكاة (1444/2023)*; 92–95; supplied book (B1/B2); SECONDARY_VERIFIED. Supplied book, page reference reused from v0.7; PDF page = printed page + 3.
- **D-A** — Dorar; cites البغوي 6/32, المغني 2/471, المجموع 6/146, الذخيرة 3/137, *حكم تعجيل الزكاة*; 2 471; https://dorar.net/feqhia/2432; SECONDARY_VERIFIED.
- **D-C** — Ibn Juzayy, القوانين الفقهية, *الحلي المتخذ للتجارة*; 69; https://dorar.net/feqhia/2138; SECONDARY_VERIFIED.
- **D-F** — al-Nawawi, المجموع, *الحلي المحرم*; 6 35; https://dorar.net/feqhia/2136; SECONDARY_VERIFIED.
- **D-G** — Dorar; cites al-Shafi'i الأم 2/43, Abu Ubayd الأموال p501, *نصاب زكاة الذهب*; ; https://dorar.net/feqhia/2149; SECONDARY_VERIFIED. States consensus on 20 mithqal citing these authors.
- **D-G2** — Dorar; cites ابن عبد البر الاستذكار 3/153; المغني 3/44, *زكاة المواد الثمينة كالجواهر*; ; https://dorar.net/feqhia/2146; SECONDARY_VERIFIED.
- **D-H** — Dorar editorial team, *مضي الحول*; ; https://dorar.net/feqhia/2113; SECONDARY_VERIFIED.
- **D-J** — al-Sarakhsi, المبسوط, *زكاة الحلي المعد للاستعمال*; 2 176; https://dorar.net/feqhia/2134; SECONDARY_VERIFIED.
- **D-M** — Dorar; cites المبسوط 2/177, فتح القدير 2/221, بداية المجتهد 1/257, التاج والإكليل 2/290, الإنصاف 3/97, كشاف القناع 2/233, *ضم أحد النقدين إلى الآخر في تكميل النصاب*; ; https://dorar.net/feqhia/2155; SECONDARY_VERIFIED.
- **D-N** — Ibn Uthaymin, مجموع فتاوى ورسائل, *حساب نصاب الذهب والفضة بالمقاييس الحديثة*; 18 138; https://dorar.net/feqhia/2153; SECONDARY_VERIFIED.
- **D-P** — Dorar; cites Ibn al-Mundhir via الإقناع 2/628; Ibn Hazm مراتب الإجماع p35, *زكاة الذهب أو الفضة مخلوطا بغيره*; ; https://dorar.net/feqhia/2144; SECONDARY_VERIFIED.
- **D-T** — Ibn Qudama, المغني, *بلوغ النصاب*; 3 36; https://dorar.net/feqhia/2178; SECONDARY_VERIFIED.
- **D-W** — Kuwait Zakat House Sharia board, أحكام وفتاوى الزكاة والصدقات والنذور والكفارات, *زكاة الذهب الأبيض*; 29; https://dorar.net/feqhia/2140; SECONDARY_VERIFIED.
- **DH-B** — Ibn Qudama, المغني, *مضي الحول*; 2 468; https://dorar.net/feqhia/2113; SECONDARY_VERIFIED.
- **DH-K** — al-Kasani, بدائع الصنائع, *مضي الحول*; 2 13; https://dorar.net/feqhia/2113; SECONDARY_VERIFIED.
- **DH-M** — al-Dasuqi, حاشية الدسوقي, *مضي الحول*; 1 432; https://dorar.net/feqhia/2113; SECONDARY_VERIFIED.
- **DH-S** — al-Nawawi, المجموع, *مضي الحول*; 5 367, 370; https://dorar.net/feqhia/2113; SECONDARY_VERIFIED.
- **DI** — Dorar, *الموسوعة الفقهية: ما يقوم من موجودات التاجر*; inventory section; https://dorar.net/feqhia/2186; SECONDARY_VERIFIED.
- **DR** — Dorar; cites Ibn Nujaym, البحر الرائق 2/223; al-Baji, المنتقى 2/114; Ulayش, منح الجليل 2/61, *الموسوعة الفقهية: الملك التام*; receivables section; https://dorar.net/feqhia/2111; SECONDARY_VERIFIED.
- **DS** — Dorar; cites al-Nawawi, المجموع 5/344; al-Mawardi, الحاوي 3/309; al-Buhuti, كشاف القناع 2/178, *الموسوعة الفقهية: بلوغ النصاب*; section 5; https://dorar.net/feqhia/2115; SECONDARY_VERIFIED.
- **DT** — Dorar; cites al-Babarti, العناية 2/218; al-Mawwaq, التاج والإكليل 2/318; al-Nawawi, المجموع 6/48; al-Buhuti, كشاف القناع 2/240–241, *الموسوعة الفقهية: نية التجارة عند التملك*; intention section; https://dorar.net/feqhia/2174; SECONDARY_VERIFIED.
- **DU** — Dorar; cites al-Nawawi, شرح صحيح مسلم 7/55, *الموسوعة الفقهية: العروض غير المعدة للتجارة*; non-trade assets section; https://dorar.net/feqhia/2169; SECONDARY_VERIFIED.
- **DV** — Dorar; cites Kuwaiti Fiqh Encyclopedia 23/275; Ibn Baz 14/251, *الموسوعة الفقهية: السعر الذي تقوم عليه عروض التجارة*; valuation section; https://dorar.net/feqhia/2194; SECONDARY_VERIFIED.
- **I1** — IIFA, *Zakat on debts*; 1 (1/2), 1985-12-28; https://iifa-aifi.org/en/32192.html; SECONDARY_VERIFIED. Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B.
- **I121** — IIFA, *Resolution on shares*; 121 (3/13), 2001-12-27; https://iifa-aifi.org/en/2093.html; PRIMARY_VERIFIED. Reused original-page verification reported in v0.7; not independently reopened in this pass.
- **I143** — IIFA, *زكاة الحسابات المقيدة وشركات التأمين الإسلامية والتأمينات النقدية ومكافآت نهاية الخدمة*; 143 (1/16), 2005-04-14, clauses I, II, VI; https://iifa-aifi.org/ar/2171.html; PRIMARY_VERIFIED.
- **I2** — IIFA, *Resolution on leased real estate*; 2 (2/2), 1985-12-28; https://iifa-aifi.org/en/32196.html; PRIMARY_VERIFIED. Reused original-page verification reported in v0.7; not independently reopened in this pass.
- **I21** — IIFA, *أحكام النقود الورقية وتغير قيمة العملة*; 21 (3/9), 1986-10-16; https://iifa-aifi.org/ar/1679.html; PRIMARY_VERIFIED. Official original passage retrieved in this pass.
- **I237** — IIFA, *Electronic currencies*; 237 (8/24), November 2019; compilation p640; https://iifa-aifi.org/wp-content/uploads/2024/12/IIFA-Resolutions-2024.pdf#page=640; SECONDARY_VERIFIED. Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B.
- **I28** — IIFA, *Resolution on shares*; 28 (3/4), 1988 (exact date not established here) (Part A); 28 (3/4), 1988-02-11 (Part B); https://iifa-aifi.org/en/33247.html; PRIMARY_VERIFIED. Reused original-page verification reported in v0.7; not independently reopened in this pass.
- **IQ1** — IslamQA 128168, quoting al-Nawawi المجموع 5/491, *النقص اليسير في النصاب هل يؤثر على الزكاة؟*; ; https://islamqa.info/ar/answers/128168; SECONDARY_VERIFIED.
- **K19** — Kuwait Zakat House, *دليل الإرشادات لحساب زكاة الشركات*; item 99, PDF 79 (2019 filename); https://webapps.zakathouse.org.kw/pdf/ershad2019.pdf#page=79; PRIMARY_VERIFIED.
- **K22** — Kuwait Zakat House, *أهم أحكام وفتاوى الزكاة*; printed 45 / PDF 46 (2022 filename); https://webapps.zakathouse.org.kw/pdf/ahamm2022.pdf#page=46; PRIMARY_VERIFIED.
- **K2H** — Research paper hosted by Kuwait Zakat House; author not established, *Second contemporary Zakat symposium proceedings*; PDF p197; https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=197; SECONDARY_VERIFIED. Research paper, not verified adopted institutional resolution.
- **K2M** — Research paper hosted by Kuwait Zakat House; author not established; cites al-Baji, المنتقى 2/117, *Second contemporary Zakat symposium proceedings*; PDF p199; https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=199; SECONDARY_VERIFIED. Research paper, not verified adopted institutional resolution.
- **K7** — Research paper hosted by Kuwait Zakat House; author not established; cites Ibn Qudama, المغني 3/46–47; al-Dasuqi 1/466,474, *Seventh contemporary Zakat symposium proceedings*; printed 117 / PDF 118; https://www.zakathouse.org.kw/pdfencyclopedia/nadwa7.pdf#page=118; SECONDARY_VERIFIED. Research paper, not institutional resolution.
- **MOJ** — Hamid b. Madah al-Jad'ani, مجلة العدل no. 67, *التعجيل في إخراج الزكاة: دراسة فقهية*; 67 abstract; https://adlm.moj.gov.sa/attach/1400.pdf; SECONDARY_VERIFIED. Peer-reviewed research summary of school positions.
- **MWL1** — MWL Islamic Fiqh Council, *قرار العملة الورقية*; 5th session (1402 AH), Resolution 6, item 3; https://shamela.ws/book/968/1830; SECONDARY_VERIFIED. Also at shamela.ws/book/1611/62; IslamQA 442349 cites it as resolution 6 p101.
- **NZ-I** — National Zakat Foundation, *What is Nisab?*; approved 2023-08-07; https://nzf.org.uk/knowledge/what-is-nisab/; PRIMARY_VERIFIED. Official page passage retrieved in this pass.
- **NZ-J** — National Zakat Foundation, *Zakat on Gold and Silver*; undated; https://nzf.org.uk/knowledge/zakat-on-gold-silver-jewellery/; PRIMARY_VERIFIED. Official page passage retrieved in this pass.
- **NZ-N** — National Zakat Foundation, *Today’s Nisab rates*; undated; https://nzf.org.uk/knowledge/todays-nisab-rates/; PRIMARY_VERIFIED. Official page passage retrieved in this pass.
- **NZ-S** — National Zakat Foundation, *Can a solar year be used for Zakat calculation?*; undated; https://nzf.org.uk/knowledge/can-a-solar-year-be-used-for-zakat-calculation/; PRIMARY_VERIFIED. Reused original-page verification reported in v0.7; not independently reopened in this pass.
- **NZC** — NZF, *Zakat on cryptocurrencies*; Approved 2023-08-13; https://nzf.org.uk/knowledge/zakat-on-cryptocurrencies/; SECONDARY_VERIFIED. Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B.
- **NZD** — NZF; approved Mufti Amjad, *Debts and liabilities in the context of paying Zakat*; 2023-08-09; https://nzf.org.uk/knowledge/payment-of-zakat-deductible-liabilities/; PRIMARY_VERIFIED. Official text retrieved in search result.
- **NZD2** — NZF, *Which debts can be deducted from my Zakat calculation?*; Date not established; https://nzf.org.uk/knowledge/which-debts-can-be-deducted-from-my-zakat-calculation/; PRIMARY_VERIFIED. Official text retrieved in search result.
- **NZP** — NZF, *Pensions*; Approved 2023-08-08; https://nzf.org.uk/knowledge/pensions/; SECONDARY_VERIFIED. Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B.
- **NZS** — NZF, *Zakat on shares*; Approved 2023-08-08; https://nzf.org.uk/knowledge/zakat-on-shares/; SECONDARY_VERIFIED. Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B.
- **PS02** — Muhammad Ahmad Hussein / Palestinian Dar al-Ifta, *تقدير نصاب زكاة النقود*; Fatwa 886; Council 1/225, 2025-02-20; https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=%D8%AA%D9%82%D8%AF%D9%8A%D8%B1+%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%86%D9%82%D9%88%D8%AF; PRIMARY_VERIFIED. Reused original-page verification reported in v0.7; not independently reopened in this pass.
- **PS03** — Palestinian Higher Fatwa Council, *مقادير صدقة الفطر وفدية الصوم ونصاب زكاة المال 1447/2026*; 2026-02-23; https://www.darifta.ps/news/shownew.php?title=%EF%BB%BF%D9%85%D9%82%D8%A7%D8%AF%D9%8A%D8%B1+%D8%B5%D8%AF%D9%82%D8%A9+%D8%A7%D9%84%D9%81%D8%B7%D8%B1%D8%8C+%D9%88%D9%81%D8%AF%D9%8A%D8%A9+%D8%A7%D9%84%D8%B5%D9%88%D9%85%D8%8C+%D9%88%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%85%D8%A7%D9%84+%D9%84%D9%87%D8%B0%D8%A7+%D8%A7%D9%84%D8%B9%D8%A7%D9%85+1447%D9%87%D9%80%2F2026%D9%85; PRIMARY_VERIFIED. Reused original-page verification reported in v0.7; not independently reopened in this pass.
- **PS05** — Palestinian Dar al-Ifta; Muhammad Ahmad Hussein, *حكم زكاة المال المختلط*; Fatwa 891; Council 2/95, 2012-02-23; https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=حكم+زكاة+المال+المختلط; SECONDARY_VERIFIED. Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B.
- **PS06** — Palestinian Dar al-Ifta, *زكاة الأرض المعدة للتجارة*; Fatwa 887; Council 2/163, 2018-05-10; https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=زكاة+الأرض+المعدة+للتجارة; SECONDARY_VERIFIED. Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B.
- **PS11** — Palestinian Higher Fatwa Council, *Council decision on shares*; 1/133, 2015-10-22, pp 1–2 (Part A); 1/133, 2015-10-22, sections 4–5 (Part B); https://www.darifta.ps/majles/show.php?id=240#page=2; PRIMARY_VERIFIED. Reused original-page verification reported in v0.7; not independently reopened in this pass.
- **PS13** — Palestinian Dar al-Ifta, *فتاوى دار الإفتاء الفلسطينية*; 6 65 (Part A); 65–67 (2022) (Part B); https://darifta.ps/press/fatawa6/fatawa6.pdf#page=65; PRIMARY_VERIFIED. Reused original-page verification reported in v0.7; not independently reopened in this pass.
- **PSCR** — Palestinian Higher Fatwa Council, *Virtual currency ruling (2017), reported text*; Original number/date not established; Jordan Iftaa Research 231 cited by v0.7; https://bnews.ps/ar/node/17799; SECONDARY_VERIFIED. Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B.

## Machine-readable JSON

```json
{
  "version": "merged-rev2",
  "date": "2026-12-04",
  "default_policy": "ps_local_v1",
  "rules": [
    {
      "id": "N1",
      "topic": "Metal benchmark for cash nisab",
      "positions": {
        "hanafi": {
          "value": "No classical text on fiat; analogy to monetary metals and favorable trade valuation.",
          "source_ids": [
            "D-M",
            "D-T"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Exact modern school-specific benchmark not established.",
          "quote": ""
        },
        "maliki": {
          "value": "No classical text on fiat; analogy to monetary metals.",
          "source_ids": [
            "D-M",
            "D-T"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Exact modern school-specific benchmark not established.",
          "quote": ""
        },
        "shafii": {
          "value": "No classical text on fiat; separate metallic thresholds inform analogy.",
          "source_ids": [
            "D-M",
            "D-T"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Exact modern school-specific benchmark not established.",
          "quote": ""
        },
        "hanbali": {
          "value": "No classical text on fiat; analogy to monetary metals and favorable trade valuation.",
          "source_ids": [
            "D-M",
            "D-T"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Exact modern school-specific benchmark not established.",
          "quote": ""
        },
        "iifa": {
          "value": "Fiat has monetary status; benchmark metal not specified in resolution 21.",
          "source_ids": [
            "I21"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "No gold-only or lower-of-two conclusion follows.",
          "quote": "نقود اعتبارية فيها صفة الثمنية كاملة"
        },
        "mwl": {
          "value": "Paper money is zakatable once its value reaches the lower of the gold and silver nisabs, or completes nisab with other monetary assets and trade goods.",
          "source_ids": [
            "MWL1"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Benchmark = lower of the two thresholds.",
          "quote": "إذا بلغت قيمتها أدنى النصابين من ذهب أو فضة"
        },
        "aaoifi": {
          "value": "Gold nisab (85 g pure) or its equivalent in currency; gold nisab described as widely applied to trade goods.",
          "source_ids": [
            "AA2"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Standard does not explicitly choose gold over silver for cash; clause 3/2/2.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "Gold only, 85 g; official 2026 threshold JOD 7,000.",
          "source_ids": [
            "PS02",
            "PS03"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Official annual amount differs from live valuation.",
          "quote": ""
        },
        "nzf": {
          "value": "Gold-only holdings use gold; mixed wealth uses silver.",
          "source_ids": [
            "NZ-N"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Silver preferred for mixed assets; gold alternative acknowledged.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "N2",
      "topic": "Metal weights and metrological conversions",
      "positions": {
        "hanafi": {
          "value": "20 mithqal gold / 200 dirham silver",
          "source_ids": [
            "B1N",
            "B2N",
            "D-N",
            "D-G"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Modern grams are conversions, not direct classical units; school-specific metrology not established.",
          "quote": "لا أعلم اختلافًا في أنْ ليس في الذَّهَب صدقة حتى تبلُغَ عشرينَ"
        },
        "maliki": {
          "value": "20 mithqal gold / 200 dirham silver",
          "source_ids": [
            "B1N",
            "B2N",
            "D-N",
            "D-G"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Modern grams are conversions, not direct classical units; school-specific metrology not established.",
          "quote": "لا أعلم اختلافًا في أنْ ليس في الذَّهَب صدقة حتى تبلُغَ عشرينَ"
        },
        "shafii": {
          "value": "20 mithqal gold / 200 dirham silver",
          "source_ids": [
            "B1N",
            "B2N",
            "D-N",
            "D-G"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Modern grams are conversions, not direct classical units; school-specific metrology not established.",
          "quote": "لا أعلم اختلافًا في أنْ ليس في الذَّهَب صدقة حتى تبلُغَ عشرينَ"
        },
        "hanbali": {
          "value": "20 mithqal gold / 200 dirham silver",
          "source_ids": [
            "B1N",
            "B2N",
            "D-N",
            "D-G"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Modern grams are conversions, not direct classical units; school-specific metrology not established.",
          "quote": "لا أعلم اختلافًا في أنْ ليس في الذَّهَب صدقة حتى تبلُغَ عشرينَ"
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "Lower of the two nisabs (weights not stated in the retrieved item).",
          "source_ids": [
            "MWL1"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "See N1.",
          "quote": ""
        },
        "aaoifi": {
          "value": "85 g pure gold; 595 g pure silver.",
          "source_ids": [
            "AA2"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Clause 3/2/2.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "85 g gold; silver conversion not established for this authority.",
          "source_ids": [
            "PS02",
            "PS03"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Cash threshold only.",
          "quote": ""
        },
        "nzf": {
          "value": "87.48 g gold; 612.36 g silver.",
          "source_ids": [
            "NZ-N"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Equivalent to 4.374 g/mithqal and 3.0618 g/dirham by arithmetic.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "N3",
      "topic": "Purity and karat",
      "positions": {
        "hanafi": {
          "value": "Predominant silver in minted coins treated as silver; predominant alloy treated differently.",
          "source_ids": [
            "B2P",
            "D-P"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Classical coin rules must not automatically be generalized to modern jewellery.",
          "quote": ""
        },
        "maliki": {
          "value": "Debased circulating coins treated as full coins if equally current; otherwise fine content.",
          "source_ids": [
            "B2P",
            "D-P"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Classical coin rules must not automatically be generalized to modern jewellery.",
          "quote": ""
        },
        "shafii": {
          "value": "Fine metal must reach nisab.",
          "source_ids": [
            "B2P",
            "D-P"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Classical coin rules must not automatically be generalized to modern jewellery.",
          "quote": "لا تجب الزكاة في المغشوش من النقدين حتى يبلغ خالصه نصابا"
        },
        "hanbali": {
          "value": "Fine metal must reach nisab.",
          "source_ids": [
            "B2P",
            "D-P"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Classical coin rules must not automatically be generalized to modern jewellery.",
          "quote": "لا تجب الزكاة في المغشوش من النقدين حتى يبلغ خالصه نصابا"
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "Gold and silver in any form assessed on net (pure) weight or cash value.",
          "source_ids": [
            "AA2"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Clause 5/1/2.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "24K gold reference for monetary threshold.",
          "source_ids": [
            "PS03"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Does not establish every alloy rule.",
          "quote": ""
        },
        "nzf": {
          "value": "Metal content liable; below 12 karat generally excluded, precautionary inclusion advised.",
          "source_ids": [
            "NZ-J"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Use actual karat-specific valuation; avoid double purity discount.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "N4",
      "topic": "Combining gold, silver, cash and trade goods",
      "positions": {
        "hanafi": {
          "value": "Combine metals; value method attributed to Hanafi school; internal alternatives require confirmation.",
          "source_ids": [
            "B2M",
            "B1N",
            "D-M"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Combining is verified for these three; the method (by value vs by parts) and the fiat allocation still need review.",
          "quote": "ويضم أحدهما إلى الآخر عند الجمهور من الحنفية والمالكية والحنابلة"
        },
        "maliki": {
          "value": "Combine metals; proportional method needs original confirmation.",
          "source_ids": [
            "B2M",
            "B1N",
            "D-M"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Combining is verified for these three; the method (by value vs by parts) and the fiat allocation still need review.",
          "quote": "ويضم أحدهما إلى الآخر عند الجمهور من الحنفية والمالكية والحنابلة"
        },
        "shafii": {
          "value": "Gold and silver are never combined for nisab.",
          "source_ids": [
            "B2M",
            "B1N"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Trade goods valued against either metal is a separate question.",
          "quote": "لا يضم الذهب إلى الفضة ولا هي إليه في إتمام النصاب بلا خلاف"
        },
        "hanbali": {
          "value": "Combine metals in standard account; alternative narration does not combine.",
          "source_ids": [
            "B2M",
            "B1N",
            "D-M"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Combining is verified for these three; the method (by value vs by parts) and the fiat allocation still need review.",
          "quote": "ويضم أحدهما إلى الآخر عند الجمهور من الحنفية والمالكية والحنابلة"
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "Paper money combines with other monetary assets and trade goods to complete nisab.",
          "source_ids": [
            "MWL1"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Same resolution item as N1.",
          "quote": "أو كانت تكمل النصاب مع غيرها من الأثمان والعروض المعدة للتجارة"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "nzf": {
          "value": "Hanafi-oriented value aggregation for mixed holdings.",
          "source_ids": [
            "NZ-J",
            "NZ-N"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Silver benchmark for mixed assets.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "H1",
      "topic": "Beginning of hawl",
      "positions": {
        "hanafi": {
          "value": "At qualifying nisab ownership.",
          "source_ids": [
            "B1H",
            "B2H",
            "D-H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Financial wealth; not crops or other non-hawl categories.",
          "quote": ""
        },
        "maliki": {
          "value": "At qualifying nisab ownership; trade exception.",
          "source_ids": [
            "B1H",
            "B2H",
            "D-H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Financial wealth; not crops or other non-hawl categories.",
          "quote": ""
        },
        "shafii": {
          "value": "At qualifying nisab ownership; trade exception.",
          "source_ids": [
            "B1H",
            "B2H",
            "D-H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Financial wealth; not crops or other non-hawl categories.",
          "quote": ""
        },
        "hanbali": {
          "value": "At qualifying nisab ownership.",
          "source_ids": [
            "B1H",
            "B2H",
            "D-H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Financial wealth; not crops or other non-hawl categories.",
          "quote": ""
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "nzf": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "H2",
      "topic": "Nisab continuity, dips and depletion",
      "positions": {
        "hanafi": {
          "value": "Opening and closing nisab; interim dip tolerated unless wealth entirely disappears.",
          "source_ids": [
            "B2H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Total depletion of qualifying wealth interrupts the monetary hawl; evasion and exchange exceptions require separate review.",
          "quote": ""
        },
        "maliki": {
          "value": "Continuous for money; trade goods generally end-of-year test.",
          "source_ids": [
            "B2H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Total depletion of qualifying wealth interrupts the monetary hawl; evasion and exchange exceptions require separate review.",
          "quote": ""
        },
        "shafii": {
          "value": "Continuous for money; trade goods end-of-year test.",
          "source_ids": [
            "B2H",
            "IQ1"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Total depletion of qualifying wealth interrupts the monetary hawl; evasion and exchange exceptions require separate review.",
          "quote": "ثم نقصت ولو نقصاناً يسيراً ثم تمت بعد ساعة انقطع الحول الأول"
        },
        "hanbali": {
          "value": "Continuous for money and trade goods.",
          "source_ids": [
            "B2H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Total depletion of qualifying wealth interrupts the monetary hawl; evasion and exchange exceptions require separate review.",
          "quote": ""
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "nzf": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "H3",
      "topic": "Independent mid-year acquisitions",
      "positions": {
        "hanafi": {
          "value": "Same-genus acquisitions join existing hawl.",
          "source_ids": [
            "DH-K",
            "B2H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Same-genus wealth may complete nisab; detailed sub-nisab lot rules require review. Salary/bonus application follows independent acquisition principle.",
          "quote": ""
        },
        "maliki": {
          "value": "Independent acquisition starts own hawl.",
          "source_ids": [
            "DH-M",
            "B2H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Same-genus wealth may complete nisab; detailed sub-nisab lot rules require review. Salary/bonus application follows independent acquisition principle.",
          "quote": ""
        },
        "shafii": {
          "value": "Independent acquisition starts own hawl.",
          "source_ids": [
            "DH-S",
            "B2H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Same-genus wealth may complete nisab; detailed sub-nisab lot rules require review. Salary/bonus application follows independent acquisition principle.",
          "quote": ""
        },
        "hanbali": {
          "value": "Independent acquisition starts own hawl.",
          "source_ids": [
            "DH-B",
            "B2H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Same-genus wealth may complete nisab; detailed sub-nisab lot rules require review. Salary/bonus application follows independent acquisition principle.",
          "quote": ""
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "nzf": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "H4",
      "topic": "Growth, trade profit, bank profit, dividends and rent",
      "positions": {
        "hanafi": {
          "value": "Trade profit follows principal hawl; no classical text on modern bank products or shares; inferred from growth principle.",
          "source_ids": [
            "DH-K",
            "B2P",
            "B2R"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Rent on excluded principal is not automatically trade profit; independent income follows H3; advance rent differs by school.",
          "quote": ""
        },
        "maliki": {
          "value": "Trade profit follows principal hawl; no classical text on modern bank products or shares; inferred from growth principle.",
          "source_ids": [
            "DH-M",
            "B2P",
            "B2R"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Rent on excluded principal is not automatically trade profit; independent income follows H3; advance rent differs by school.",
          "quote": ""
        },
        "shafii": {
          "value": "Trade profit follows principal hawl; no classical text on modern bank products or shares; inferred from growth principle.",
          "source_ids": [
            "DH-S",
            "B2P",
            "B2R"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Rent on excluded principal is not automatically trade profit; independent income follows H3; advance rent differs by school.",
          "quote": ""
        },
        "hanbali": {
          "value": "Trade profit follows principal hawl; no classical text on modern bank products or shares; inferred from growth principle.",
          "source_ids": [
            "DH-B",
            "B2P",
            "B2R"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Rent on excluded principal is not automatically trade profit; independent income follows H3; advance rent differs by school.",
          "quote": ""
        },
        "iifa": {
          "value": "Rental income and income-share distributions have specific treatment; underlying-assets approach in later shares resolution.",
          "source_ids": [
            "I2",
            "I28",
            "I121"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Do not equate all dividends with trade profit.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "Trading shares follow existing hawl; fixed-asset income shares treated through dividends.",
          "source_ids": [
            "PS11"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Bank profit and rent timing not fully established here.",
          "quote": ""
        },
        "nzf": {
          "value": "Resale investment value and retained cash included at anniversary.",
          "source_ids": [
            "NZ-I"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Not a universal rule for all investment income.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "H5",
      "topic": "Advance payment and pooled annual date",
      "positions": {
        "hanafi": {
          "value": "Advance after nisab permitted; broader multi-year allowance requires precise limit confirmation.",
          "source_ids": [
            "B2A",
            "D-A"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Pooled payment is not universally permissible under all schools; trade exception in B2 p17.",
          "quote": ""
        },
        "maliki": {
          "value": "Relied-upon: advance payment before the hawl is complete is not allowed; a narration from Malik permits it.",
          "source_ids": [
            "MOJ",
            "B2A"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Short pre-due window still unconfirmed. Hence a pooled date justified as advance payment does not hold under the Maliki school.",
          "quote": ""
        },
        "shafii": {
          "value": "One year in sounder position; not two; conditions on payer, wealth and recipient.",
          "source_ids": [
            "B2A",
            "D-A"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Pooled payment is not universally permissible under all schools; trade exception in B2 p17.",
          "quote": ""
        },
        "hanbali": {
          "value": "Advance after nisab permitted; exact two-year limit not independently verified.",
          "source_ids": [
            "B2A",
            "D-A"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "Pooled payment is not universally permissible under all schools; trade exception in B2 p17.",
          "quote": ""
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "nzf": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "H6",
      "topic": "Lunar versus Gregorian year",
      "positions": {
        "hanafi": {
          "value": "Lunar year; no classical text on 2.577% solar adjustment.",
          "source_ids": [
            "B1H",
            "D-H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Financial wealth at 2.5% per lunar year.",
          "quote": ""
        },
        "maliki": {
          "value": "Lunar year; no classical text on 2.577% solar adjustment.",
          "source_ids": [
            "B1H",
            "D-H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Financial wealth at 2.5% per lunar year.",
          "quote": ""
        },
        "shafii": {
          "value": "Lunar year; no classical text on 2.577% solar adjustment.",
          "source_ids": [
            "B1H",
            "D-H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Financial wealth at 2.5% per lunar year.",
          "quote": ""
        },
        "hanbali": {
          "value": "Lunar year; no classical text on 2.577% solar adjustment.",
          "source_ids": [
            "B1H",
            "D-H"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Financial wealth at 2.5% per lunar year.",
          "quote": ""
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "Lunar year (354 days); if a solar year is used the rate is 2.577% (2.5775% in a leap year).",
          "source_ids": [
            "AA2"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Clause 3/2/4 and footnote 2.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "Lunar months specified in annual announcement.",
          "source_ids": [
            "PS03"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "No solar alternative verified.",
          "quote": ""
        },
        "nzf": {
          "value": "Lunar recommended; solar alternative 2.577% attributed to AAOIFI.",
          "source_ids": [
            "NZ-S"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "AAOIFI clause now confirmed via a transcription of the standard (see AAOIFI row).",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "J1",
      "topic": "Customary permissible personal jewellery",
      "positions": {
        "hanafi": {
          "value": "Gold and silver jewellery included even if worn.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-J"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Nisab and hawl apply. Note: the Mabsut 2/176 pointer was not re-seen in this review; Tabyin and Fath al-Qadir were.",
          "quote": ""
        },
        "maliki": {
          "value": "Permissible customary use exempt.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-J"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Nisab and hawl apply where liable.",
          "quote": ""
        },
        "shafii": {
          "value": "Permissible customary use exempt.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-J"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Nisab and hawl apply where liable.",
          "quote": ""
        },
        "hanbali": {
          "value": "Permissible customary use exempt; alternative narration includes.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-J"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Nisab and hawl apply where liable.",
          "quote": ""
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "Customary jewellery exempt.",
          "source_ids": [
            "PS13"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Beyond custom differs.",
          "quote": ""
        },
        "nzf": {
          "value": "Personal gold and silver jewellery generally included; acknowledges disagreement.",
          "source_ids": [
            "NZ-J"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Other metals not included merely for being valuable.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "J2",
      "topic": "Excessive, savings, rental or expense-sale jewellery",
      "positions": {
        "hanafi": {
          "value": "Gold/silver included regardless of these purposes.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-C"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "B1 p13 reports rental and expense-sale inclusion; exact school qualifications not fully verified.",
          "quote": ""
        },
        "maliki": {
          "value": "Savings/trade not covered by use exemption; rental and excess details unresolved.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-C"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "B1 p13 reports rental and expense-sale inclusion; exact school qualifications not fully verified.",
          "quote": ""
        },
        "shafii": {
          "value": "Hoarded jewellery liable; rental and excess details unresolved.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-C"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "B1 p13 reports rental and expense-sale inclusion; exact school qualifications not fully verified.",
          "quote": ""
        },
        "hanbali": {
          "value": "Savings/trade not covered by use exemption; rental and excess details unresolved.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-C"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "B1 p13 reports rental and expense-sale inclusion; exact school qualifications not fully verified.",
          "quote": ""
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "palestine": {
          "value": "Beyond customary amount liable; savings/trade gold liable.",
          "source_ids": [
            "PS13"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Rental and expense-sale treatment not independently established.",
          "quote": ""
        },
        "nzf": {
          "value": "Investment gold and silver included.",
          "source_ids": [
            "NZ-J"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "Rental-specific rule not found.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "J3",
      "topic": "Forbidden items, white gold, gemstones and gold funds",
      "positions": {
        "hanafi": {
          "value": "Forbidden gold/silver liable; no classical text on ETFs; inferred from metal ownership and trade principles.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-F",
            "D-G2"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "White gold follows actual gold content; gemstones excluded unless trade (B2 p78); fund-specific rulings unresolved.",
          "quote": "أجمعوا أن لا زكاة في الحلي إذا كان جوهرا أو ياقوتا"
        },
        "maliki": {
          "value": "Forbidden gold/silver liable; no classical text on ETFs; inferred from metal ownership and trade principles.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-F",
            "D-G2"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "White gold follows actual gold content; gemstones excluded unless trade (B2 p78); fund-specific rulings unresolved.",
          "quote": "أجمعوا أن لا زكاة في الحلي إذا كان جوهرا أو ياقوتا"
        },
        "shafii": {
          "value": "Forbidden gold/silver liable; no classical text on ETFs; inferred from metal ownership and trade principles.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-F",
            "D-G2"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "White gold follows actual gold content; gemstones excluded unless trade (B2 p78); fund-specific rulings unresolved.",
          "quote": "أجمعوا أن لا زكاة في الحلي إذا كان جوهرا أو ياقوتا"
        },
        "hanbali": {
          "value": "Forbidden gold/silver liable; no classical text on ETFs; inferred from metal ownership and trade principles.",
          "source_ids": [
            "B1J",
            "B2J",
            "D-F",
            "D-G2"
          ],
          "status": "REQUIRES_EXPERT_REVIEW",
          "conditions": "White gold follows actual gold content; gemstones excluded unless trade (B2 p78); fund-specific rulings unresolved.",
          "quote": "أجمعوا أن لا زكاة في الحلي إذا كان جوهرا أو ياقوتا"
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "kuwait_zakat_house": {
          "value": "White gold follows yellow gold rules.",
          "source_ids": [
            "D-W"
          ],
          "status": "SECONDARY_VERIFIED",
          "conditions": "Board ruling reported by Dorar; official original not obtained.",
          "quote": ""
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND",
          "conditions": "No sufficiently specific evidence retrieved.",
          "quote": ""
        },
        "nzf": {
          "value": "Gold/silver ornaments and bullion liable; mixed metals assessed by content.",
          "source_ids": [
            "NZ-J"
          ],
          "status": "PRIMARY_VERIFIED",
          "conditions": "ETF allocation and unallocated claims not established.",
          "quote": ""
        }
      },
      "part": "A"
    },
    {
      "id": "D1",
      "topic": "Debt as a bar to Zakat",
      "positions": {
        "hanafi": {
          "value": "Deduct qualifying human-claim debts, including deferred debts.",
          "source_ids": [
            "B2D",
            "K2H"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "maliki": {
          "value": "Debt affects hidden monetary wealth, not generally apparent livestock/crops.",
          "source_ids": [
            "B1D",
            "B2D",
            "K2M"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "shafii": {
          "value": "Relied-upon (أظهر الأقوال): debt does not prevent Zakat, whether due or deferred, human or divine.",
          "source_ids": [
            "B2D",
            "DS"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "hanbali": {
          "value": "Human-owed debt prevents Zakat outright (مطلقا); debt owed to God: two opinions.",
          "source_ids": [
            "B2D"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "Debts that financed current zakatable (trade) assets are deducted; debts that financed non-zakatable fixed assets are not.",
          "source_ids": [
            "AA2"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "Currently due eligible debt reduces wealth.",
          "source_ids": [
            "PS05"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "nzf": {
          "value": "Qualifying debt reduces base.",
          "source_ids": [
            "NZD"
          ],
          "status": "PRIMARY_VERIFIED"
        }
      },
      "part": "B"
    },
    {
      "id": "D2",
      "topic": "Debt deduction horizon and modern loans",
      "positions": {
        "hanafi": {
          "value": "Classical broad debt deduction; no classical text for modern loan products.",
          "source_ids": [
            "B2D"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "maliki": {
          "value": "Qualifying debt may include deferred dowry; no classical text for mortgage or credit card.",
          "source_ids": [
            "K2M",
            "B1D"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "shafii": {
          "value": "No deduction under relied-upon principle; modern loan types are applications, not classical texts.",
          "source_ids": [
            "DS"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "hanbali": {
          "value": "Classical broad debt deduction; no classical text for modern loan products.",
          "source_ids": [
            "B2D"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "Deduction depends on what the debt financed (zakatable vs fixed assets), not on the loan label; interest excluded.",
          "source_ids": [
            "AA2"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "Due only, not future instalments.",
          "source_ids": [
            "PS05"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "nzf": {
          "value": "Recallable personal loans may be fully deducted; contractual loans up to 12 lunar months principal.",
          "source_ids": [
            "NZD",
            "NZD2"
          ],
          "status": "PRIMARY_VERIFIED"
        }
      },
      "part": "B"
    },
    {
      "id": "D3",
      "topic": "Surplus assets, borrowing purpose and Hawl",
      "positions": {
        "hanafi": {
          "value": "Opening and closing monetary Nisab; qualifying debt can reduce base.",
          "source_ids": [
            "B2H",
            "B2D"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "maliki": {
          "value": "Surplus non-zakatable assets may cover debt before monetary deduction (reported in comparative paper only).",
          "source_ids": [
            "K2M"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "shafii": {
          "value": "Debt does not affect Nisab through deduction under relied-upon view.",
          "source_ids": [
            "DS",
            "B2H"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "hanbali": {
          "value": "Continuous monetary Nisab and debt deduction reported.",
          "source_ids": [
            "B2H",
            "B2D"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [
            "AA"
          ],
          "status": "NOT_FOUND"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "Essential needs and due debt relevant at assessment.",
          "source_ids": [
            "PS05",
            "B1D"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "nzf": {
          "value": "Debt deduction discouraged if repayment unaffected.",
          "source_ids": [
            "NZD"
          ],
          "status": "PRIMARY_VERIFIED"
        }
      },
      "part": "B"
    },
    {
      "id": "D4",
      "topic": "Unpaid prior Zakat as debt",
      "positions": {
        "hanafi": {
          "value": "Prior unpaid Zakat reduces subsequent base.",
          "source_ids": [
            "B2D",
            "K2H"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "maliki": {
          "value": "Prior Zakat listed among deductible debts in comparative proceedings.",
          "source_ids": [
            "K2M"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "shafii": {
          "value": "Debt owed to God, including Zakat, does not prevent Zakat (أظهر الأقوال).",
          "source_ids": [
            "B2D"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "hanbali": {
          "value": "Debt owed to God (incl. prior Zakat): two opinions within the school.",
          "source_ids": [
            "B2D"
          ],
          "status": "DISPUTED"
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [
            "AA"
          ],
          "status": "NOT_FOUND"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "nzf": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        }
      },
      "part": "B"
    },
    {
      "id": "R1",
      "topic": "Receivables and collection",
      "positions": {
        "hanafi": {
          "value": "Strong collectible loan/trade debt accrues annually; payment may await collection.",
          "source_ids": [
            "B2Rb",
            "DR"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "maliki": {
          "value": "One year on collection is reported for ordinary loan receivables.",
          "source_ids": [
            "B2Rb",
            "K7"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "shafii": {
          "value": "Collectible debt annually; inaccessible/deferred debt may be paid on recovery for prior years.",
          "source_ids": [
            "B2Rb",
            "B1R",
            "K7"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "hanbali": {
          "value": "Collectible debt accrues annually, payment can await recovery.",
          "source_ids": [
            "B2Rb",
            "K7"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "iifa": {
          "value": "Solvent willing debtor: annual Zakat; insolvent/delaying debtor: one Hawl after recovery.",
          "source_ids": [
            "I1"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "Receivables are zakatable after subtracting doubtful debts.",
          "source_ids": [
            "AA2"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "kuwait_zakat_house": {
          "value": "Collectible business receivables annual; written-off debt recovered later: one year on receipt.",
          "source_ids": [
            "K22",
            "K19"
          ],
          "status": "PRIMARY_VERIFIED"
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "nzf": {
          "value": "Strong debts expected to be repaid included.",
          "source_ids": [
            "NZD"
          ],
          "status": "PRIMARY_VERIFIED"
        }
      },
      "part": "B"
    },
    {
      "id": "R2",
      "topic": "Unpaid wages, deferred dowry, end-of-service benefits",
      "positions": {
        "hanafi": {
          "value": "Weak debt principle relevant to dowry and wages; modern severance has no classical text.",
          "source_ids": [
            "B2Mb",
            "B2Rb"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "maliki": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "shafii": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "hanbali": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "iifa": {
          "value": "End-of-service benefit not zakatable during service; add to assets once determined and made payable.",
          "source_ids": [
            "I143"
          ],
          "status": "PRIMARY_VERIFIED"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [
            "AA"
          ],
          "status": "NOT_FOUND"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "nzf": {
          "value": "Outstanding wages and dowry excluded from strong receivables.",
          "source_ids": [
            "NZD"
          ],
          "status": "PRIMARY_VERIFIED"
        }
      },
      "part": "B"
    },
    {
      "id": "S1",
      "topic": "Shares: trading, income, company payment and dividends",
      "positions": {
        "hanafi": {
          "value": "No classical text; inferred from trade intention and ownership of underlying wealth.",
          "source_ids": [
            "DT",
            "DU"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "maliki": {
          "value": "No classical text; inferred from trade intention and ownership of underlying wealth.",
          "source_ids": [
            "DT",
            "DU"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "shafii": {
          "value": "No classical text; inferred from trade intention and ownership of underlying wealth.",
          "source_ids": [
            "DT",
            "DU"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "hanbali": {
          "value": "No classical text; inferred from trade intention and ownership of underlying wealth.",
          "source_ids": [
            "DT",
            "DU"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "iifa": {
          "value": "Trading shares at market value; income shares look through to eligible company assets.",
          "source_ids": [
            "I28",
            "I121"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [
            "AA"
          ],
          "status": "NOT_FOUND"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "Trading shares at market value; fixed-asset income companies: profits-only preferred.",
          "source_ids": [
            "PS11"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "nzf": {
          "value": "Trading at market value; long-term holdings underlying eligible assets.",
          "source_ids": [
            "NZS"
          ],
          "status": "SECONDARY_VERIFIED"
        }
      },
      "part": "B"
    },
    {
      "id": "S2",
      "topic": "Funds, ETFs, REITs, sukuk, bonds and unlawful returns",
      "positions": {
        "hanafi": {
          "value": "No classical text; inferred from partnership, trade goods, receivables and ownership.",
          "source_ids": [
            "DT",
            "B2S"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "maliki": {
          "value": "No classical text; inferred from partnership, trade goods, receivables and ownership.",
          "source_ids": [
            "DT",
            "B2S"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "shafii": {
          "value": "No classical text; inferred from partnership, trade goods, receivables and ownership.",
          "source_ids": [
            "DT",
            "B2S"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "hanbali": {
          "value": "No classical text; inferred from partnership, trade goods, receivables and ownership.",
          "source_ids": [
            "DT",
            "B2S"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "iifa": {
          "value": "Investment-account balances and profits subject to conditions even when withdrawal restricted.",
          "source_ids": [
            "I143",
            "I121"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [
            "AA"
          ],
          "status": "NOT_FOUND"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "nzf": {
          "value": "Underlying-asset approach and pension fund proxies are relevant.",
          "source_ids": [
            "NZS",
            "NZP"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        }
      },
      "part": "B"
    },
    {
      "id": "T1",
      "topic": "Trade goods valuation and change of intention",
      "positions": {
        "hanafi": {
          "value": "Trade intention at acquisition is the standard position; switching to personal use removes trade status.",
          "source_ids": [
            "DT",
            "DV",
            "DI"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "maliki": {
          "value": "Trade intention at acquisition is the standard position; switching to personal use removes trade status.",
          "source_ids": [
            "DT",
            "DV",
            "DI"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "shafii": {
          "value": "Trade intention at acquisition is the standard position; switching to personal use removes trade status.",
          "source_ids": [
            "DT",
            "DV",
            "DI"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "hanbali": {
          "value": "Trade intention at acquisition is the standard position; switching to personal use removes trade status.",
          "source_ids": [
            "DT",
            "DV",
            "DI"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "iifa": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [
            "AA"
          ],
          "status": "NOT_FOUND"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "Resale land at annual market value; business inventory included, fixed equipment excluded.",
          "source_ids": [
            "PS06",
            "PS13"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "nzf": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        }
      },
      "part": "B"
    },
    {
      "id": "T2",
      "topic": "Rental assets and vehicles",
      "positions": {
        "hanafi": {
          "value": "Non-trade personal-use property excluded; resale goods treated as trade inventory.",
          "source_ids": [
            "DU",
            "DT",
            "B1T",
            "B2S"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "maliki": {
          "value": "Non-trade personal-use property excluded; resale goods treated as trade inventory.",
          "source_ids": [
            "DU",
            "DT",
            "B1T",
            "B2S"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "shafii": {
          "value": "Non-trade personal-use property excluded; resale goods treated as trade inventory.",
          "source_ids": [
            "DU",
            "DT",
            "B1T",
            "B2S"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "hanbali": {
          "value": "Non-trade personal-use property excluded; resale goods treated as trade inventory.",
          "source_ids": [
            "DU",
            "DT",
            "B1T",
            "B2S"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "iifa": {
          "value": "Leased real estate principal not zakatable; rent subject to Zakat.",
          "source_ids": [
            "I2"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [
            "AA"
          ],
          "status": "NOT_FOUND"
        },
        "kuwait_zakat_house": {
          "value": "Fixed income-producing assets excluded from base; proceeds classified by resulting asset type.",
          "source_ids": [
            "K22"
          ],
          "status": "PRIMARY_VERIFIED"
        },
        "palestine": {
          "value": "Rental principal and personal-use home/car excluded; retained rent and resale assets assessed.",
          "source_ids": [
            "PS13",
            "PS06"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "nzf": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        }
      },
      "part": "B"
    },
    {
      "id": "P1",
      "topic": "Pensions and locked retirement wealth",
      "positions": {
        "hanafi": {
          "value": "No classical text; inferred from full ownership and recoverable debt principles.",
          "source_ids": [
            "DR",
            "B1R"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "maliki": {
          "value": "No classical text; inferred from full ownership and recoverable debt principles.",
          "source_ids": [
            "DR",
            "B1R"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "shafii": {
          "value": "No classical text; inferred from full ownership and recoverable debt principles.",
          "source_ids": [
            "DR",
            "B1R"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "hanbali": {
          "value": "No classical text; inferred from full ownership and recoverable debt principles.",
          "source_ids": [
            "DR",
            "B1R"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "iifa": {
          "value": "Contingent pension/severance excluded during service; employee-controlled savings included.",
          "source_ids": [
            "I143"
          ],
          "status": "PRIMARY_VERIFIED"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [
            "AA"
          ],
          "status": "NOT_FOUND"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "nzf": {
          "value": "Defined benefit excluded; defined contribution assessed on underlying eligible assets.",
          "source_ids": [
            "NZP"
          ],
          "status": "SECONDARY_VERIFIED"
        }
      },
      "part": "B"
    },
    {
      "id": "C1",
      "topic": "Crypto permissibility versus Zakat",
      "positions": {
        "hanafi": {
          "value": "No classical text; inferred from monetary wealth, trade goods and full ownership.",
          "source_ids": [
            "DT",
            "DR"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "maliki": {
          "value": "No classical text; inferred from monetary wealth, trade goods and full ownership.",
          "source_ids": [
            "DT",
            "DR"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "shafii": {
          "value": "No classical text; inferred from monetary wealth, trade goods and full ownership.",
          "source_ids": [
            "DT",
            "DR"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "hanbali": {
          "value": "No classical text; inferred from monetary wealth, trade goods and full ownership.",
          "source_ids": [
            "DT",
            "DR"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "iifa": {
          "value": "2019 electronic-currency resolution is relevant to permissibility debate, not verified Zakat formula.",
          "source_ids": [
            "I237"
          ],
          "status": "REQUIRES_EXPERT_REVIEW"
        },
        "mwl": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "aaoifi": {
          "value": "not_found",
          "source_ids": [
            "AA"
          ],
          "status": "NOT_FOUND"
        },
        "kuwait_zakat_house": {
          "value": "not_found",
          "source_ids": [],
          "status": "NOT_FOUND"
        },
        "palestine": {
          "value": "2017 reported prohibition on dealing in virtual currencies as then described.",
          "source_ids": [
            "PSCR"
          ],
          "status": "SECONDARY_VERIFIED"
        },
        "nzf": {
          "value": "Coin-type and resale crypto valued at market value for Zakat.",
          "source_ids": [
            "NZC"
          ],
          "status": "SECONDARY_VERIFIED"
        }
      },
      "part": "B"
    }
  ],
  "sources": [
    {
      "id": "AA",
      "title": "SS 35 Zakah",
      "author": "AAOIFI",
      "volume": "",
      "page": "Issued 2008-11-28; clauses inaccessible",
      "url": "https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah",
      "accessed": "2026-12-04",
      "status": "NOT_FOUND",
      "note": "Landing page opened; substantive clauses require sign-in."
    },
    {
      "id": "AA2",
      "title": "Shari'ah Standard No. 35: Zakah",
      "author": "AAOIFI",
      "volume": "",
      "page": "cl. 3/2/2, 3/2/4 (+fn 2), 5/1/2, 6/2/1–6/2/4 (Part A); clauses 3/2/2, 3/2/4, 5/1/2, 6/2/1, 6/2/2, 6/2/4 (Part B)",
      "url": "https://islamicmarkets.com/publications/zakah-scope-of-standard",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Third-party transcription; official site requires sign-in."
    },
    {
      "id": "B1D",
      "title": "الأصول في مسائل الفقه – كتاب الزكاة",
      "author": "عبد الله بن محمد الجهني",
      "volume": "",
      "page": "62–63",
      "url": null,
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied book, page reference reused from v0.7; not an original classical text. PDF page = printed page"
    },
    {
      "id": "B1H",
      "title": "الأصول في مسائل الفقه – كتاب الزكاة",
      "author": "Abdullah bin Muhammad al-Juhani",
      "volume": "",
      "page": "4–7",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B1; printed = PDF page; reused v0.7 page register; secondary comparative account."
    },
    {
      "id": "B1J",
      "title": "الأصول في مسائل الفقه – كتاب الزكاة",
      "author": "Abdullah bin Muhammad al-Juhani",
      "volume": "",
      "page": "11, 13–14",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B1; printed = PDF page; reused v0.7 page register; secondary comparative account."
    },
    {
      "id": "B1N",
      "title": "الأصول في مسائل الفقه – كتاب الزكاة",
      "author": "Abdullah bin Muhammad al-Juhani",
      "volume": "",
      "page": "8–10",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B1; printed = PDF page; reused v0.7 page register; secondary comparative account."
    },
    {
      "id": "B1R",
      "title": "الأصول في مسائل الفقه – كتاب الزكاة",
      "author": "عبد الله بن محمد الجهني",
      "volume": "",
      "page": "61–62",
      "url": null,
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied book, page reference reused from v0.7; not an original classical text. PDF page = printed page"
    },
    {
      "id": "B1T",
      "title": "الأصول في مسائل الفقه – كتاب الزكاة",
      "author": "عبد الله بن محمد الجهني",
      "volume": "",
      "page": "15–17",
      "url": null,
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied book, page reference reused from v0.7; not an original classical text. PDF page = printed page"
    },
    {
      "id": "B2A",
      "title": "شرح كتاب الزكاة",
      "author": "Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023",
      "volume": "",
      "page": "17 Q3",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied."
    },
    {
      "id": "B2D",
      "title": "شرح كتاب الزكاة (1444/2023)",
      "author": "قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي",
      "volume": "",
      "page": "25–26 (PDF 28–29)",
      "url": null,
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Re-checked against the book in this pass: p25 Shafi'i (quoting مغني المحتاج 2/125), p26 Hanafi and Hanbali."
    },
    {
      "id": "B2H",
      "title": "شرح كتاب الزكاة",
      "author": "Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023",
      "volume": "",
      "page": "30–32 Q23–26 (Part A); 30–32 (Part B)",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied."
    },
    {
      "id": "B2J",
      "title": "شرح كتاب الزكاة",
      "author": "Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023",
      "volume": "",
      "page": "76–78",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied."
    },
    {
      "id": "B2M",
      "title": "شرح كتاب الزكاة",
      "author": "Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023",
      "volume": "",
      "page": "30–31 Q24",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied."
    },
    {
      "id": "B2Mb",
      "title": "شرح كتاب الزكاة (1444/2023)",
      "author": "قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي",
      "volume": "",
      "page": "35–39",
      "url": null,
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied book, page reference reused from v0.7; PDF page = printed page + 3."
    },
    {
      "id": "B2N",
      "title": "شرح كتاب الزكاة",
      "author": "Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023",
      "volume": "",
      "page": "21, 76",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied."
    },
    {
      "id": "B2P",
      "title": "شرح كتاب الزكاة",
      "author": "Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023",
      "volume": "",
      "page": "78 (PDF 81)",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied. Corrected: adulterated-metal question is on printed p78; p79 concerns bank deposits."
    },
    {
      "id": "B2R",
      "title": "شرح كتاب الزكاة",
      "author": "Syrian Higher Hajj Committee; Imad al-Jilalati (supervisor), 1444/2023",
      "volume": "",
      "page": "28 Q18",
      "url": "",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied B2; printed pages, PDF +3; secondary school attribution; no public URL supplied."
    },
    {
      "id": "B2Rb",
      "title": "شرح كتاب الزكاة (1444/2023)",
      "author": "قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي",
      "volume": "",
      "page": "24–25",
      "url": null,
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied book, page reference reused from v0.7; PDF page = printed page + 3."
    },
    {
      "id": "B2S",
      "title": "شرح كتاب الزكاة (1444/2023)",
      "author": "قسم التوجيه الديني، لجنة الحج العليا السورية؛ إشراف عماد الجليلاتي",
      "volume": "",
      "page": "92–95",
      "url": null,
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Supplied book, page reference reused from v0.7; PDF page = printed page + 3."
    },
    {
      "id": "D-A",
      "title": "حكم تعجيل الزكاة",
      "author": "Dorar; cites البغوي 6/32, المغني 2/471, المجموع 6/146, الذخيرة 3/137",
      "volume": "2",
      "page": "471",
      "url": "https://dorar.net/feqhia/2432",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-C",
      "title": "الحلي المتخذ للتجارة",
      "author": "Ibn Juzayy, القوانين الفقهية",
      "volume": "",
      "page": "69",
      "url": "https://dorar.net/feqhia/2138",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-F",
      "title": "الحلي المحرم",
      "author": "al-Nawawi, المجموع",
      "volume": "6",
      "page": "35",
      "url": "https://dorar.net/feqhia/2136",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-G",
      "title": "نصاب زكاة الذهب",
      "author": "Dorar; cites al-Shafi'i الأم 2/43, Abu Ubayd الأموال p501",
      "volume": "",
      "page": "",
      "url": "https://dorar.net/feqhia/2149",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "States consensus on 20 mithqal citing these authors."
    },
    {
      "id": "D-G2",
      "title": "زكاة المواد الثمينة كالجواهر",
      "author": "Dorar; cites ابن عبد البر الاستذكار 3/153; المغني 3/44",
      "volume": "",
      "page": "",
      "url": "https://dorar.net/feqhia/2146",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-H",
      "title": "مضي الحول",
      "author": "Dorar editorial team",
      "volume": "",
      "page": "",
      "url": "https://dorar.net/feqhia/2113",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-J",
      "title": "زكاة الحلي المعد للاستعمال",
      "author": "al-Sarakhsi, المبسوط",
      "volume": "2",
      "page": "176",
      "url": "https://dorar.net/feqhia/2134",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-M",
      "title": "ضم أحد النقدين إلى الآخر في تكميل النصاب",
      "author": "Dorar; cites المبسوط 2/177, فتح القدير 2/221, بداية المجتهد 1/257, التاج والإكليل 2/290, الإنصاف 3/97, كشاف القناع 2/233",
      "volume": "",
      "page": "",
      "url": "https://dorar.net/feqhia/2155",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-N",
      "title": "حساب نصاب الذهب والفضة بالمقاييس الحديثة",
      "author": "Ibn Uthaymin, مجموع فتاوى ورسائل",
      "volume": "18",
      "page": "138",
      "url": "https://dorar.net/feqhia/2153",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-P",
      "title": "زكاة الذهب أو الفضة مخلوطا بغيره",
      "author": "Dorar; cites Ibn al-Mundhir via الإقناع 2/628; Ibn Hazm مراتب الإجماع p35",
      "volume": "",
      "page": "",
      "url": "https://dorar.net/feqhia/2144",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-T",
      "title": "بلوغ النصاب",
      "author": "Ibn Qudama, المغني",
      "volume": "3",
      "page": "36",
      "url": "https://dorar.net/feqhia/2178",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "D-W",
      "title": "زكاة الذهب الأبيض",
      "author": "Kuwait Zakat House Sharia board, أحكام وفتاوى الزكاة والصدقات والنذور والكفارات",
      "volume": "",
      "page": "29",
      "url": "https://dorar.net/feqhia/2140",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DH-B",
      "title": "مضي الحول",
      "author": "Ibn Qudama, المغني",
      "volume": "2",
      "page": "468",
      "url": "https://dorar.net/feqhia/2113",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DH-K",
      "title": "مضي الحول",
      "author": "al-Kasani, بدائع الصنائع",
      "volume": "2",
      "page": "13",
      "url": "https://dorar.net/feqhia/2113",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DH-M",
      "title": "مضي الحول",
      "author": "al-Dasuqi, حاشية الدسوقي",
      "volume": "1",
      "page": "432",
      "url": "https://dorar.net/feqhia/2113",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DH-S",
      "title": "مضي الحول",
      "author": "al-Nawawi, المجموع",
      "volume": "5",
      "page": "367, 370",
      "url": "https://dorar.net/feqhia/2113",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DI",
      "title": "الموسوعة الفقهية: ما يقوم من موجودات التاجر",
      "author": "Dorar",
      "volume": "",
      "page": "inventory section",
      "url": "https://dorar.net/feqhia/2186",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DR",
      "title": "الموسوعة الفقهية: الملك التام",
      "author": "Dorar; cites Ibn Nujaym, البحر الرائق 2/223; al-Baji, المنتقى 2/114; Ulayش, منح الجليل 2/61",
      "volume": "",
      "page": "receivables section",
      "url": "https://dorar.net/feqhia/2111",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DS",
      "title": "الموسوعة الفقهية: بلوغ النصاب",
      "author": "Dorar; cites al-Nawawi, المجموع 5/344; al-Mawardi, الحاوي 3/309; al-Buhuti, كشاف القناع 2/178",
      "volume": "",
      "page": "section 5",
      "url": "https://dorar.net/feqhia/2115",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DT",
      "title": "الموسوعة الفقهية: نية التجارة عند التملك",
      "author": "Dorar; cites al-Babarti, العناية 2/218; al-Mawwaq, التاج والإكليل 2/318; al-Nawawi, المجموع 6/48; al-Buhuti, كشاف القناع 2/240–241",
      "volume": "",
      "page": "intention section",
      "url": "https://dorar.net/feqhia/2174",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DU",
      "title": "الموسوعة الفقهية: العروض غير المعدة للتجارة",
      "author": "Dorar; cites al-Nawawi, شرح صحيح مسلم 7/55",
      "volume": "",
      "page": "non-trade assets section",
      "url": "https://dorar.net/feqhia/2169",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "DV",
      "title": "الموسوعة الفقهية: السعر الذي تقوم عليه عروض التجارة",
      "author": "Dorar; cites Kuwaiti Fiqh Encyclopedia 23/275; Ibn Baz 14/251",
      "volume": "",
      "page": "valuation section",
      "url": "https://dorar.net/feqhia/2194",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "I1",
      "title": "Zakat on debts",
      "author": "IIFA",
      "volume": "",
      "page": "1 (1/2), 1985-12-28",
      "url": "https://iifa-aifi.org/en/32192.html",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B."
    },
    {
      "id": "I121",
      "title": "Resolution on shares",
      "author": "IIFA",
      "volume": "",
      "page": "121 (3/13), 2001-12-27",
      "url": "https://iifa-aifi.org/en/2093.html",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Reused original-page verification reported in v0.7; not independently reopened in this pass."
    },
    {
      "id": "I143",
      "title": "زكاة الحسابات المقيدة وشركات التأمين الإسلامية والتأمينات النقدية ومكافآت نهاية الخدمة",
      "author": "IIFA",
      "volume": "",
      "page": "143 (1/16), 2005-04-14, clauses I, II, VI",
      "url": "https://iifa-aifi.org/ar/2171.html",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": ""
    },
    {
      "id": "I2",
      "title": "Resolution on leased real estate",
      "author": "IIFA",
      "volume": "",
      "page": "2 (2/2), 1985-12-28",
      "url": "https://iifa-aifi.org/en/32196.html",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Reused original-page verification reported in v0.7; not independently reopened in this pass."
    },
    {
      "id": "I21",
      "title": "أحكام النقود الورقية وتغير قيمة العملة",
      "author": "IIFA",
      "volume": "",
      "page": "21 (3/9), 1986-10-16",
      "url": "https://iifa-aifi.org/ar/1679.html",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Official original passage retrieved in this pass."
    },
    {
      "id": "I237",
      "title": "Electronic currencies",
      "author": "IIFA",
      "volume": "",
      "page": "237 (8/24), November 2019; compilation p640",
      "url": "https://iifa-aifi.org/wp-content/uploads/2024/12/IIFA-Resolutions-2024.pdf#page=640",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B."
    },
    {
      "id": "I28",
      "title": "Resolution on shares",
      "author": "IIFA",
      "volume": "",
      "page": "28 (3/4), 1988 (exact date not established here) (Part A); 28 (3/4), 1988-02-11 (Part B)",
      "url": "https://iifa-aifi.org/en/33247.html",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Reused original-page verification reported in v0.7; not independently reopened in this pass."
    },
    {
      "id": "IQ1",
      "title": "النقص اليسير في النصاب هل يؤثر على الزكاة؟",
      "author": "IslamQA 128168, quoting al-Nawawi المجموع 5/491",
      "volume": "",
      "page": "",
      "url": "https://islamqa.info/ar/answers/128168",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": ""
    },
    {
      "id": "K19",
      "title": "دليل الإرشادات لحساب زكاة الشركات",
      "author": "Kuwait Zakat House",
      "volume": "",
      "page": "item 99, PDF 79 (2019 filename)",
      "url": "https://webapps.zakathouse.org.kw/pdf/ershad2019.pdf#page=79",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": ""
    },
    {
      "id": "K22",
      "title": "أهم أحكام وفتاوى الزكاة",
      "author": "Kuwait Zakat House",
      "volume": "",
      "page": "printed 45 / PDF 46 (2022 filename)",
      "url": "https://webapps.zakathouse.org.kw/pdf/ahamm2022.pdf#page=46",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": ""
    },
    {
      "id": "K2H",
      "title": "Second contemporary Zakat symposium proceedings",
      "author": "Research paper hosted by Kuwait Zakat House; author not established",
      "volume": "",
      "page": "PDF p197",
      "url": "https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=197",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Research paper, not verified adopted institutional resolution."
    },
    {
      "id": "K2M",
      "title": "Second contemporary Zakat symposium proceedings",
      "author": "Research paper hosted by Kuwait Zakat House; author not established; cites al-Baji, المنتقى 2/117",
      "volume": "",
      "page": "PDF p199",
      "url": "https://www.zakathouse.org.kw/pdfencyclopedia/nadwa2.pdf#page=199",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Research paper, not verified adopted institutional resolution."
    },
    {
      "id": "K7",
      "title": "Seventh contemporary Zakat symposium proceedings",
      "author": "Research paper hosted by Kuwait Zakat House; author not established; cites Ibn Qudama, المغني 3/46–47; al-Dasuqi 1/466,474",
      "volume": "",
      "page": "printed 117 / PDF 118",
      "url": "https://www.zakathouse.org.kw/pdfencyclopedia/nadwa7.pdf#page=118",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Research paper, not institutional resolution."
    },
    {
      "id": "MOJ",
      "title": "التعجيل في إخراج الزكاة: دراسة فقهية",
      "author": "Hamid b. Madah al-Jad'ani, مجلة العدل no. 67",
      "volume": "67",
      "page": "abstract",
      "url": "https://adlm.moj.gov.sa/attach/1400.pdf",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Peer-reviewed research summary of school positions."
    },
    {
      "id": "MWL1",
      "title": "قرار العملة الورقية",
      "author": "MWL Islamic Fiqh Council",
      "volume": "",
      "page": "5th session (1402 AH), Resolution 6, item 3",
      "url": "https://shamela.ws/book/968/1830",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Also at shamela.ws/book/1611/62; IslamQA 442349 cites it as resolution 6 p101."
    },
    {
      "id": "NZ-I",
      "title": "What is Nisab?",
      "author": "National Zakat Foundation",
      "volume": "",
      "page": "approved 2023-08-07",
      "url": "https://nzf.org.uk/knowledge/what-is-nisab/",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Official page passage retrieved in this pass."
    },
    {
      "id": "NZ-J",
      "title": "Zakat on Gold and Silver",
      "author": "National Zakat Foundation",
      "volume": "",
      "page": "undated",
      "url": "https://nzf.org.uk/knowledge/zakat-on-gold-silver-jewellery/",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Official page passage retrieved in this pass."
    },
    {
      "id": "NZ-N",
      "title": "Today’s Nisab rates",
      "author": "National Zakat Foundation",
      "volume": "",
      "page": "undated",
      "url": "https://nzf.org.uk/knowledge/todays-nisab-rates/",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Official page passage retrieved in this pass."
    },
    {
      "id": "NZ-S",
      "title": "Can a solar year be used for Zakat calculation?",
      "author": "National Zakat Foundation",
      "volume": "",
      "page": "undated",
      "url": "https://nzf.org.uk/knowledge/can-a-solar-year-be-used-for-zakat-calculation/",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Reused original-page verification reported in v0.7; not independently reopened in this pass."
    },
    {
      "id": "NZC",
      "title": "Zakat on cryptocurrencies",
      "author": "NZF",
      "volume": "",
      "page": "Approved 2023-08-13",
      "url": "https://nzf.org.uk/knowledge/zakat-on-cryptocurrencies/",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B."
    },
    {
      "id": "NZD",
      "title": "Debts and liabilities in the context of paying Zakat",
      "author": "NZF; approved Mufti Amjad",
      "volume": "",
      "page": "2023-08-09",
      "url": "https://nzf.org.uk/knowledge/payment-of-zakat-deductible-liabilities/",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Official text retrieved in search result."
    },
    {
      "id": "NZD2",
      "title": "Which debts can be deducted from my Zakat calculation?",
      "author": "NZF",
      "volume": "",
      "page": "Date not established",
      "url": "https://nzf.org.uk/knowledge/which-debts-can-be-deducted-from-my-zakat-calculation/",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Official text retrieved in search result."
    },
    {
      "id": "NZP",
      "title": "Pensions",
      "author": "NZF",
      "volume": "",
      "page": "Approved 2023-08-08",
      "url": "https://nzf.org.uk/knowledge/pensions/",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B."
    },
    {
      "id": "NZS",
      "title": "Zakat on shares",
      "author": "NZF",
      "volume": "",
      "page": "Approved 2023-08-08",
      "url": "https://nzf.org.uk/knowledge/zakat-on-shares/",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B."
    },
    {
      "id": "PS02",
      "title": "تقدير نصاب زكاة النقود",
      "author": "Muhammad Ahmad Hussein / Palestinian Dar al-Ifta",
      "volume": "",
      "page": "Fatwa 886; Council 1/225, 2025-02-20",
      "url": "https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=%D8%AA%D9%82%D8%AF%D9%8A%D8%B1+%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%86%D9%82%D9%88%D8%AF",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Reused original-page verification reported in v0.7; not independently reopened in this pass."
    },
    {
      "id": "PS03",
      "title": "مقادير صدقة الفطر وفدية الصوم ونصاب زكاة المال 1447/2026",
      "author": "Palestinian Higher Fatwa Council",
      "volume": "",
      "page": "2026-02-23",
      "url": "https://www.darifta.ps/news/shownew.php?title=%EF%BB%BF%D9%85%D9%82%D8%A7%D8%AF%D9%8A%D8%B1+%D8%B5%D8%AF%D9%82%D8%A9+%D8%A7%D9%84%D9%81%D8%B7%D8%B1%D8%8C+%D9%88%D9%81%D8%AF%D9%8A%D8%A9+%D8%A7%D9%84%D8%B5%D9%88%D9%85%D8%8C+%D9%88%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%85%D8%A7%D9%84+%D9%84%D9%87%D8%B0%D8%A7+%D8%A7%D9%84%D8%B9%D8%A7%D9%85+1447%D9%87%D9%80%2F2026%D9%85",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Reused original-page verification reported in v0.7; not independently reopened in this pass."
    },
    {
      "id": "PS05",
      "title": "حكم زكاة المال المختلط",
      "author": "Palestinian Dar al-Ifta; Muhammad Ahmad Hussein",
      "volume": "",
      "page": "Fatwa 891; Council 2/95, 2012-02-23",
      "url": "https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=حكم+زكاة+المال+المختلط",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B."
    },
    {
      "id": "PS06",
      "title": "زكاة الأرض المعدة للتجارة",
      "author": "Palestinian Dar al-Ifta",
      "volume": "",
      "page": "Fatwa 887; Council 2/163, 2018-05-10",
      "url": "https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=زكاة+الأرض+المعدة+للتجارة",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B."
    },
    {
      "id": "PS11",
      "title": "Council decision on shares",
      "author": "Palestinian Higher Fatwa Council",
      "volume": "",
      "page": "1/133, 2015-10-22, pp 1–2 (Part A); 1/133, 2015-10-22, sections 4–5 (Part B)",
      "url": "https://www.darifta.ps/majles/show.php?id=240#page=2",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Reused original-page verification reported in v0.7; not independently reopened in this pass."
    },
    {
      "id": "PS13",
      "title": "فتاوى دار الإفتاء الفلسطينية",
      "author": "Palestinian Dar al-Ifta",
      "volume": "6",
      "page": "65 (Part A); 65–67 (2022) (Part B)",
      "url": "https://darifta.ps/press/fatawa6/fatawa6.pdf#page=65",
      "accessed": "2026-12-04",
      "status": "PRIMARY_VERIFIED",
      "note": "Reused original-page verification reported in v0.7; not independently reopened in this pass."
    },
    {
      "id": "PSCR",
      "title": "Virtual currency ruling (2017), reported text",
      "author": "Palestinian Higher Fatwa Council",
      "volume": "",
      "page": "Original number/date not established; Jordan Iftaa Research 231 cited by v0.7",
      "url": "https://bnews.ps/ar/node/17799",
      "accessed": "2026-12-04",
      "status": "SECONDARY_VERIFIED",
      "note": "Original passage reported verified in supplied v0.7; reused as requested, not independently reopened in Part B."
    }
  ]
}
```
