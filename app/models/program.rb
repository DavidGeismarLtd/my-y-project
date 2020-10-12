class Program < ApplicationRecord
  has_many :callback_form_submissions, dependent: :destroy
  has_one_attached :image_cover
  belongs_to :author
  belongs_to :category
  validates :title, :headline, :description, :price_in_cents, :author, :category, :duration_in_hours, presence: true
  scope :featured, -> { where(featured: true) }


  def get_360_template
    LearningService
      .new
      .client
      .get_template(template_id_360) if template_id_360
  end
end
