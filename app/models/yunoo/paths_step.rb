module Yunoo
  class PathsStep < ApplicationRecord
    self.table_name = 'yunoo_paths_steps'
    include Tenantable
    belongs_to :path, foreign_key: 'yunoo_path_id', class_name: 'Yunoo::Path'
    belongs_to :step, polymorphic: true
  end
end
