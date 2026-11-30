namespace :budget do
  desc "Assign rows that have no owner (from before multi-user support) to a user: bin/rails budget:claim_orphans EMAIL=you@example.com"
  task claim_orphans: :environment do
    email = ENV["EMAIL"].to_s.strip.downcase
    abort "Usage: bin/rails budget:claim_orphans EMAIL=you@example.com" if email.empty?

    user = User.find_by(email_address: email) or abort "No user with email #{email}. Sign up first."

    [Category, Transaction, BudgetGoal].each do |model|
      count = model.where(user_id: nil).update_all(user_id: user.id)
      puts "#{model.name}: #{count} rows assigned to #{user.email_address}"
    end
  end
end
