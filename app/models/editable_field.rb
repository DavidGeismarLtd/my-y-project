# == Schema Information
#
# Table name: editable_fields
#
#  id         :bigint           not null, primary key
#  kind       :string
#  label      :string
#  value      :text
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  page_id    :bigint
#
# Indexes
#
#  index_editable_fields_on_account_id  (account_id)
#  index_editable_fields_on_page_id     (page_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (page_id => pages.id)
#
class EditableField < ApplicationRecord
  include Tenantable
  # associations
  belongs_to :page
  has_one_attached :image, dependent: :detach
  # translations
  translates :value, type: :text, fallback_proc: proc {
                                                   ActsAsTenant.current_tenant&.default_locale&.to_sym
                                                 }, ransack: false
  after_save :reset_cache
  # validations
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

  private

  def reset_cache
    page.save
  end
end
