class Prospect < ApplicationRecord
  include Sellsy

  before_create :create_sellsy_prospect

  has_many :opportunities, dependent: :destroy, foreign_key: :prospectable_id

  validates :sellsy_prospect_id, presence: true, on: :update
  validates :third_name, presence: true
  validates :third_type, presence: true
  validates :third_email, presence: true
  validates :contact_name, presence: true
  validates :contact_forename, presence: true
  validates :contact_email, presence: true

  private

  def sellsy_id_update?
    changed.include?('sellsy_prospect_id')
  end

  def create_sellsy_prospect
    self.sellsy_prospect_id = send_request(
      'Prospects.create',
      sellsy_prospect_params
    )['response']
  end

  def sellsy_prospect_params
    {
      third: third_params,
      contact: contact_params
    }
  end

  def third_params
    params = {}
    params[:name] = third_name
    params[:thirdType] = third_type
    params[:thirdEmail] = third_email
    params
  end

  def contact_params
    params = {}
    params[:name] = contact_name
    params[:forename] = contact_forename
    params[:email] = contact_email
    params[:mobile] = contact_mobile
    params[:tel] = contact_mobile
    params
  end
end
