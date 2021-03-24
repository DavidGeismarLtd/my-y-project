class CreateAcccountsTable < ActiveRecord::Migration[6.0]
  def change
    create_table :accounts do |t|
      t.string :name
      t.timestamps
    end

    add_reference :users, :account, index: true
    add_reference :administrators, :account, index: true
    add_reference :programs, :account, index: true
    add_reference :products, :account, index: true
    add_reference :arguments, :account, index: true
    add_reference :authors, :account, index: true
    add_reference :categories, :account, index: true
    add_reference :editable_fields, :account, index: true
    add_reference :faq_items, :account, index: true
    add_reference :global_configs, :account, index: true
    add_reference :pages, :account, index: true
    add_reference :sessions, :account, index: true
    add_reference :stripe_events, :account, index: true
    add_reference :tickets, :account, index: true

    # account = Account.create(name: '360_learning_demo')
    # %w[
    #   user
    #   administrator
    #   program
    #   product
    #   argument
    #   author
    #   category
    #   editable_field
    #   faq_item
    #   page
    #   session
    #   stripe_event
    #   ticket
    #   global_config
    # ].each do |model|
    #   model.classify.constantize.find_each do |instance|
    #     instance.account = account
    #     instance.save
    #   end
    # end
  end
end
