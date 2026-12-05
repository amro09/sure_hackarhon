SURE | Crypto Zakat Feature — Implementation Specification
Version 1.1 • 5 December 2026 • DRAFT / PENDING SHARIA REVIEW

Companion: SURE_CRYPTO_ZAKAT_SOURCES_v1.1.md (CR02–CR11; CR01 removed from crypto scope). Existing rules: ZAKAT_COMPARATIVE_RESEARCH.md (N/H/D/R/T/C1). This is a proposed product specification, not an approved fatwa, and no repository code has been changed.

1. Executive decision | القرار
محرك واحد، لا حاسبة منفصلة لكل دولة أو عملة أو مذهب. سياسة حساب واحدة مبنية على NZF؛ لا قائمة مرجعيات للكريبتو ولا اختيار حسب البلد. لا يقدم القسم فتوى بجواز التداول. نستخدم NZF مرجعاً مباشراً لمسار الحساب المعاصر، وسيلانغور مرجعاً داعماً للتصنيف، لا نمزج الآراء المختلفة دون اعتماد.

2. Policy configuration
ID	الوظيفة	الحالة
ps_local_v1	سياسة الزكاة العامة الحالية وفق الملف المرفق	تبقى كما هي؛ لا تعديل ضمن هذا الملحق
crypto_nzf_draft_v1	حساب تقديري للأصول المؤهلة وفق NZF	Disabled for production pending review؛ CR02
كل سياسة لها version، sourceIds، approvalStatus، approvedBy، approvedAt. اعتماد السياسة المعاصرة لا يعني الإفتاء بجواز التعامل. لا تُسمى هذه السياسة فلسطينية أو ماليزية أو مذهباً خامساً. إذا لم تعتمد سياسة متكاملة، يمكن تشغيل demo بتقدير واضح غير نهائي فقط. سياسة الزكاة العامة لا تتغير؛ يجب اعتماد توافقها مع سياسة الكريبتو قبل دمجهما. لا يظهر اختيار مرجعية محلية في قسم الكريبتو.

Nisab: يجب تثبيت معيار واحد للسياسة قبل الإنتاج. NZF يستخدم 612.36g فضة للأموال المختلطة (CR10)؛ سياسة Sure الحالية 85g ذهب (N1–N2). دمج تصنيف NZF مع معيار الذهب المحلي قرار مركب مقترح يحتاج اعتماداً، وليس تطبيقاً مطابقاً لـ NZF. لا تضف نصاباً منفصلاً لكل عملة.

3. Scope / Asset decision table
Rule	الحالة	MVP action	Evidence
CZ01	BTC في حيازة Spot تامة، دون قيود أو عقد إضافي	حساب تقديري بالسياسة المعاصرة إذا اعتُمدت	CR02–03
CZ02	عملة نقدية مشابهة مصنفة مسبقاً ومملوكة	نفس مسار CZ01، سواء ادخار أو تداول	CR02
CZ03	Token مشتَرى لإعادة البيع	يدعم نظرياً كعروض تجارة؛ MVP فقط بعد اعتماد التصنيف وقاعدة الحول/المذهب؛ وإلا REVIEW	CR02–03، CR08
CZ04	Stablecoin (USDT/USDC وغيرهما)	REVIEW؛ تحقق من backing وredemption ونوع الحق، لا افتراض 1 USD	CR05
CZ05	Utility token للاستخدام الشخصي	REVIEW، لا إعفاء تلقائي	CR02، CR05
CZ06	Security/asset-backed token	REVIEW؛ قد يحال إلى محرك الذهب أو الأسهم أو الديون بعد اعتماد الحقوق	CR05
CZ07	NFT	REVIEW، لا حساب عام تلقائي	CR02–03 (تكييف عام فقط)
CZ08	Staking principal/rewards	REVIEW؛ فصل الأصل والمكافآت المقبوضة والمعلقة والمقفلة	CR07 (قياس فقط)
CZ09	Mining / airdrops	REVIEW؛ فصل الأصول التشغيلية عن المكتسبات وتاريخ الملكية	CR07–09
CZ10	Lost keys/stolen/frozen/insolvent exchange	REVIEW؛ لا صفر ولا شطب تلقائي	CR07
CZ11	Lending/DeFi/liquidity pools/yield	REVIEW؛ فصل الحق المالي والأصل والعائد ومشروعية العقد	CR07
CZ12	Futures/margin/leverage/shorts	REVIEW؛ لا تعتبر القيمة الاسمية ملكية Spot	CR07، CR04 (إطار عام)
CZ13	رمز مجهول أو سعر غير متاح	REVIEW أو NEEDS_DATA حسب السبب	Product safety
MVP المقترح عملياً: CZ01–02 فقط أولاً؛ CZ03 خلف feature flag حتى اعتماد أحكام عروض التجارة. كل الحالات الأخرى تظهر ضمن خيار Other / Advanced holdings ولا تُعطى زكاة صفر. لا نحتاج برمجة حسابها في الإصدار الأول. BTC مثال مدعوم من NZF لا توصية بشرائه. قائمة العملات المقبولة تكون allowlist مبنية على asset ID وتصنيف موثق، وليس ticker أو شهرة العملة.

4. User journey / UX
في صفحة الزكاة الحالية: إضافة قسم Digital Assets / الأصول الرقمية؛ سؤال هل تملك أصولاً مشفرة؟
إن كانت الإجابة نعم: إظهار أن الحساب يستند إلى سياسة NZF المحددة مع بيان وجود خلاف؛ لا اختيار مرجعية للكريبتو ولا تغيير تلقائي للمذهب.
Add holding: اختيار الأصل من القائمة أو Other، إدخال الكمية، نوع الحيازة Spot/Advanced، الغرض، الملكية وإمكانية الوصول.
تحديد تاريخ الزكاة من المحرك العام؛ جلب سعر ذلك التاريخ أو إدخاله يدوياً مع ذكر المصدر. لا طلب كلمة مرور أو seed phrase أو private key أو صلاحية سحب.
عرض القيمة المقدرة، حالة كل أصل، والمصادر؛ إدراج الأصول المؤهلة في الحساب العام مرة واحدة فقط.
إن وجدت حالة معلقة: عرض إجمالي الأصول المعروفة كـ partial estimate، مع تنبيه أن إجمالي الزكاة غير نهائي (لا تدّع عدم الوجوب).
النص المعاصر المقترح: «هذا تقدير وفق سياسة زكاة معاصرة محددة، وليس حكماً عاماً بجواز تداول الأصل.»

5. Data contract (proposed; adapt to existing stack)
Field	Required / validation
holdingId, assetId	Unique ID; use provider ID/network/contract where applicable
assetClass	currency_like, resale_token, stablecoin, utility, security, nft, unknown
holdingType	spot, staked, lent, collateral, derivative, other
quantity	Decimal string >= 0; no binary float
ownedShare	Decimal 0..1; default 1 only if user confirms full ownership
purpose	savings, resale, personal_use, unknown
ownershipStatus	full, partial, disputed, unknown
accessStatus	accessible, locked, lost, frozen, unknown
acquisitionDate / lotRef	Existing hawl module input; date alone does not prove hawl
valuationDate, price, currency	Positive price, matching date and calculation currency
priceSource, quoteTimestamp, manual	Audit trail; manual data explicitly marked
classificationVersion, policyId, sourceIds	Evidence metadata
hawlStatus	met, not_met, unknown; from approved general rules
No wallet connection required for MVP. Holdings aggregated from user input; duplicate detection by holdingId/account context, not asset ticker (same asset may be held in different accounts). No storing sensitive keys; manual valuations do not constitute verification of ownership.

6. Calculation rules
For eligible, owned, accessible spot holdings only:

marketValue = quantity × ownedShare × unitMarketPriceInBaseCurrency
cryptoContribution = sum(marketValue for eligible holdings)
CR02 supports valuation at the zakat anniversary, not original cost. For historical dates do not silently use today's price. If price is quoted in USD and base currency is ILS/JOD, convert using a consistent dated FX quote. No hard-coded current exchange rates, gold prices or BTC prices. Handle small fractional holdings without early rounding.

Send classified values into existing general zakat engine. For a simple single-hawl cash-like pool with eligible debts:

netBase = max(0, eligibleCash + eligibleCrypto + otherEligibleWealth - eligibleDebt)
if hawlSatisfied and netBase >= applicableNisab:
    estimatedZakat = netBase × 0.025   # lunar year
else if eligibility is known:
    estimatedZakat = 0
else:
    estimatedZakat = null
This simplified formula is not a replacement for the existing lot-based hawl or debt rules. Do not subtract the same debt twice, count cash from a sold coin and the coin together, or double-count tokenized underlying assets. Rate 2.5% lunar; solar convention only if already separately approved (H6). Round at final display using existing currency precision. Preserve exact internal decimals.

Result states
State	Meaning
ELIGIBLE	Policy/classification established for this asset; contribution available
NOT_DUE	Verified conditions fail; legitimate zero only after complete assessment
NEEDS_DATA	Missing price/date/quantity/hawl information
REQUIRES_REVIEW	Unapproved rule, disputed ownership, unsupported product
PARTIAL_ESTIMATE	Known subtotal; unresolved asset may affect aggregate nisab/total
For incomplete data or review: finalZakat = null; optionally provide knownSubtotal and conditionalEstimate with assumptions. Zero is not a substitute for null. Keep permissibility status separate from eligibility status.

7. Madhhab integration
Do not duplicate cryptocurrency rules for four schools; after an approved monetary classification reuse existing general rules:

Rule from existing research	Hanafi	Maliki	Shafi'i	Hanbali
D1 debts	Eligible debts may reduce base	Conditions for monetary wealth	Do not deduct under documented position	Eligible debts may reduce base
H2 continuity for monetary wealth	Start/end; total depletion interrupts	Continuous	Continuous	Continuous
H3 independent acquisitions	Same-genus may join existing hawl	Own hawl	Own hawl	Own hawl
These are summaries, not complete school implementations. Keep debt eligibility and acquisition/aggregation details in existing engine. For nonmonetary resale assets, trade exceptions apply; notably Maliki managed trade versus stock held awaiting appreciation (CR08). Do not force the monetary H2 rule onto trade assets. Do not advertise full madhhab compliance until school-specific rules and integration are reviewed. School selection alone cannot resolve crypto permissibility or modern nisab choice.

8. Acceptance tests (synthetic prices; not market quotes)
Assumptions for simple numerical tests: approved illustrative contemporary policy, common lunar hawl satisfied, hypothetical nisab 10,000 ILS, no debts unless stated. These are code tests, not actual fatwas.

Test	Input	Expected
T01	0.1 BTC × 100,000 ILS	contribution 10,000; total zakat 250 if only asset
T02	BTC 4,000 + cash 7,000	combined 11,000; zakat 275
T03	BTC 9,999; no other assets	0 only if assessment complete
T04	BTC 10,000; eligible debt 1,000	net 9,000; zero under deducting policy; 250 if no deduction
T05	BTC held for savings instead of resale	same contribution under CR02 cash-like classification
T06	0.00001 BTC × 100,000	contribution 1 ILS; no early rounding to zero
T07	BTC 12,000; hawl unknown	NEEDS_DATA; finalZakat null
T08	BTC 12,000; crypto policy not approved	REVIEW; finalZakat null
T09	BTC 12,000 + unknown NFT	known subtotal 12,000; conditional estimate 300; finalZakat null
T10	Stablecoin price deviates from peg	REVIEW; do not assume $1 or produce obligation
T11	Lost wallet / frozen platform	REVIEW; not auto-exempt
T12	Historical due date without price	NEEDS_DATA; no live-price substitution
T13	Same holdingId submitted twice	reject duplicate or merge explicitly; count once
T14	Negative quantity / invalid price	validation error
T15	Coin sold before valuation date; proceeds already in cash	no coin balance counted
T16	BTC balance below nisab + unresolved token	PARTIAL_ESTIMATE; cannot conclude zero
T17	H2 interim dip; same cash-like asset	defer to approved school policy, not universal reset
9. Team delivery plan / implementation sequence
Priority	Task	Owner role / acceptance
P0	Approve policy, scope, nisab, hawl/debt integration	Product + Sharia reviewer; signed version and evidence IDs
P0	Confirm existing engine interfaces and rules	Backend; inspect actual repo before changes
P1	Asset allowlist and rule configuration	Backend; versioned classification; unknown → review
P1	Add holdings UI and scope notice	Frontend; no keys; validation; Arabic/English
P1	Manual pricing first; optional historical price adapter	Backend; timestamp/source stored; FX consistency
P1	Integrate contribution and result states	Backend; no independent nisab or double counts
P1	Test calculation and unresolved-state handling	QA; T01–17
P2	Automatic market data, more tokens, Stablecoins	Only after verified data and Sharia review
P3	Advanced products	Staking, DeFi, mining, NFT, inaccessible balances
10. Release gates / أسئلة اعتماد محددة
هل يجوز اعتماد مسار NZF في Sure كسياسة الحساب الوحيدة للكريبتو، وما معيار النصاب والحول والديون عند دمجه مع السياسة الحالية؟
ما قائمة العملات التي يصح اعتبارها نقدية في هذه السياسة، وما حكم رموز التجارة في المذهب المالكي؟
ما المعالجة المعتمدة للـ Stablecoins المدعومة وللرصيد المقفل أو غير المتاح؟ (لا تؤخر MVP المحدود إلا إذا كانت ضمن نطاقه.)
Production gate: no final crypto obligation displayed until reviewer approves relevant rules; demo can use clearly labelled hypothetical calculations. No Palestinian crypto calculation or warning path is included in this MVP. Keep references visible with rule IDs and policy version. This specification does not establish legal compliance, investment suitability, or permissibility of any exchange. Existing code and master v0.7 were not available for inspection in this task.

11. Source links (for standalone handoff)
CR02: https://nzf.org.uk/knowledge/zakat-on-cryptocurrencies/
CR03: https://www.zakatselangor.com.my/en/issue-8-the-ruling-on-zakat-for-cryptocurrencies-and-digital-assets/
CR04: https://iifa-aifi.org/ar/5192.html
CR05: https://www.sc.com.my/development/icm/shariah/resolutions-of-the-shariah-advisory-council-of-the-sc
CR06: https://www.muftiselangor.gov.my/2023/10/27/hukum-matawang-kripto-cryptocurrency-satu-analisa-syarak/
CR07: https://dorar.net/feqhia/2111
CR08: https://dorar.net/feqhia/2174 ; https://dorar.net/feqhia/2180
CR09: https://dorar.net/feqhia/2113
CR10: https://nzf.org.uk/knowledge/todays-nisab-rates/
CR11: https://estandards.aaoifi.com/aaoifi-standards/ss-35-zakah (access limited)