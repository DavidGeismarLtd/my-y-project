# frozen_string_literal: true

module Admin
  # Admin controller for user
  class OrganizationCreditsController < Admin::ApplicationController
    def create
      ActiveRecord::Base.transaction do
        params[:organization_credit][:quantity].to_i.times do
          organization_credit = OrganizationCredit.new(resource_params)
          organization_credit.save!
        end
      end
      # send email to organization_owner to notify about the credit creation
      organization = Organization.find(params[:organization_credit][:organization_id])
      OrganizationMailer.with(
        organization: organization, 
        quantity: params[:organization_credit][:quantity], 
        kind: params[:organization_credit][:kind], 
        product_id: params[:organization_credit][:product_id]
      ).organization_credit_created.deliver_later
      flash[:notice] = translate_with_resource('create.success')
    rescue ActiveRecord::RecordInvalid => e
      flash[:error] = e.message
    ensure
      redirect_to(admin_organization_path(params[:organization_credit][:organization_id]))
    end

    def destroy
      organization_id = requested_resource.organization_id
      if requested_resource.destroy
        flash[:notice] = translate_with_resource('destroy.success')
      else
        flash[:error] = requested_resource.errors.full_messages.join('<br/>')
      end
      redirect_to admin_organization_path(organization_id)
    end

    def new_resource
      resource_class.new(organization_id: params[:organization_id])
    end
  end
end
