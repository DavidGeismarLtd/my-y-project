# frozen_string_literal: true

# TODO: add logs
namespace :users do
  desc 'merge duplicates'
  task merge_duplicates: :environment do
    User.where.not(learning_360_id: nil).group(:learning_360_id, :account_id).having("COUNT(*) > 1").count.each do |details, count|
      duplicates = User.where(learning_360_id: details.first, account_id: details.last)
      oldest = duplicates.order(:created_at).first
      youngest = duplicates.order(:created_at).last
      youngest.registrations.update_all(user_id: oldest.id)
      youngest.destroy
    end
  end
end
