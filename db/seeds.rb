require "date"

puts "🌱 Seeding database..."

# --- Reset existing data ---
puts "Clearing old data..."
Transaction.destroy_all
Category.destroy_all
Wallet.destroy_all
User.destroy_all

# --- Create the shared household user ---
puts "Creating user..."
user = User.create!(
  email: "company@example.com",
  password: "ibooo123",
  password_confirmation: "ibooo123"
)

# --- Create wallets ---
puts "Creating wallets..."
main_wallet = user.wallets.create!(name: "Main")
wedding_wallet = user.wallets.create!(name: "Wedding Fund")
trip_wallet = user.wallets.create!(name: "Trip to Amman")

# --- Create categories ---
puts "Creating categories..."
categories = {
  food: user.categories.create!(name: "Food", color: "#10B981"),
  transport: user.categories.create!(name: "Transport", color: "#3B82F6"),
  bills: user.categories.create!(name: "Bills", color: "#EF4444"),
  entertainment: user.categories.create!(name: "Entertainment", color: "#8B5CF6"),
  personal: user.categories.create!(name: "Personal", color: "#F59E0B")
}

# --- Create transactions ---
puts "Creating transactions..."

people = %w[Ibraheem Anas Ali Jawad Saif George Rizik Zboon]

# Income entries — funded to match MilkStraw team scale
income_entries = [
  { description: "Seed funding round",              amount: 500_000, date: Date.today - 29, wallet: main_wallet },
  { description: "Series A extension",              amount: 250_000, date: Date.today - 25, wallet: main_wallet },
  { description: "Client payment - Project Alpha",  amount: 45_000,  date: Date.today - 20, wallet: main_wallet },
  { description: "Client payment - Project Beta",   amount: 30_000,  date: Date.today - 12, wallet: main_wallet },
  { description: "Monthly payroll allocation",      amount: 60_000,  date: Date.today - 10, wallet: main_wallet },
  { description: "Ibo contribution",                amount: 500,     date: Date.today - 7,  wallet: main_wallet },
  { description: "Team weddings fund pool",         amount: 120_000, date: Date.today - 22, wallet: wedding_wallet },
  { description: "Additional wedding contributions", amount: 30_000, date: Date.today - 8,  wallet: wedding_wallet },
  { description: "Team trip budget allocation",     amount: 80_000,  date: Date.today - 18, wallet: trip_wallet },
  { description: "Bonus for team trip",             amount: 20_000,  date: Date.today - 4,  wallet: trip_wallet }
]

income_entries.each do |entry|
  user.transactions.create!(
    description: entry[:description],
    amount: entry[:amount],
    date: entry[:date],
    transaction_type: "income",
    wallet: entry[:wallet]
  )
end

# Expense entries — MilkStraw team life at full scale
expense_templates = [
  # Daily small spending
  { description: "Vegetables",                      category: :food,          wallet: main_wallet,    amount_range: 2..8 },
  { description: "Bread",                           category: :food,          wallet: main_wallet,    amount_range: 1..3 },
  { description: "Office groceries",                category: :food,          wallet: main_wallet,    amount_range: 15..40 },
  { description: "Restaurant dinner",               category: :food,          wallet: main_wallet,    amount_range: 10..25 },
  { description: "Bus ticket",                      category: :transport,     wallet: main_wallet,    amount_range: 0.5..2 },
  { description: "Taxi ride",                       category: :transport,     wallet: main_wallet,    amount_range: 3..10 },
  { description: "Coffee",                          category: :food,          wallet: main_wallet,    amount_range: 30..60 },
  { description: "Haircut",                         category: :personal,      wallet: main_wallet,    amount_range: 5..15 },
  { description: "Movie ticket",                    category: :entertainment, wallet: main_wallet,    amount_range: 5..10 },

  # Mid-size bills
  { description: "Electricity bill",                category: :bills,         wallet: main_wallet,    amount_range: 25..50 },
  { description: "Internet bill",                   category: :bills,         wallet: main_wallet,    amount_range: 20..30 },
  { description: "Team working out day",            category: :entertainment, wallet: main_wallet,    amount_range: 60..80 },
  { description: "Team outing in Amman",            category: :entertainment, wallet: main_wallet,    amount_range: 100..200 },
  { description: "Office supplies",                 category: :bills,         wallet: main_wallet,    amount_range: 150..300 },
  { description: "Team lunch Friday",               category: :food,          wallet: main_wallet,    amount_range: 120..250 },

  # Bigger team investments (your originals, restored!)
  { description: "MilkStraw team studying courses", category: :bills,         wallet: main_wallet,    amount_range: 200..300 },
  { description: "MilkStraw team trip",             category: :entertainment, wallet: main_wallet,    amount_range: 15_000..25_000 },
  { description: "Conference tickets",              category: :bills,         wallet: main_wallet,    amount_range: 2_000..4_000 },
  { description: "Team equipment upgrade",          category: :bills,         wallet: main_wallet,    amount_range: 3_500..6_000 },

  # Wedding fund expenses (your original big one, restored!)
  { description: "MilkStraw team weddings fund",    category: :bills,         wallet: wedding_wallet, amount_range: 25_000..35_000 },
  { description: "Wedding venue deposit",           category: :bills,         wallet: wedding_wallet, amount_range: 50..100 },
  { description: "Wedding dress fitting",           category: :personal,      wallet: wedding_wallet, amount_range: 20..40 },
  { description: "Wedding catering deposit",        category: :food,          wallet: wedding_wallet, amount_range: 1_500..3_000 },
  { description: "Photographer booking",            category: :bills,         wallet: wedding_wallet, amount_range: 800..1_500 },

  # Trip to Amman expenses
  { description: "Hotel in Amman",                  category: :bills,         wallet: trip_wallet,    amount_range: 30..60 },
  { description: "Amman coffee stop",               category: :food,          wallet: trip_wallet,    amount_range: 2..5 },
  { description: "Amman team dinner",               category: :food,          wallet: trip_wallet,    amount_range: 200..400 },
  { description: "Amman tour activities",           category: :entertainment, wallet: trip_wallet,    amount_range: 500..1_200 }
]

expense_templates.each do |template|
  rand(1..2).times do
    amount = rand(template[:amount_range]).round(2)
    user.transactions.create!(
      description: template[:description],
      amount: amount,
      date: Date.today - rand(0..30),
      transaction_type: "expense",
      spent_by: people.sample,
      wallet: template[:wallet],
      category: categories[template[:category]]
    )
  end
end

puts "✅ Seeding complete!"
puts "  Users: #{User.count}"
puts "  Wallets: #{Wallet.count}"
puts "  Categories: #{Category.count}"
puts "  Transactions: #{Transaction.count}"
puts "    Income: #{Transaction.where(transaction_type: 'income').count}"
puts "    Expenses: #{Transaction.where(transaction_type: 'expense').count}"
puts ""
puts "  Balance per wallet:"
Wallet.all.each do |w|
  income = w.transactions.where(transaction_type: "income").sum(:amount)
  expense = w.transactions.where(transaction_type: "expense").sum(:amount)
  puts "    #{w.name}: #{(income - expense).to_f.round(2)} JOD (income: #{income.to_f.round(2)}, expenses: #{expense.to_f.round(2)})"
end
puts ""
puts "Login with: company@example.com / ibooo123"
