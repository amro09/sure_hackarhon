# Zakat policy matrix

Generated from `zakat_policies.json` (schema `zakat_policy_schema.json`) on 4 December 2026. Each cell: **value** · execution status · evidence (sources). Execution status: EX executable · EXC executable with user confirmation · EST estimate only · RER requires expert review · UNS unsupported. A blank cell means the decision does not exist in that policy (it is covered by another decision or not applicable).

Readiness: `ps_local_v1` READY_FOR_IMPLEMENTATION (calculation); `hanafi_v1` PARTIALLY_SPECIFIED (comparison_with_warning); `shafii_v1` PARTIALLY_SPECIFIED (comparison_with_warning); `maliki_v1` PARTIALLY_SPECIFIED (educational_reference); `hanbali_v1` PARTIALLY_SPECIFIED (comparison_with_warning).

## 1. Decision matrix

| Rule | Decision | ps_local_v1 | hanafi_v1 | shafii_v1 | maliki_v1 | hanbali_v1 |
|---|---|---|---|---|---|---|
| N1 | nisab_benchmark | **gold_85** · EX · PS02, PS03 | **user_selected:gold_85\|lower_of_two** · EXC · MWL1, B2N, PS02 | **user_selected:gold_85\|lower_of_two** · EXC · MWL1, B2N, PS02 | **user_selected:gold_85\|lower_of_two** · EXC · MWL1, B2N, PS02 | **user_selected:gold_85\|lower_of_two** · EXC · MWL1, B2N, PS02 |
| N2 | weight_convention | **gold_85g_silver_595g** · EX · PS02, D-N, AA2 | **gold_85g_silver_595g** · EX · D-N, D-G, AA2 | **gold_85g_silver_595g** · EX · D-N, D-G, AA2 | **gold_85g_silver_595g** · EX · D-N, D-G, AA2 | **gold_85g_silver_595g** · EX · D-N, D-G, AA2 |
| N3 | purity | **fine_content** · EX · D-P, PS03, AA2 | **fine_content** · EX · D-P, B2P | **fine_content** · EX · D-P, B2P | **fine_content** · EX · D-P, B2P | **fine_content** · EX · D-P, B2P |
| N4 | aggregation | **value_single_pool** · EX · PS-ANS, MWL1 | **value_single_pool_with_parts_check** · EXC · B2M, D-M | **separate_metal_pools** · EX · B2M, B1N | **value_single_pool_with_parts_check** · EXC · B2M, D-M | **value_single_pool_with_parts_check** · EXC · B2M, D-M |
| N4 | cash_with_metals |  |  | **bracket** · RER · B2M |  |  |
| H1 | hawl_start | **first_day_A_reaches_N_after_known_below_day** · EX · B1H, B2H, V07 | **first_day_A_reaches_N_after_reset** · EX · B2H, D-H | **first_day_pool_reaches_N_after_known_below_day** · EX · B2H, D-H | **first_day_pool_reaches_N_after_known_below_day** · EX · B2H, D-H | **first_day_pool_reaches_N_after_known_below_day** · EX · B2H, D-H |
| H2 | debt_in_hawl_scan | **excluded** · EXC · PS-ANS, V07 | **bracket** · RER · B2D | **not_applicable_no_debt_deduction** · EX · B2D | **bracket** · RER · K2M | **bracket** · RER · B2D |
| H2 | nisab_continuity | **continuous** · EX · PS-ANS, B1H, B2H | **endpoints_with_total_depletion_reset** · EXC · B2H | **continuous_any_dip_resets** · EX · B2H, IQ1 | **continuous_any_dip_resets** · EX · B2H | **continuous_any_dip_resets** · EX · B2H |
| H3 | acquired_wealth | **pooled_single_date** · EX · PS-ANS, B2H, B1A, B2A, BZ5710 | **join_existing_hawl** · EX · DH-K, B2H | **own_hawl_counts_for_nisab** · EXC · DH-S, B2H | **own_hawl_counts_for_nisab** · EXC · DH-M, B2H | **own_hawl_counts_for_nisab** · EXC · DH-B, B2H |
| H4 | dividends_and_rent_received |  | **treated_as_acquisitions_per_H3** · RER · I2, I28 | **treated_as_acquisitions_per_H3** · RER · I2, I28 | **treated_as_acquisitions_per_H3** · RER · I2, I28 | **treated_as_acquisitions_per_H3** · RER · I2, I28 |
| H4 | growth | **follows_principal_via_balances** · EX · B2H, B2P, V07 | **trade_and_bank_profit_follow_principal** · EX · B2H, B2P, DH-K | **trade_and_bank_profit_follow_principal** · EX · B2H, B2P, DH-K | **trade_and_bank_profit_follow_principal** · EX · B2H, B2P, DH-K | **trade_and_bank_profit_follow_principal** · EX · B2H, B2P, DH-K |
| H5 | advance_payment |  | **permitted_after_nisab** · EXC · B2A, D-A | **permitted_up_to_1_lunar_year** · EXC · B2A, D-A | **not_permitted** · EX · MOJ, B2A | **permitted_after_nisab** · EXC · B1A, B2A, D-A |
| H5 | advance_payment_portion | **informational_range** · EST · B1A, B2A, MOJ |  |  |  |  |
| H6 | annual_rate | **0.025_per_lunar_year** · EX · D-R, AA2, PS03 | **0.025_per_lunar_year** · EX · D-R, AA2, PS03 | **0.025_per_lunar_year** · EX · D-R, AA2, PS03 | **0.025_per_lunar_year** · EX · D-R, AA2, PS03 | **0.025_per_lunar_year** · EX · D-R, AA2, PS03 |
| H6 | calendar | **tabular_islamic_civil** · EX · D-H, V07 | **tabular_islamic_civil** · EX · D-H, V07 | **tabular_islamic_civil** · EX · D-H, V07 | **tabular_islamic_civil** · EX · D-H, V07 | **tabular_islamic_civil** · EX · D-H, V07 |
| H6 | solar_year_rate | **unsupported** · UNS · AA2, NZ-S | **unsupported** · UNS · AA2, NZ-S | **unsupported** · UNS · AA2, NZ-S | **unsupported** · UNS · AA2, NZ-S | **unsupported** · UNS · AA2, NZ-S |
| H6 | trade_goods_continuity |  | **endpoints** · EX · B2H | **end_of_year_only** · RER · B2H | **end_of_year_only** · RER · B2H | **continuous** · EX · B2H |
| J1 | customary_jewellery | **excluded** · EXC · PS13 | **included** · EX · D-J, B2J, B1J | **excluded** · EXC · B1J, B2J | **excluded** · EXC · B1J, B2J | **excluded** · EXC · B1J, B2J |
| J2 | jewellery_beyond_custom | **include_user_quantified_excess** · EXC · PS13, V07 |  | **bracket_whole_item** · RER · B1J, B2J | **bracket_whole_item** · RER · B1J, B2J, D-C | **bracket_whole_item** · RER · B1J, B2J |
| J2 | jewellery_beyond_custom_savings_rental |  | **included** · EX · B1J, B2J |  |  |  |
| J2 | jewellery_savings_or_hoarded |  |  | **included** · EXC · B1J, B2J |  |  |
| J2 | jewellery_savings_or_trade | **included** · EX · PS13, NZ-J |  |  | **included** · EXC · D-C, B2J | **included** · EXC · B1J, B2J |
| J3 | forbidden_gold_silver_items |  | **included** · EXC · D-F, B2J | **included** · EXC · D-F, B2J | **included** · EXC · D-F, B2J | **included** · EXC · D-F, B2J |
| J3 | gemstones | **excluded_unless_trade** · EX · D-G2 | **excluded_unless_trade** · EX · D-G2 | **excluded_unless_trade** · EX · D-G2 | **excluded_unless_trade** · EX · D-G2 | **excluded_unless_trade** · EX · D-G2 |
| J3 | gold_funds_etfs | **user_fraction_or_unsupported** · RER · V07 | **user_fraction_or_unsupported** · RER · V07 | **user_fraction_or_unsupported** · RER · V07 | **user_fraction_or_unsupported** · RER · V07 | **user_fraction_or_unsupported** · RER · V07 |
| J3 | white_gold | **by_gold_content** · EXC · D-W, B2J | **by_gold_content** · EXC · D-W, B2J | **by_gold_content** · EXC · D-W, B2J | **by_gold_content** · EXC · D-W, B2J | **by_gold_content** · EXC · D-W, B2J |
| D1 | debt_scope | **currently_due_confirmed** · EXC · PS-ANS, PS05 | **human_claim_outstanding_principal** · EXC · B2D, K2H | **none** · EX · B2D, DS | **monetary_wealth_after_surplus_offset** · EXC · B1D, B2D, K2M | **human_debt_outstanding_principal** · EXC · B2D |
| D2 | deferred_principal | **not_deducted** · EX · PS-ANS, PS05 |  |  |  |  |
| D2 | interest_component | **never_deducted** · EX · AA2, V07 | **never_deducted** · EX · AA2 |  |  | **never_deducted** · EX · AA2 |
| D3 | surplus_asset_offset | **information_only** · EX · B1D, V07 |  |  |  |  |
| D4 | prior_unpaid_zakat | **not_modelled** · EX · V07 | **deducted** · EXC · B2D, K2H | **not_deducted** · EX · B2D | **bracket** · RER · K2M | **disputed_bracket** · RER · B2D |
| DATA | left_censored_history | **estimate_only_unless_attested** · EST · V07 | **estimate_only_unless_attested** · EST · V07 | **estimate_only_unless_attested** · EST · V07 | **estimate_only_unless_attested** · EST · V07 | **estimate_only_unless_attested** · EST · V07 |
| DATA | stale_price | **warn_after_31_days_still_calculate** · EX · V07 | **warn_after_31_days_still_calculate** · EX · V07 | **warn_after_31_days_still_calculate** · EX · V07 | **warn_after_31_days_still_calculate** · EX · V07 | **warn_after_31_days_still_calculate** · EX · V07 |
| R1 | doubtful_receivables |  | **no_past_years_new_hawl_on_receipt** · EXC · B2Rb, DR | **past_years_on_receipt** · RER · B2Rb |  | **disputed** · RER · B2Rb, K7 |
| R1 | loan_receivables |  |  |  | **one_year_on_collection** · RER · B2Rb, K7 |  |
| R1 | receivables | **include_if_repayment_assured_exclude_doubtful_or_dead** · EXC · PS-ANS, I1 |  |  |  |  |
| R1 | strong_receivables |  | **accrue_annually_payable_on_receipt** · EXC · B2Rb, DR | **accrue_annually_payable_on_receipt** · EXC · B2Rb, B1R, K7 |  | **accrue_annually_payable_on_receipt** · EXC · B2Rb, K7 |
| S1 | company_paid_zakat | **unsupported** · UNS · V07 | **excluded_when_user_confirms_company_paid** · EXC · I28 | **excluded_when_user_confirms_company_paid** · EXC · I28 | **excluded_when_user_confirms_company_paid** · EXC · I28 | **excluded_when_user_confirms_company_paid** · EXC · I28 |
| S1 | income_shares | **zero_share_value_dividends_in_cash** · EX · PS11, I28, I121 | **user_selected_module:PS11\|IIFA121\|NZF25** · EXC · PS11, I121, NZS | **user_selected_module:PS11\|IIFA121\|NZF25** · EXC · PS11, I121, NZS | **user_selected_module:PS11\|IIFA121\|NZF25** · EXC · PS11, I121, NZS | **user_selected_module:PS11\|IIFA121\|NZF25** · EXC · PS11, I121, NZS |
| S1 | trading_shares | **market_value** · EX · PS11, I28, NZS | **market_value_module** · EXC · I28, NZS, PS11 | **market_value_module** · EXC · I28, NZS, PS11 | **market_value_module** · EXC · I28, NZS, PS11 | **market_value_module** · EXC · I28, NZS, PS11 |
| S2 | funds_etfs_reits_sukuk | **user_fraction_required** · EXC · NZS, NZP | **user_fraction_required** · EXC · NZS, NZP, I143 | **user_fraction_required** · EXC · NZS, NZP, I143 | **user_fraction_required** · EXC · NZS, NZP, I143 | **user_fraction_required** · EXC · NZS, NZP, I143 |
| T1 | trade_inventory | **market_value_at_assessment** · EX · PS06, PS13, DV | **market_value_at_assessment** · EX · DT, DV, DI | **market_value_at_assessment** · EX · DT, DV, DI | **market_value_at_assessment** · EX · DT, DV, DI | **market_value_at_assessment** · EX · DT, DV, DI |
| T2 | personal_use_assets | **excluded** · EX · PS13, DU | **excluded** · EX · DU | **excluded** · EX · DU | **excluded** · EX · DU | **excluded** · EX · DU |
| T2 | rental_property | **principal_excluded_rent_counted_as_cash** · EX · PS13, I2 | **principal_excluded_rent_counted_as_cash** · EXC · I2, DU | **principal_excluded_rent_counted_as_cash** · EXC · I2, DU | **principal_excluded_rent_counted_as_cash** · EXC · I2, DU | **principal_excluded_rent_counted_as_cash** · EXC · I2, DU |
| P1 | locked_pension | **excluded_until_received_and_under_control** · EXC · PS-ANS, I143, B1R | **excluded_until_received_module** · EXC · I143, NZP | **excluded_until_received_module** · EXC · I143, NZP | **excluded_until_received_module** · EXC · I143, NZP | **excluded_until_received_module** · EXC · I143, NZP |
| C1 | coin_crypto | **market_value_with_permissibility_note** · EXC · NZC, PSCR | **market_value_module** · EXC · NZC | **market_value_module** · EXC · NZC | **market_value_module** · EXC · NZC | **market_value_module** · EXC · NZC |
| C1 | stablecoins_staking_locked_tokens | **unsupported** · UNS · NZC | **unsupported** · UNS · NZC | **unsupported** · UNS · NZC | **unsupported** · UNS · NZC | **unsupported** · UNS · NZC |
| CALC | rounding | **half_up_to_currency_minor_unit_on_final_amount_only** · EX · V07 | **half_up_to_currency_minor_unit_on_final_amount_only** · EX · V07 | **half_up_to_currency_minor_unit_on_final_amount_only** · EX · V07 | **half_up_to_currency_minor_unit_on_final_amount_only** · EX · V07 | **half_up_to_currency_minor_unit_on_final_amount_only** · EX · V07 |
| LOT | lot_consumption_convention |  | **bracket_fifo_lifo** · RER · V07 | **bracket_fifo_lifo** · RER · V07 | **bracket_fifo_lifo** · RER · V07 | **bracket_fifo_lifo** · RER · V07 |
| OWN | beneficial_ownership | **user_confirmed_fraction** · EXC · V07 | **user_confirmed_fraction** · EXC · V07 | **user_confirmed_fraction** · EXC · V07 | **user_confirmed_fraction** · EXC · V07 | **user_confirmed_fraction** · EXC · V07 |
| FX | currency_conversion | **dated_rate_no_substitution** · EX · V07 | **dated_rate_no_substitution** · EX · V07 | **dated_rate_no_substitution** · EX · V07 | **dated_rate_no_substitution** · EX · V07 | **dated_rate_no_substitution** · EX · V07 |

## 2. Contemporary modules (not madhhabs, not complete policies)

| Module | Status | Sources | What it does |
|---|---|---|---|
| AAOIFI_SOLAR | UNSUPPORTED | AA2 | Gregorian-year assessment at 2.577% (2.5775% leap year). |
| NZF_SILVER_NISAB | UNSUPPORTED | NZ-N | 87.48 g gold / 612.36 g silver, silver benchmark for mixed wealth. |
| MWL_LOWER_OF_TWO | EXECUTABLE_WITH_CONFIRMATION | MWL1 | Cash nisab = lower of the gold and silver thresholds; selectable N1 supplement for school policies. |
| IIFA_143_PENSION | EXECUTABLE_WITH_CONFIRMATION | I143 | Contingent end-of-service/pension excluded during service; zakatable after receipt. |
| IIFA_121_INCOME_SHARES | REQUIRES_EXPERT_REVIEW | I121 | Look-through to company zakatable assets; needs company balance-sheet data not in Sure. |
| NZF_25_PERCENT_SHARES | EXECUTABLE_WITH_CONFIRMATION | NZS | 25% of long-term share value as a proxy for underlying zakatable assets. |

Institutions with only individual rulings in the research (IIFA, MWL Fiqh Council, AAOIFI SS 35, Kuwait Zakat House, NZF) are represented as modules or as evidence for single decisions. None is turned into a complete policy: no institution in the evidence set covers nisab, hawl, debts, jewellery and investments together with verified text.

## 3. Same data, five policies — golden results

Synthetic prices: gold 100 USD/fine g, silver 1 USD/fine g. Nisab: 8,500 (gold_85) or 595 (lower_of_two). Ranges `[lo, hi]` are not payable amounts; see `uncertainty_sources` in the JSON.

| Test | Scenario | ps_local_v1 | hanafi_v1 | shafii_v1 | maliki_v1 | hanbali_v1 |
|---|---|---|---|---|---|---|
| G01 | Cash above both metallic thresholds | DUE 500.00 | DUE 500.00 | DUE 500.00 | DUE 500.00 | DUE 500.00 |
| G02 | Cash between the silver and gold thresholds (school benchmark = gold_85) | BELOW | BELOW | BELOW | BELOW | BELOW |
| G02b | Cash between thresholds (school benchmark = lower_of_two) | BELOW | DUE 75.00 | DUE 75.00 | DUE 75.00 | DUE 75.00 |
| G03 | Gold 80 g and silver 550 g: each below its own nisab, together above by value and by parts | DUE 213.75 | DUE 213.75 | BELOW | DUE 213.75 | DUE 213.75 |
| G03b | Gold 10 g and silver 500 g with lower_of_two: value and parts disagree | BELOW | EXPERT [0.00, 37.50] | BELOW | EXPERT [0.00, 37.50] | EXPERT [0.00, 37.50] |
| G04 | Mixed-purity gold: 100 g 18K + 20 g 21K bullion/coins held as savings | DUE 231.25 | DUE 231.25 | DUE 231.25 | DUE 231.25 | DUE 231.25 |
| G05 | Temporary dip below nisab (10,000 -> 8,000 for 10 days) | HAWL_NC | DUE 250.00 | HAWL_NC | HAWL_NC | HAWL_NC |
| G06 | Complete depletion for 5 days | HAWL_NC | HAWL_NC | HAWL_NC | HAWL_NC | HAWL_NC |
| G07 | Monthly salary 1,500 and spending 500 | DUE 475.00 | DUE 475.00 | EXPERT [100.00, 225.00] | EXPERT [100.00, 225.00] | EXPERT [100.00, 225.00] |
| G08 | Inheritance 50,000 received 10 days before the anniversary | DUE 1500.00 | DUE 1500.00 | DUE 250.00 (+1250.00 advance) | DUE 250.00 (+1250.00 not yet due) | DUE 250.00 (+1250.00 advance) |
| G09 | Trade inventory 10,000 growing to 14,000 by the anniversary | DUE 350.00 | DUE 350.00 | DUE 350.00 | DUE 350.00 | DUE 350.00 |
| G10 | Customary personal jewellery 100 g 21K (fine 87.5 g) | BELOW | DUE 218.75 | BELOW | BELOW | BELOW |
| G11 | Jewellery 130 g 21K of which 30 g is beyond custom (user-quantified), plus cash 9,000 | DUE 290.63 | DUE 509.38 | EXPERT [225.00, 509.38] | EXPERT [225.00, 509.38] | EXPERT [225.00, 509.38] |
| G12 | Mortgage: 100,000 outstanding principal, 500 currently due; cash 30,000 | DUE 737.50 | BELOW | DUE 750.00 | EXPERT [0.00, 750.00] | BELOW |
| G13 | Credit card 2,000 statement balance (all currently due, no interest); cash 20,000 | DUE 450.00 | DUE 450.00 | DUE 500.00 | EXPERT [450.00, 500.00] | DUE 450.00 |
| G14 | Prior unpaid zakat 400 (user-confirmed); cash 20,000 | DUE 500.00 | DUE 490.00 | DUE 500.00 | EXPERT [490.00, 500.00] | EXPERT [490.00, 500.00] |
| G15 | Recoverable loan receivable 5,000 (solvent, willing debtor); cash 10,000 | DUE 375.00 | DUE 250.00 (+125.00 on receipt) | DUE 250.00 (+125.00 on receipt) | DUE 250.00 | DUE 250.00 (+125.00 on receipt) |
| G16 | Doubtful receivable 6,000 (insolvent debtor) recovered after three years | UNDETERMINED | UNDETERMINED | UNDETERMINED | UNDETERMINED | UNDETERMINED |
| G17 | Trading shares 12,000 at market value | DUE 300.00 | DUE 300.00 | DUE 300.00 | DUE 300.00 | DUE 300.00 |
| G18 | Income shares 12,000; dividends 600 received into cash 9,000 (module PS11 selected for schools) | DUE 240.00 | DUE 240.00 | DUE 225.00 (+15.00 advance) | DUE 225.00 (+15.00 not yet due) | DUE 225.00 (+15.00 advance) |
| G19 | Trading shares 12,000 where the company pays zakat on them; cash 9,000 | INCOMPLETE [225.00, 525.00] | DUE 225.00 | DUE 225.00 | DUE 225.00 | DUE 225.00 |
| G20 | Mutual fund/ETF 10,000 with no eligible fraction; cash 9,000 | CONFIRM [225.00, 475.00] | CONFIRM [225.00, 475.00] | CONFIRM [225.00, 475.00] | CONFIRM [225.00, 475.00] | CONFIRM [225.00, 475.00] |
| G21 | Rental property 200,000 + rent 1,000/month received into cash 9,000 | DUE 525.00 | DUE 525.00 | DUE 225.00 (+300.00 advance) | DUE 225.00 (+300.00 not yet due) | DUE 225.00 (+300.00 advance) |
| G22 | Locked pension 50,000 (user confirms not withdrawable); cash 9,000 | DUE 225.00 | DUE 225.00 | DUE 225.00 | DUE 225.00 | DUE 225.00 |
| G23 | Coin-type crypto 10,000 + locked staking tokens 3,000 | INCOMPLETE [250.00, 325.00] | INCOMPLETE [250.00, 325.00] | INCOMPLETE [250.00, 325.00] | INCOMPLETE [250.00, 325.00] | INCOMPLETE [250.00, 325.00] |
| G24 | Joint account 30,000, user confirms 50% beneficial ownership | DUE 375.00 | DUE 375.00 | DUE 375.00 | DUE 375.00 | DUE 375.00 |
| G25 | Multiple currencies: USD 5,000 + JOD 3,000 (SYNTHETIC FX 1 JOD = 1.41 USD) | DUE 230.75 | DUE 230.75 | DUE 230.75 | DUE 230.75 | DUE 230.75 |
| G26 | Backdated addition — before: cash 10,000 all year | DUE 250.00 | DUE 250.00 | DUE 250.00 | DUE 250.00 | DUE 250.00 |
| G26b | Backdated addition — after adding a 2,000 expense dated 2025-06-01 | BELOW | BELOW | BELOW | BELOW | BELOW |
| G27 | Backdated deletion — before: the 2,000 expense of 2025-06-01 exists | BELOW | BELOW | BELOW | BELOW | BELOW |
| G27b | Backdated deletion — after deleting it | DUE 250.00 | DUE 250.00 | DUE 250.00 | DUE 250.00 | DUE 250.00 |
| G28 | Missing history: account data starts 2025-01-01 already holding 10,000 | HIST_EST ≈250.00 | HIST_EST ≈250.00 | HIST_EST ≈250.00 | HIST_EST ≈250.00 | HIST_EST ≈250.00 |
| G29 | Stale gold price: last observation 50 days before the assessment | DUE 250.00 | DUE 250.00 | DUE 250.00 | DUE 250.00 | DUE 250.00 |
| G29b | No gold price observation on or before the assessment | INCOMPLETE | INCOMPLETE | INCOMPLETE | INCOMPLETE | INCOMPLETE |
| G30 | Mixed portfolio | DUE 340.00 | BELOW | EXPERT [275.00, 375.00] | EXPERT [0.00, 375.00] | BELOW |
