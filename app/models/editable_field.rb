class EditableField < ApplicationRecord
  belongs_to :page
  validates :label, :kind, presence: true
  validates :label, uniqueness: { scope: :page_id }
end
