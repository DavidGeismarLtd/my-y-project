# == Schema Information
#
# Table name: pages
#
#  id          :bigint           not null, primary key
#  description :text
#  kind        :string
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint
#
# Indexes
#
#  index_pages_on_account_id  (account_id)
#
class Page < ApplicationRecord
  acts_as_tenant(:account)
  has_many :editable_fields, dependent: :destroy
  belongs_to :account
  validates :name, uniqueness: { scope: :account_id }
end
