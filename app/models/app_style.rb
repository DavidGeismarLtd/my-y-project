# == Schema Information
#
# Table name: app_styles
#
#  id                             :bigint           not null, primary key
#  background_gradient_end        :string           default("#021B79")
#  background_gradient_start      :string           default("#0575E6")
#  base_text_color                :string           default("#140027")
#  btn_primary_background_color   :string           default("#4437C8")
#  btn_primary_text_color         :string           default("#FFFAFC")
#  btn_secondary_background_color :string           default("#140027")
#  btn_secondary_text_color       :string           default("#FFFAFC")
#  btn_tertiary_background_color  :string           default("#E61C1A")
#  btn_tertiary_text_color        :string           default("#FFFFFF")
#  callback_modal_background      :string           default("#0575e6")
#  callback_modal_text_color      :string           default("#FFFFFF")
#  font_css_rule                  :string           default("'Raleway', sans-serif;")
#  font_href                      :string           default("https://fonts.googleapis.com/css2?family=Raleway:wght@200;300;400;500;700;800;900&display=swap")
#  tag_background_color           :string           default("#FFD029")
#  tag_text_color                 :string           default("#140027")
#  text_color_on_gradient         :string           default("#FFFAFC")
#  created_at                     :datetime         not null
#  updated_at                     :datetime         not null
#  account_id                     :bigint           not null
#
# Indexes
#
#  index_app_styles_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class AppStyle < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  has_one_attached :app_logo, dependent: :detach
  has_one_attached :app_logo_footer, dependent: :detach
  has_one_attached :logo_1x1, dependent: :detach
  has_one_attached :app_favicon, dependent: :detach
  validate :check_record, on: :create # please not that validate in this case is singular
  validates :logo_1x1, content_type: %i[svg png], size: {
    less_than: 2.megabytes,
    message: I18n.t('activerecord.errors.models.file_size_to_big')
  }

  validates :app_logo_footer, content_type: %i[svg png], size: {
    less_than: 2.megabytes,
    message: I18n.t('activerecord.errors.models.file_size_to_big')
  }

  validates :app_logo, content_type: %i[svg png], size: {
    less_than: 2.megabytes,
    message: I18n.t('activerecord.errors.models.file_size_to_big')
  }
  after_save :reset_cache

  private

  def reset_cache
    Rails.cache.delete_matched("*views**accounts/#{account_id}*")
  end

  def check_record
    logger.debug "set_account account: #{account_id}"
    errors[:base] << 'Seulement un seul style possible' if AppStyle.exists?(account_id:)
  end
end
