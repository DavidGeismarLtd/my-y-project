module Organizations
  module EnrollmentWizardSupport
    extend ActiveSupport::Concern
    include Organizations::ProductSupport
    included do
      helper_method(
        :organization
      )
    end
    def organization
      @organization ||= Organization.find(params[:organization_id])
    end
  end
end
