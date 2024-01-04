# == Schema Information
#
# Table name: yunoo_paths_steps
#
#  id            :bigint           not null, primary key
#  description   :text
#  name          :string
#  position      :integer
#  step_type     :string
#  created_at    :datetime         not null
#  updated_at    :datetime         not null
#  account_id    :bigint           not null
#  step_id       :bigint
#  yunoo_path_id :bigint           not null
#
# Indexes
#
#  index_yunoo_paths_steps_on_account_id     (account_id)
#  index_yunoo_paths_steps_on_step           (step_type,step_id)
#  index_yunoo_paths_steps_on_yunoo_path_id  (yunoo_path_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (yunoo_path_id => yunoo_paths.id)
#
module Yunoo
  class PathsStep < ApplicationRecord
    self.table_name = 'yunoo_paths_steps'
    include Tenantable
    belongs_to :path, foreign_key: 'yunoo_path_id', class_name: 'Yunoo::Path'
    belongs_to :step, polymorphic: true
    has_one :self_ref, class_name: name.split('::').last, foreign_key: :id
    has_one :course, through: :self_ref, source: :step, source_type: Yunoo::Course.name,
                     class_name: Yunoo::Course.name
  end
end
