class AddAcceptedNewsletterAtOnUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :accepted_newsletter_at, :datetime
  end
end
