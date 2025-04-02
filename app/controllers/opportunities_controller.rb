# ONLY FOR DEBUGGING opportunity DESIGN
class OpportunitiesController < ApplicationController
  before_action :authenticate_user!
  # we need to find a way to reinject the billing details with errors into the opportunity form
  # in case of failures
  def create
    @opportunity = Opportunity.new(opportunity_params)
    @opportunity.user = current_user
    # authorize @opportunity
    if @opportunity.save
      OpportunityMailer.with(opportunity: @opportunity).new_opportunity_created.deliver_later
      # client = Hubspot::Client.new(access_token: ENV['HUBSPOT_ACCESS_TOKEN'])
      # deal_properties = {
      #   "dealname" => "RU CONTENT OPPORTUNITY #{@opportunity.id}",
      #   "number of items"   => "#{opportunity.line_items.count}"
      #   # Add any additional properties here
      # }

      # deal_input = Hubspot::Crm::Deals::SimplePublicObjectInput.new(properties: deal_properties)

      # created_deal = client.crm.deals.basic_api.create(simple_public_object_input: deal_input)

      # if @opportunity.user.hubspot_contact_id.present?
      #   client.crm.deals.associations_api.create(
      #     created_deal.id,
      #     "contacts",
      #     @opportunity.hubspot_contact_id,
      #     "deal_to_contact"  # association type; adjust if needed
      #   )
      # end

      redirect_to thank_you_path(opportunity_id: @opportunity.id)
    else
      redirect_to cart_path
    end
  end

  def show
    @opportunity = opportunity.find(params[:id])
  end

  private

  def opportunity_params
    params.require(:opportunity).permit(
      :billable_kind,
      :to_country,
      :to_first_name,
      :to_last_name,
      :to_email,
      :to_phone,
      :to_line_1,
      :to_line_2,
      :to_city,
      :to_postal_code,
      :to_country,
      :to_company_name,
      :to_tax_number,
      :to_contact_first_name,
      :to_contact_last_name,
      :to_contact_email,
      :to_contact_phone,
      :purchase_opportunity_number,
      data: {},  # This allows any key within `data` if `data` is already a Parameters object
      line_items_attributes: %i[id _destroy product_id quantity],
      line_items: %i[id _destroy product_id quantity]
    )
  end
end
