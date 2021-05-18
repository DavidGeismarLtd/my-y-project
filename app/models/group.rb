class Group < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  include Lms::Group
  store_accessor :lms_data, :name, :_id, :parent, :public
end
