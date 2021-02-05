class Prospect < ApplicationRecord
  extend Sellsy
  after_initialize :ensure_third_name

  has_many :opportunities, dependent: :destroy, foreign_key: :prospectable_id

  validates :sellsy_prospect_id, presence: true
  validates :third_name, presence: true
  validates :third_type, presence: true
  validates :third_email, presence: true
  validates :contact_name, presence: true
  validates :contact_forename, presence: true
  validates :contact_email, presence: true

  class << self
    def create_with_sellsy(params)
      prospect = new(params)
      prospect.sellsy_prospect_id = send_request(
        'Prospects.create',
        prospect.sellsy_prospect_params
      )['response']
      if prospect.sellsy_prospect_id.present?
        prospect.tap do |p|
          p.save!
        end
      else
        raise Sellsy::CreationError, 'The prospect could not be created'
      end
    end
  end

  def sellsy_prospect_params
    {
      third: third_params,
      contact: contact_params
    }
  end

  def third_params
    {}.tap do |params|
      params[:name] = third_name
      params[:type] = third_type
      params[:email] = third_email
    end
  end

  def ensure_third_name
    return if third_name.present?

    self.third_name = "#{contact_forename} #{contact_name}"
  end

  def contact_params
    {}.tap do |params|
      params[:name] = contact_name
      params[:forename] = contact_forename
      params[:email] = contact_email
      params[:mobile] = contact_mobile
      params[:tel] = contact_mobile
    end
  end
end
