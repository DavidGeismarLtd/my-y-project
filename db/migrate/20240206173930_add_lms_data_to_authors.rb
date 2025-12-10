class AddLmsDataToAuthors < ActiveRecord::Migration[7.0]
  #  id         :bigint           not null, primary key
#  identifier :string           not null
#  lifecycle  :string           default("live")
#  lms_data   :jsonb            not null
#  lms_name   :string
#  lms_source :string
#  order      :integer
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_skills_on_account_id                 (account_id)
#  index_skills_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#  index_skills_on_lms_data                   (lms_data) USING gin
#  index_skills_on_lms_id_and_account_id      (lms_id,account_id) UNIQUE WHERE (lms_id IS NOT NULL)
#  index_skills_on_slug_and_account_id        (slug,account_id) UNIQUE
  def change
    add_column :authors, :lms_data, :jsonb, default: {}
    add_column :authors, :lms_id, :string
    add_column :authors, :lms_name, :string
    add_column :authors, :lms_source, :string
    add_column :authors, :lifecycle, :string, default: 'live'
    add_column :authors, :order, :integer
    add_index :authors, %i[lms_id account_id], unique: true
    change_column_default :authors, :email, from: 'pedagogie@ecommerce-premium.com', to: nil
    add_index :authors, %i[email account_id], unique: true
  end
end
