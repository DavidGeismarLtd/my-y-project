module Organizations
  module EnrollmentWizardSupport
    extend ActiveSupport::Concern
    include Organizations::ProductSupport
    included do
      skip_before_action :verify_authenticity_token
      before_action :prepend_view_paths
      layout false
      helper_method(
        :organization
      )
    end
    def organization
      @organization ||= Organization.find(params[:organization_id])
    end
  end
end
