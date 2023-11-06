# frozen_string_literal: true

module Admin
  # Admin controller for user
  class OrganizationCreditsController < Admin::ApplicationController
    # Overwrite any of the RESTful controller actions to implement custom behavior
    # For example, you may want to send an email after a foo is updated.
    # def show
    #   # binding.pry
    # end

    def create
      ActiveRecord::Base.transaction do
        params[:organization_credit][:quantity].to_i.times do
          organization_credit = OrganizationCredit.new(resource_params)
          organization_credit.save!
        end
      end
    rescue ActiveRecord::RecordInvalid => e
      flash[:error] = e.message
    ensure
      redirect_to(
        admin_organization_path(params[:organization_credit][:organization_id]),
        notice: translate_with_resource('create.success')
      )
    end

    def new_resource
      resource_class.new(organization_id: params[:organization_id])
    end
  end
end
