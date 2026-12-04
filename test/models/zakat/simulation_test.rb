require "test_helper"

class Zakat::SimulationTest < ActiveSupport::TestCase
  setup do
    # The member counts 0% of the accounts shared with them, so their wealth
    # is exactly what each test adds.
    @user = users(:family_member)
    @profile = Zakat::Profile.create!(user: @user, family: @user.family, currency: "USD", methodology: "hanafi", nisab_basis: "gold", hawl_start_on: Date.new(2026, 2, 18))
    @savings = @profile.manual_assets.create!(name: "Savings", kind: "cash", amount: 20_000, currency: "USD")
    # The Hawl that started 2026-02-18 ends on 2027-02-08 (1 Ramadan 1448).
    # The simulation compares definitive amounts, so it is run on that day,
    # with a stored price history for the Hawl scan (F-APP-01, H-02/H-03).
    @date = Date.new(2027, 2, 8)
    store_synthetic_metal_prices(start_on: Date.new(2026, 2, 1), end_on: @date)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: @date))
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: Zakat::TROY_OUNCE_GRAMS, date: @date))
  end

  def simulate(params = {})
    Zakat::Simulation.new(@profile, params, date: @date)
  end

  test "mid-Hawl, the simulation reports no amount due yet, only the projection" do
    simulation = Zakat::Simulation.new(@profile, {}, date: Date.new(2026, 12, 4))

    assert_equal :hawl_not_completed, simulation.real.status
    assert_nil simulation.real.zakat_due
    assert_equal BigDecimal(500), simulation.real.projected_zakat_due
  end

  test "without inputs the simulation equals the real figures" do
    simulation = simulate

    assert_not simulation.active?
    assert_equal BigDecimal(500), simulation.real.zakat_due
    assert_equal simulation.real.zakat_due, simulation.simulated.zakat_due
    assert_equal 0, simulation.change
  end

  test "changes a line value" do
    simulation = simulate("item_values" => { "manual:#{@savings.id}" => "40000" })

    assert_equal BigDecimal(1000), simulation.simulated.zakat_due
    assert_equal BigDecimal(500), simulation.change
    assert_equal BigDecimal(500), simulation.real.zakat_due
  end

  test "adds hypothetical wealth and debts" do
    simulation = simulate("extras" => {
      "0" => { "name" => "Bonus", "kind" => "cash", "amount" => "4000" },
      "1" => { "name" => "Car loan", "kind" => "long_term_debt", "amount" => "12000", "due_within_year" => "4000" }
    })

    # Hanafi deducts debts in full: 24,000 - 12,000 = 12,000 at 2.5%.
    assert_equal BigDecimal(300), simulation.simulated.zakat_due
    assert_equal BigDecimal(-200), simulation.change
    assert_includes simulation.simulated.lines.map(&:name), "Car loan"
  end

  test "other metal prices move the Nisab" do
    simulation = simulate("prices" => { "gold" => "300" })

    # Nisab 85 g x 300 = 25,500: 20,000 is now below it.
    assert_equal BigDecimal(25_500), simulation.simulated.nisab
    assert_equal BigDecimal(0), simulation.simulated.zakat_due
    assert_equal :simulation, simulation.simulated.prices.gold.source
  end

  test "compares the four schools on the same inputs" do
    simulation = simulate("extras" => { "0" => { "name" => "Card", "kind" => "short_term_debt", "amount" => "10000" } })
    due = simulation.schools.to_h { |comparison| [ comparison.methodology, comparison.result.zakat_due ] }

    # Shafi'i: debts do not reduce wealth; the others deduct them in full.
    # Palestine (rulebook v2) is compared too; it deducts only what is due
    # now, which a hypothetical debt does not state, so that is missing.
    assert_equal %w[palestine hanafi maliki shafii hanbali].sort, due.keys.sort
    palestine = simulation.schools.find { |comparison| comparison.methodology == "palestine" }.result
    assert_includes palestine.missing.map(&:key), :currently_due
    assert_equal BigDecimal(500), due["shafii"]
    assert_equal BigDecimal(250), due["hanafi"]
    assert_equal BigDecimal(250), due["hanbali"]
    assert_equal BigDecimal(0), simulation.schools.find { |comparison| comparison.methodology == "shafii" }.change
  end

  test "ignores unknown items and reports invalid values" do
    simulation = simulate(
      "item_values" => { "account:#{SecureRandom.uuid}" => "1000", "manual:#{@savings.id}" => "abc" },
      "prices" => { "gold" => "0" },
      "extras" => { "0" => { "kind" => "spaceship", "amount" => "5" }, "1" => { "kind" => "cash", "amount" => "-5" } }
    )

    assert_empty simulation.item_values
    assert_empty simulation.prices
    assert_empty simulation.extras
    assert_equal %i[item_value price kind extra].sort, simulation.errors.sort
  end

  test "a simulation leaves the database unchanged" do
    counts = -> { ActiveRecord::Base.connection.tables.sort.index_with { |table| ActiveRecord::Base.connection.select_value("SELECT COUNT(*) FROM #{ActiveRecord::Base.connection.quote_table_name(table)}") } }
    before = counts.call
    profile_before = @profile.reload.attributes
    savings_before = @savings.reload.attributes

    simulation = simulate(
      "item_values" => { "manual:#{@savings.id}" => "1" },
      "prices" => { "gold" => "50", "silver" => "2" },
      "extras" => { "0" => { "name" => "Gift", "kind" => "gold", "amount" => "900" } }
    )
    simulation.simulated
    simulation.schools

    assert_equal before, counts.call
    assert_equal profile_before, @profile.reload.attributes
    assert_equal savings_before, @savings.reload.attributes
  end
end
