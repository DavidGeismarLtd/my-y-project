class AddQuoteIdToSubscription < ActiveRecord::Migration[7.0]
  def change
    # add foreign key that can be null
    add_reference :subscriptions, :quote, foreign_key: true, null: true
  end
end
