# == Schema Information
#
# Table name: yunoo_paths
#
#  id          :bigint           not null, primary key
#  description :text
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#
# Indexes
#
#  index_yunoo_paths_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module Yunoo
  class Course < ApplicationRecord
    self.table_name = 'yunoo_courses'
    include Tenantable

    translates :name, type: :string
    translates :description, type: :text
    translates :embeddable_url, type: :string
  end
end
