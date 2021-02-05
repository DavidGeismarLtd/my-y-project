class Opportunity < ApplicationRecord
  extend Sellsy

  belongs_to :prospectable, polymorphic: true

  validates :prospectable, presence: true
  validates :linkedtype, presence: true
  validates :linkedtype, inclusion: { in: %w[third prospect] }
  validates :linkedid, presence: true
  validates :sourceid, presence: true
  validates :prospectable, presence: true
  validates :name, presence: true

  enum linkedtype: { client: 'third', prospect: 'prospect' }

  class << self
    def create_with_sellsy(params)
      opportunity = new(params)
      sellsy_opportunity_id = send_request(
        'Opportunities.create',
        {
          opportunity: opportunity.sellsy_opportunity_params
        }
      )['response']
      if sellsy_opportunity_id.present?
        opportunity.tap do |o|
          o.sellsy_opportunity_id = sellsy_opportunity_id
          o.save!
        end
      else
        raise Sellsy::CreationError, 'The opportunity could not be created'
      end
    end

    def fetch_sellsy_opportunity_current_ident
      response = send_request(
        'Opportunities.getCurrentIdent', {}
      )
      if response.present?
        response['response']
      else
        raise Sellsy::RetrievalError, 'could not find current opportunity intent'
      end
    end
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

  private

  def next_sellsy_opportunity_ident
    self.class.fetch_sellsy_opportunity_current_ident.succ
  end
end
