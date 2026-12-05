namespace :zakat do
  namespace :rates do
    desc "Import dated observations from a CSV (date,value) into exchange_rates. UNIT: per_ounce, per_gram or rate"
    task :import, %i[file from to unit] => :environment do |_task, args|
      result = Zakat::RateImport.from_csv(args.fetch(:file), from: args.fetch(:from), to: args.fetch(:to), unit: args[:unit] || "rate").call
      puts "#{result.from}/#{result.to}: #{result.inserted} inserted, #{result.replaced} replaced, " \
           "#{result.rejected.size} rejected, #{result.first_date}..#{result.last_date}"
      result.rejected.first(20).each { |row| puts "  rejected line #{row[:line]} (#{row[:date]}): #{row[:reason]}" }
    end

    desc "Backfill Zakat rates from the configured provider: START_DATE (YYYY-MM-DD), END_DATE (default today)"
    task :backfill, %i[start_date end_date] => :environment do |_task, args|
      start_date = Date.iso8601(args.fetch(:start_date))
      end_date = args[:end_date] ? Date.iso8601(args[:end_date]) : Date.current
      result = Zakat::RateBackfill.new(start_date: start_date, end_date: end_date).call
      puts "pairs: #{result.pairs.map { |pair| "#{pair.from}/#{pair.to}" }.join(', ')}"
      puts result.blocked ? "BLOCKED: #{result.blocked}" : "#{result.synced} stored rows for these pairs and dates"
    end
  end
end
