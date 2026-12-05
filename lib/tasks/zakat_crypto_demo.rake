namespace :zakat do
  desc "Create SYNTHETIC crypto Zakat demo data (own user) and print the three judge scenarios"
  task crypto_demo: :environment do
    abort "Refusing to create demo data in production" if Rails.env.production?

    demo = Zakat::CryptoDemo.new(email: ENV.fetch("EMAIL", Zakat::CryptoDemo::EMAIL))
    puts "SYNTHETIC DATA: synthetic prices, not market quotes. Gold #{Zakat::CryptoDemo::GOLD_PER_GRAM} ILS/g (Nisab 10,000 ILS)."
    puts "Demo user: #{demo.user.email} (password: the Demo::Generator seed password)"
    demo.run.each do |scenario|
      puts
      puts scenario.name
      puts "  mode: #{scenario.mode}  status: #{scenario.status}  Nisab: #{scenario.nisab.to_s("F")}"
      puts "  final Zakat: #{scenario.zakat_due.nil? ? "none (null)" : scenario.zakat_due.to_s("F")}"
      puts "  known subtotal: #{scenario.known_subtotal.to_s("F")}" if scenario.known_subtotal
      puts "  conditional estimate: #{scenario.conditional_estimate.to_s("F")} (not final)" if scenario.conditional_estimate
      scenario.lines.each do |name, code, state, counted|
        puts "  - #{name}: #{[ code, state ].compact.join(" ")} counted #{counted.to_s("F")}"
      end
    end
  end
end
