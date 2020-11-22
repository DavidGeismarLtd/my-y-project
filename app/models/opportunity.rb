class Opportunity < ApplicationRecord
  include Sellsy

  before_create :create_sellsy_opportunity

  belongs_to :prospectable, polymorphic: true

  validates :prospectable, presence: true
  validates :linkedtype, presence: true
  validates :linkedtype, inclusion: { in: %w[third prospect] }
  validates :linkedid, presence: true
  validates :sourceid, presence: true
  validates :prospectable, presence: true
  validates :name, presence: true

  enum linkedtype: { client: 'third', prospect: 'prospect' }

  private

  def fetch_sellsy_opportunity_current_ident
    send_request(
      'Opportunities.getCurrentIdent',
      {
      }
    )['response']
  end

  def next_sellsy_opportunity_ident
    fetch_sellsy_opportunity_current_ident.succ
  end

  def create_sellsy_opportunity
    self.sellsy_opportunity_id = send_request(
      'Opportunities.create',
      {
        opportunity: sellsy_opportunity_params
      }
    )['response']
  end

  def sellsy_opportunity_params
    params = {}
    params[:linkedtype] = linkedtype
    params[:linkedid] = linkedid
    params[:ident] = next_sellsy_opportunity_ident
    params[:sourceid] = sourceid
    params[:dueDate] = due_date
    params[:name] = name
    params[:potential] = potential
    params[:funnelid] = funnelid
    params[:stepid] = stepid
    params[:proba] = proba
    params[:brief] = brief
    params[:stickyNote] = ''
    params[:tags] = ''
    params[:staffs] = staffs
    params[:contacts] = ''
    params
  end
end
