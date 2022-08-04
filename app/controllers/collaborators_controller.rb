class CollaboratorsController < ApplicationController
  def create
    add_collaborator_to_organization!
    flash[:success] = I18n.t('collaborators_controller.create.success')
  rescue StandardError
    flash[:error] = I18n.t('collaborators_controller.create.failure')
  ensure
    redirect_to organization_path(current_user.organization)
  end

  def upload_list
    authorize organization
    if import_collaborators_job.save
      async_import_collaborators_job
      successful_upload_redirect
    else
      failed_upload_redirect
    end
  end

  private

  def failed_upload_redirect
    redirect_to(
      organization_path(organization),
      error: I18n.t(
        'organizations_controller.upload_collaborators.error_message',
        errors: import_job.errors.full_messages.join(', ')
      )
    )
  end

  def successful_upload_redirect
    redirect_to(
      organization_path(organization),
      success: I18n.t('organizations_controller.upload_collaborators.success_message')
    )
  end

  def async_import_collaborators_job
    Organizations::CsvCollaboratorsImportJob.perform_later(
      import_collaborators_job.id,
      organization.id
    )
  end

  def import_collaborators_job
    @import_collaborators_job ||= current_user.import_jobs.build(
      csv_file: collaborator_import_param[:file],
      organization: organization
    )
  end

  def add_collaborator_to_organization!
    ActiveRecord::Base.transaction do
      collaborator.skip_password_validation = true
      collaborator.save!
      organization.collaborators << collaborator
      if organization.create_collaborator_on_lms_from_import
        collaborator.find_or_create_on_360(
          email: collaborator_params[:email],
          lastName: collaborator_params[:last_name],
          firstName: collaborator_params[:first_name]
        )
      end
    end
  end

  def organization
    @organization ||= Organization.find(params[:organization_id])
  end

  def collaborator
    # find_or_initialize_by
    return @collaborator if @collaborator

    @collaborator = Collaborator.find_by(email: collaborator_params[:email])

    return if @collaborator

    @collaborator = Collaborator.new(collaborator_params)

    @collaborator.lms_email = collaborator_params[:email]
    # check devise invitable
    # or generate true strong password
    # @collaborator.password = 'random' true random number

    @collaborator
  end

  def collaborator_params
    params.require(:collaborator)
          .permit(
            :first_name,
            :last_name,
            :email
          )
  end
end
