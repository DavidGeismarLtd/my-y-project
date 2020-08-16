class EditableField < ApplicationRecord
  belongs_to :page
  has_one_attached :image
  validates :label, :kind, presence: true
  validates :label, uniqueness: { scope: :page_id }
end
