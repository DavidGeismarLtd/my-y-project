class EditableField < ApplicationRecord
  belongs_to :page
  belongs_to :account
  has_one_attached :image
  validates :label, :kind, presence: true
  validates :label, uniqueness: { scope: :page_id }

  def image?
    %w[background_image image].include?(kind)
  end

  def is_image?
    kind == 'image'
  end

  def image_url
    url_for(image.attachment) if image.attachment
  end

  def is_background_image?
    kind == 'background_image'
  end

  def is_text?
    kind == 'text'
  end
end
