require "test_helper"

class Zakat::AssetCollectorTest < ActiveSupport::TestCase
  setup do
    @family = families(:dylan_family)
    @admin_profile = zakat_profiles(:admin)
    @member_profile = Zakat::Profile.create!(user: users(:family_member), family: @family, currency: "USD", methodology: "hanbali", nisab_basis: "silver")
    @date = Date.new(2026, 12, 4)
  end

  def item_for(collector, account)
    collector.items.find { |item| item.account_id == account.id }
  end

  test "the owner counts 100% of an account nobody else has claimed" do
    item = item_for(Zakat::AssetCollector.new(@admin_profile, date: @date), accounts(:depository))

    assert_equal 1, item.share
    assert_equal BigDecimal(5000), item.value
    assert_equal :cash, item.category
    assert item.automatic?
  end

  test "a member counts 0% of a shared account until they claim a share, and the owner keeps the rest" do
    member_item = item_for(Zakat::AssetCollector.new(@member_profile, date: @date), accounts(:depository))
    assert_equal 0, member_item.share
    assert_equal 0, member_item.value

    @member_profile.account_settings.create!(account: accounts(:depository), ownership_ratio: 0.5)

    assert_equal BigDecimal(2500), item_for(Zakat::AssetCollector.new(@member_profile, date: @date), accounts(:depository)).value
    assert_equal BigDecimal(2500), item_for(Zakat::AssetCollector.new(@admin_profile, date: @date), accounts(:depository)).value
  end

  test "only accounts the member can access are collected" do
    member_accounts = Zakat::AssetCollector.new(@member_profile, date: @date).items.map(&:account_id)

    assert_includes member_accounts, accounts(:depository).id
    assert_not_includes member_accounts, accounts(:investment).id
  end

  test "converts other currencies and lists a missing rate instead of counting it 1:1" do
    eur = @family.accounts.create!(name: "Euro savings", balance: 1000, currency: "EUR", owner: users(:family_admin), accountable: Depository.new(subtype: "savings"))
    gbp = @family.accounts.create!(name: "Pound savings", balance: 1000, currency: "GBP", owner: users(:family_admin), accountable: Depository.new(subtype: "savings"))
    ExchangeRate.stubs(:find_or_fetch_rate).with(from: "EUR", to: "USD", date: @date).returns(OpenStruct.new(rate: BigDecimal("1.1"), date: @date))
    ExchangeRate.stubs(:find_or_fetch_rate).with(from: "GBP", to: "USD", date: @date).returns(nil)

    collector = Zakat::AssetCollector.new(@admin_profile, date: @date)

    assert_equal BigDecimal(1100), item_for(collector, eur).value
    assert_nil item_for(collector, gbp).value
    assert_includes collector.missing.map { |info| [ info.key, info.name ] }, [ :conversion, "Pound savings" ]
  end

  test "maps account types and subtypes to Zakat categories" do
    make = ->(subtype) { @family.accounts.create!(name: "Inv #{subtype}", balance: 100, currency: "USD", owner: users(:family_admin), accountable: Investment.new(subtype: subtype)) }

    assert_equal :gold_investment, Zakat::AssetCollector.category_for(make.call("gold_etf"))
    assert_equal :retirement, Zakat::AssetCollector.category_for(make.call("401k"))
    assert_equal :minor_account, Zakat::AssetCollector.category_for(make.call("utma"))
    assert_equal :restricted, Zakat::AssetCollector.category_for(make.call("hsa"))
    assert_equal :stocks, Zakat::AssetCollector.category_for(make.call("brokerage"))
    assert_equal :crypto, Zakat::AssetCollector.category_for(accounts(:crypto))
    assert_equal :vehicle, Zakat::AssetCollector.category_for(accounts(:vehicle))
    assert_equal :short_term_debt, Zakat::AssetCollector.category_for(accounts(:credit_card))
    assert_equal :long_term_debt, Zakat::AssetCollector.category_for(accounts(:loan))
  end

  test "lists what needs the member's input" do
    @family.accounts.create!(name: "Pension", balance: 100, currency: "USD", owner: users(:family_admin), accountable: Investment.new(subtype: "401k"))
    @family.accounts.create!(name: "Child fund", balance: 100, currency: "USD", owner: users(:family_admin), accountable: Investment.new(subtype: "529_plan"))

    missing = Zakat::AssetCollector.new(@admin_profile, date: @date).missing.map { |info| [ info.key, info.name ] }

    assert_includes missing, [ :confirm_restricted, "Pension" ]
    assert_includes missing, [ :scholar_choice, "Child fund" ]
    assert_includes missing, [ :classification, accounts(:other_asset).name ]
    assert_includes missing, [ :classification, accounts(:property).name ]

    @admin_profile.update!(scholar_choices: { "minor_accounts" => "exclude" })
    @admin_profile.account_settings.create!(account: accounts(:other_asset), intent: "personal_use")

    missing = Zakat::AssetCollector.new(@admin_profile.reload, date: @date).missing.map(&:name)
    assert_not_includes missing, "Child fund"
    assert_not_includes missing, accounts(:other_asset).name
  end

  test "a loan's amount due this year comes from the member, else twelve scheduled payments" do
    loan = accounts(:loan)
    item = item_for(Zakat::AssetCollector.new(@admin_profile, date: @date), loan)
    payment = loan.accountable.monthly_payment

    if payment
      assert_equal :schedule, item.due_within_year_source
      assert_in_delta [ payment.amount * 12, 500000 ].min, item.due_within_year, 0.01
    else
      assert_nil item.due_within_year
    end

    @admin_profile.account_settings.create!(account: loan, due_within_year_amount: 12000)
    item = item_for(Zakat::AssetCollector.new(@admin_profile.reload, date: @date), loan)
    assert_equal BigDecimal(12000), item.due_within_year
    assert_equal :user, item.due_within_year_source
    assert item.liability?
  end

  test "what is due now comes only from the member; the loan's instalment is a suggestion" do
    loan = accounts(:loan)
    item = item_for(Zakat::AssetCollector.new(@admin_profile, date: @date), loan)
    payment = loan.accountable.monthly_payment

    assert_nil item.currently_due
    if payment&.amount&.positive?
      assert_equal :loan_instalment, item.currently_due_suggestion_source
      assert_equal [ payment.amount, loan.balance.to_d.abs ].min, item.currently_due_suggestion.amount
    end

    @admin_profile.account_settings.create!(account: loan, currently_due_amount: 0)
    item = item_for(Zakat::AssetCollector.new(@admin_profile.reload, date: @date), loan)
    assert_equal BigDecimal(0), item.currently_due, "a confirmed zero is kept, not treated as blank"
  end

  test "a card's suggestion is its current balance when it has no statement day" do
    card = accounts(:credit_card)
    card.accountable.update!(statement_close_day: nil)

    suggestion, source = Zakat::AssetCollector.currently_due_suggestion(card, date: @date)
    assert_equal :card_balance, source
    assert_equal card.balance.to_d.abs, suggestion
  end

  test "a cash account's Hawl floor is its lowest balance since the Hawl began" do
    account = accounts(:depository)
    account.balances.delete_all
    start = Date.new(2026, 2, 18)
    [ [ start - 1, 3000 ], [ start + 30, 1200 ], [ start + 60, 4000 ] ].each do |day, amount|
      account.balances.create!(date: day, balance: amount, currency: "USD", start_cash_balance: amount)
    end

    item = item_for(Zakat::AssetCollector.new(@admin_profile, date: @date, hawl_start: start), account)

    assert_equal BigDecimal(1200), item.hawl_floor
    assert_equal :balances, item.hawl_floor_source
  end

  test "an overdrawn asset account counts as zero wealth, not as a positive amount" do
    overdrawn = @family.accounts.create!(name: "Overdrawn checking", balance: -750, currency: "USD", owner: users(:family_admin), accountable: Depository.new(subtype: "checking"))

    item = item_for(Zakat::AssetCollector.new(@admin_profile, date: @date), overdrawn)

    assert item.asset?
    assert_equal BigDecimal(0), item.value
    assert_equal BigDecimal(0), item.original.amount
  end

  test "a credit on a card is not a debt to deduct" do
    card = @family.accounts.create!(name: "Card in credit", balance: -200, currency: "USD", owner: users(:family_admin), accountable: CreditCard.new)

    collector = Zakat::AssetCollector.new(@admin_profile, date: @date)
    item = item_for(collector, card)
    assert item.liability?
    assert_equal BigDecimal(0), item.value
    assert_nil Zakat::AssetCollector.currently_due_suggestion(card, date: @date), "a credit is not suggested as due"

    deduction = Zakat::DebtDeduction.new(items: [ item ], rule: "full")
    assert_equal BigDecimal(0), deduction.total
  end

  test "manual entries are collected as manual items" do
    @admin_profile.manual_assets.create!(name: "Gold coins", kind: "gold", weight_grams: 20, purity: 1, currency: "USD")
    @admin_profile.manual_assets.create!(name: "Cash at home", kind: "cash", amount: 300, currency: "USD")

    manual = Zakat::AssetCollector.new(@admin_profile, date: @date).items.select(&:manual?)

    coins = manual.find { |item| item.name == "Gold coins" }
    assert coins.by_weight?
    assert coins.known?
    assert_equal BigDecimal(300), manual.find { |item| item.name == "Cash at home" }.value
  end
end
