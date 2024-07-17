class MakeInvoiceAndQuoteIso < ActiveRecord::Migration[7.0]
  # == Schema Information
#
# Table name: quotes
#
#  id                   :bigint           not null, primary key
#  billable_kind        :string           default("individual")
#  billable_type        :string           not null
#  city                 :string
#  company_name         :string
#  country              :string
#  currency             :string
#  email                :string
#  expires_at           :datetime
#  first_name           :string
#  last_name            :string
#  line_1               :string
#  line_2               :string
#  number               :string
#  phone                :string           not null
#  phone_number         :string
#  postal_code          :string
#  status               :string           default("draft")
#  stripe_data          :jsonb
#  subtotal_cents       :integer
#  tax_number           :string
#  total_cents          :integer
#  total_discount_cents :integer
#  total_tax_cents      :integer
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  account_id           :bigint           not null
#  billable_id          :bigint           not null
#  stripe_quote_id      :string
#  user_id     

#
#  id                                   :bigint           not null, primary key
#  billable_kind                        :string           default("individual")
#  billable_type                        :string           not null
#  currency                             :string
#  from_city                            :string
#  from_company_name                    :string
#  from_company_number                  :string
#  from_country                         :string
#  from_email                           :string
#  from_line_1                          :string
#  from_line_2                          :string
#  from_postal_code                     :string
#  from_tax_number                      :string
#  number                               :string
#  originator_type                      :string
#  status                               :string
#  stripe_data                          :jsonb
#  to_city                              :string
#  to_company_name                      :string
#  to_company_number                    :string
#  to_contact_email                     :string
#  to_contact_first_name                :string
#  to_contact_last_name                 :string
#  to_contact_phone                     :string
#  to_country                           :string
#  to_email                             :string
#  to_first_name                        :string
#  to_full_name                         :string
#  to_last_name                         :string
#  to_line_1                            :string
#  to_line_2                            :string
#  to_phone                             :string
#  to_postal_code                       :string
#  to_tax_number                        :string
#  total_discount_cents                 :integer
#  total_tax_cents                      :integer
#  total_with_tax_and_discount_cents    :integer          default(0), not null
#  total_with_tax_and_discount_currency :string           default("EUR"), not null
#  total_with_tax_cents                 :integer
#  total_without_tax_cents              :integer
#  created_at                           :datetime         not null
#  updated_at                           :datetime         not null
#  account_id                           :bigint           not null
#  billable_id                          :bigint           not null
#  originator_id                        :bigint
#  payment_transaction_id               :bigint
#  quote_id                             :bigint
#  stripe_invoice_id                    :string
#  subscription_id                      :bigint
#  user_id                              :bigint           not null
#
  def change
    rename_column :quotes, :first_name, :to_first_name
    rename_column :quotes, :last_name, :to_last_name
    rename_column :quotes, :company_name, :to_company_name
    rename_column :quotes, :country, :to_country
    rename_column :quotes, :email, :to_email
    rename_column :quotes, :line_1, :to_line_1
    rename_column :quotes, :line_2, :to_line_2
    rename_column :quotes, :phone, :to_phone
    rename_column :quotes, :postal_code, :to_postal_code
    rename_column :quotes, :tax_number, :to_tax_number
    add_column :quotes, :to_city, :string
    add_column :quotes, :to_company_number, :string
    add_column :quotes, :to_contact_email, :string
    add_column :quotes, :to_contact_first_name, :string
    add_column :quotes, :to_contact_last_name, :string
    add_column :quotes, :to_contact_phone, :string
    add_column :quotes, :from_city, :string
    add_column :quotes, :from_company_name, :string
    add_column :quotes, :from_company_number, :string
    add_column :quotes, :from_country, :string
    add_column :quotes, :from_email, :string
    add_column :quotes, :from_line_1, :string
    add_column :quotes, :from_line_2, :string
    add_column :quotes, :from_postal_code, :string
    add_column :quotes, :from_tax_number, :string
    add_column :quotes, :total_without_tax_cents, :integer
    add_column :quotes, :total_with_tax_cents, :integer
    add_column :quotes, :total_with_tax_and_discount_cents, :integer, default: 0, null: false

    # add_polymorphic line_itemable to invoice_items
    add_reference :invoice_items, :line_itemable, polymorphic: true, index: { name: 'index_invoice_items_on_line_itemable' }

    InvoiceItem.find_each do |invoice_item|
      invoice_item.line_itemable_type = "Invoice"
      invoice_item.line_itemable_id = invoice_item.invoice_id
      invoice_item.save(validate: false)
    end
    drop_table :line_items
    rename_table :invoice_items, :line_items
  end
end
