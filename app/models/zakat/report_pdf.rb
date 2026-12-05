require "prawn"
require "prawn/table"

# The annual Zakat report as a PDF, built with Prawn from a saved yearly
# record. It uses Prawn's built-in Helvetica, so every environment renders
# the same file; characters that font cannot show (Arabic reference titles,
# names in other scripts) are replaced, and the PDF then points to the print
# view, which shows every script. Reference titles are therefore given by
# publisher and address.
class Zakat::ReportPdf
  ENCODING = Encoding::Windows_1252

  def initialize(calculation, previous: nil)
    @calculation = calculation
    @previous = previous
    @replaced = false
  end

  def render
    pdf = Prawn::Document.new(page_size: "A4", margin: 40, info: { Title: clean(title), Creator: "Sure" })
    pdf.font("Helvetica")
    pdf.font_size(9)

    pdf.text clean(title), size: 16, style: :bold
    pdf.move_down 4
    pdf.text clean(t("report.hawl_dates", start_hijri: Zakat::HijriDate.from_date(calculation.hawl_start_on).to_s,
                                          start: l(calculation.hawl_start_on), end_hijri: calculation.hijri_label, end: l(calculation.hawl_end_on)))
    pdf.move_down 8
    pdf.text clean(I18n.t("zakat.shared.disclaimer")), size: 8, color: "555555"

    section(pdf, t("report.summary"))
    table(pdf, summary_rows)

    section(pdf, I18n.t("zakat.calculators.steps.title"))
    table(pdf, step_rows)

    [ [ I18n.t("zakat.calculators.lines.assets"), calculation.asset_lines ], [ I18n.t("zakat.calculators.lines.debts"), calculation.liability_lines ] ].each do |heading, lines|
      next if lines.empty?

      section(pdf, heading)
      table(pdf, [ [ I18n.t("zakat.assets.columns.name"), I18n.t("zakat.calculators.lines.value"), I18n.t("zakat.calculators.lines.counted_assets"), I18n.t("zakat.calculators.lines.why") ] ] +
                 lines.map { |line| [ line.name, money(line.value), line.included ? money(line.zakatable) : "-", "#{reason(line)} (#{Zakat.rule_source_label(line.rule)})" ] },
            header: true, widths: [ 120, 70, 70, nil ])
    end

    section(pdf, t("report.prices"))
    table(pdf, calculation.saved_prices.map { |metal, snapshot| [ I18n.t("zakat.metals.#{metal}"), money(snapshot["per_gram"]), price_source(snapshot) ] })

    section(pdf, I18n.t("zakat.calculators.rules.title"))
    rulebook = Zakat::Rulebook.current
    calculation.rules.to_h.each do |rule_key, option|
      next unless rulebook.rule?(rule_key)

      pdf.text clean("#{I18n.t("zakat.rules.#{rule_key}.title")}: #{Zakat.rule_option_label(rule_key, option)}"), style: :bold
      holders = rulebook.schools_holding(rule_key, option).map { |school| I18n.t("zakat.methodologies.#{school}") }.to_sentence
      pdf.text clean(I18n.t("zakat.calculators.rules.held_by", holders: holders.presence || I18n.t("zakat.calculators.rules.no_school")))
      rulebook.references_for_rule(rule_key).each { |ref| pdf.text clean("#{ref.publisher}: #{ref.link? ? ref.url : ref.title}"), size: 8, color: "555555" }
      pdf.move_down 4
    end

    section(pdf, t("report.payments"))
    if calculation.payments.any?
      table(pdf, [ [ I18n.t("zakat.payments.index.paid_on"), I18n.t("zakat.payments.index.beneficiary"), I18n.t("zakat.payments.index.amount") ] ] +
                 calculation.payments.sort_by(&:paid_on).map { |payment| [ l(payment.paid_on), beneficiary(payment), payment.amount_money.format ] },
            header: true)
    else
      pdf.text clean(t("report.no_payments"))
    end

    section(pdf, t("report.comparison"))
    pdf.text clean(comparison_note) if comparison_note
    table(pdf, comparison_rows, header: true) unless comparison_note

    if @replaced
      pdf.move_down 12
      pdf.text clean(t("report.pdf_characters_replaced")), size: 8, color: "555555"
    end

    pdf.render
  end

  private
    attr_reader :calculation, :previous

    def title
      I18n.t("zakat.calculations.show.title", hijri: calculation.hijri_label)
    end

    def t(key, **params)
      I18n.t("zakat.calculations.#{key}", **params)
    end

    def l(date)
      I18n.l(date, format: :long)
    end

    def money(amount)
      amount.nil? ? I18n.t("zakat.shared.unknown") : Money.new(amount, calculation.currency).format
    end

    def reason(line)
      I18n.t("zakat.reasons.#{line.reason}", **line.reason_params.to_h.symbolize_keys)
    end

    def beneficiary(payment)
      [ payment.beneficiary.presence, payment.beneficiary_category && I18n.t("zakat.beneficiary_categories.#{payment.beneficiary_category}") ].compact.join(" - ").presence ||
        I18n.t("zakat.payments.index.not_given")
    end

    def price_source(snapshot)
      date = snapshot["date"].presence && l(Date.iso8601(snapshot["date"]))
      case snapshot["source"]
      when "live" then I18n.t("zakat.shared.price_source.live", provider: snapshot["provider"].to_s.titleize, pair: snapshot["pair"], date: date || I18n.t("zakat.shared.no_date"))
      when "manual" then I18n.t("zakat.shared.price_source.manual", date: date || I18n.t("zakat.shared.no_date"))
      else snapshot["source"].to_s
      end
    end

    def summary_rows
      [
        [ t("report.methodology"), I18n.t("zakat.methodologies.#{calculation.methodology}") ],
        [ t("report.rulebook_version"), calculation.rulebook_version.to_s ],
        [ t("report.saved_on"), l(calculation.created_at.to_date) ],
        [ t("report.total_assets"), money(calculation.total_assets) ],
        [ t("report.total_deductions"), money(calculation.total_deductions) ],
        [ t("report.net_wealth"), money(calculation.net_wealth) ],
        [ t("report.nisab"), money(calculation.nisab_amount) ],
        [ t("report.zakat_due"), money(calculation.zakat_due) ],
        [ t("report.paid"), money(calculation.paid_amount) ],
        [ t("report.remaining"), money(calculation.remaining_money.amount) ]
      ]
    end

    def step_rows
      calculation.calculation_steps.filter_map do |step|
        case step["key"]
        when "total_assets" then [ I18n.t("zakat.calculators.steps.total_assets"), money(step["amount"]) ]
        when "deductions" then [ I18n.t("zakat.calculators.steps.deductions"), "#{money(step["amount"])} (#{I18n.t("zakat.rules.debt_deduction.options.#{step["value"]}")})" ]
        when "net" then [ I18n.t("zakat.calculators.steps.net"), money(step["amount"]) ]
        when "nisab"
          label = I18n.t("zakat.calculators.steps.nisab.#{step["pool"]}", basis: I18n.t("zakat.nisab_bases.#{step["basis"]}"))
          detail = t("report.nisab_detail", grams: step["grams"].to_d.to_s("F"), price: money(step["price_per_gram"]))
          [ label, "#{money(step["nisab"])} (#{detail}) - #{I18n.t(step["above"] ? "zakat.calculators.steps.above" : "zakat.calculators.steps.below")}" ]
        when "rate" then [ I18n.t("zakat.calculators.steps.rate"), "#{(step["rate"].to_d * 100).round(2).to_s("F")}%" ]
        when "due" then [ I18n.t("zakat.calculators.steps.estimated_due"), money(step["amount"]) ]
        end
      end
    end

    def comparison_note
      return t("report.no_previous") if previous.nil?

      t("report.other_currency", currency: previous.currency) if previous.currency != calculation.currency
    end

    def comparison_rows
      header = [ t("report.figure"), calculation.hijri_label, previous.hijri_label, t("report.change") ]
      [ header ] + %i[total_assets total_deductions net_wealth nisab_amount zakat_due].map do |key|
        current = calculation.public_send(key)
        before = previous.public_send(key)
        change = current - before
        [ t("report.#{key == :nisab_amount ? :nisab : key}"), money(current), money(before), "#{'+' if change.positive?}#{money(change)}" ]
      end
    end

    def section(pdf, heading)
      pdf.move_down 14
      pdf.text clean(heading), size: 11, style: :bold
      pdf.move_down 4
    end

    def table(pdf, rows, header: false, widths: nil)
      return if rows.empty?

      options = { width: pdf.bounds.width, header: header, cell_style: { size: 8, padding: [ 3, 4 ], borders: [ :bottom ], border_color: "DDDDDD" } }
      options[:column_widths] = widths.each_with_index.filter_map { |width, index| [ index, width ] if width }.to_h if widths
      pdf.table(rows.map { |row| row.map { |cell| clean(cell) } }, **options) do |tbl|
        tbl.row(0).font_style = :bold if header
      end
    end

    # Helvetica covers Windows-1252 only; anything else becomes "?".
    def clean(text)
      text = text.to_s
      encoded = text.encode(ENCODING, invalid: :replace, undef: :replace, replace: "?")
      cleaned = encoded.encode(Encoding::UTF_8)
      @replaced ||= cleaned != text
      cleaned
    end
end
