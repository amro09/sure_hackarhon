require "test_helper"

class Zakat::PaymentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    @profile = zakat_profiles(:admin)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    @calculation = @profile.calculations.create!(
      hawl_start_on: Date.new(2025, 3, 1), hawl_end_on: Date.new(2026, 2, 18), hijri_label: "1 Ramadan 1447 AH",
      methodology: "hanafi", rulebook_version: 1, nisab_basis: "gold", gold_price_per_gram: 100,
      silver_price_per_gram: 1, price_source: "live", prices_on: Date.new(2026, 2, 18), nisab_amount: 8500,
      total_assets: 20_000, total_deductions: 0, net_wealth: 20_000, rate: 0.025, zakat_due: 500, currency: "USD"
    )
  end

  test "redirects users without preview access" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    sign_in @admin

    get zakat_payments_url

    assert_redirected_to root_path
  end

  test "records a payment against a yearly record and shows paid and remaining" do
    sign_in @admin

    get new_zakat_payment_url(calculation_id: @calculation.id)
    assert_response :success
    assert_select "input[name='zakat_payment[amount]'][value='500.00']"

    assert_difference -> { @profile.payments.count }, 1 do
      post zakat_payments_url, params: { zakat_payment: {
        calculation_id: @calculation.id, amount: 200, currency: "USD", paid_on: "2026-03-01",
        beneficiary: "Local food bank", beneficiary_category: "poor", note: "First part"
      } }
    end
    assert_redirected_to zakat_payments_path

    payment = @profile.payments.sole
    assert_equal @calculation, payment.calculation
    assert_equal "poor", payment.beneficiary_category
    assert_equal BigDecimal(300), @calculation.reload.remaining_money.amount

    get zakat_payments_url
    assert_response :success
    assert_match "Local food bank", response.body
    assert_match I18n.t("zakat.beneficiary_categories.poor"), response.body
    assert_match I18n.t("zakat.payments.index.statuses.partly_paid"), response.body
    assert_match I18n.t("zakat.shared.disclaimer").squish.first(40), response.body.squish
  end

  test "a payment recorded from a transaction takes its amount and date" do
    entry = entries(:transaction)
    sign_in @admin

    post zakat_payments_url, params: { zakat_payment: { transaction_id: entry.entryable_id, amount: "", paid_on: "" } }

    payment = @profile.payments.sole
    assert_equal entry.entryable, payment.linked_transaction
    assert_equal entry.amount.abs, payment.amount
    assert_equal entry.date, payment.paid_on

    get zakat_payments_url
    assert_select "a[href='#{transaction_path(entry)}']", text: entry.name
  end

  test "a transaction already linked cannot settle a second payment" do
    entry = entries(:transaction)
    @profile.payments.create!(transaction_id: entry.entryable_id, amount: 10, currency: "USD", paid_on: Date.current)
    sign_in @admin

    get new_zakat_payment_url
    assert_select "select[name='zakat_payment[transaction_id]'] option[value='#{entry.entryable_id}']", count: 0

    assert_no_difference -> { Zakat::Payment.count } do
      post zakat_payments_url, params: { zakat_payment: { transaction_id: entry.entryable_id, amount: 10, currency: "USD", paid_on: "2026-03-01" } }
    end
    assert_response :unprocessable_entity
  end

  test "a payment in another currency than its yearly record is refused" do
    sign_in @admin

    assert_no_difference -> { Zakat::Payment.count } do
      post zakat_payments_url, params: { zakat_payment: { calculation_id: @calculation.id, amount: 100, currency: "EUR", paid_on: "2026-03-01" } }
    end

    assert_response :unprocessable_entity
  end

  test "an unknown recipient category is refused" do
    sign_in @admin

    post zakat_payments_url, params: { zakat_payment: { amount: 100, currency: "USD", paid_on: "2026-03-01", beneficiary_category: "friends" } }

    assert_response :unprocessable_entity
  end

  test "deletes a payment" do
    payment = @profile.payments.create!(calculation: @calculation, amount: 500, currency: "USD", paid_on: Date.current)
    sign_in @admin

    assert_difference -> { Zakat::Payment.count }, -1 do
      delete zakat_payment_url(payment)
    end
    assert_redirected_to zakat_payments_path
  end

  test "another member can neither see, link to nor delete your payments" do
    payment = @profile.payments.create!(calculation: @calculation, amount: 500, currency: "USD", paid_on: Date.current, beneficiary: "Admin's recipient")
    Zakat::Profile.create!(user: @member, family: @member.family, currency: "USD", methodology: "shafii", nisab_basis: "silver")
    sign_in @member

    get zakat_payments_url
    assert_no_match "Admin's recipient", response.body

    delete zakat_payment_url(payment)
    assert_response :not_found

    post zakat_payments_url, params: { zakat_payment: { calculation_id: @calculation.id, amount: 100, currency: "USD", paid_on: "2026-03-01" } }
    assert_redirected_to zakat_payments_path
    assert_nil @member.zakat_profile.payments.sole.calculation
    assert_equal 1, @calculation.payments.count
  end

  test "payments made since the Hawl began without a record are shown with the question the rulebook does not cover" do
    @profile.update!(hawl_start_on: Date.new(2026, 2, 18))
    @calculation.destroy!
    @profile.payments.create!(amount: 120, currency: "USD", paid_on: Date.new(2026, 6, 1))
    sign_in @admin

    get zakat_payments_url

    assert_match I18n.t("zakat.payments.index.advance_title"), response.body
    assert_match I18n.t("zakat.payments.index.advance_undecided"), response.body
    assert_match I18n.t("zakat.shared.not_covered"), response.body
  end
end
