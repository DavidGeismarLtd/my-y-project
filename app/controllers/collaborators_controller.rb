class CollaboratorsController < ApplicationController
  skip_for_modal_methods(%i[enrolled_in_learning_item])

  def create
    authorize :collaborator, :create?
    add_collaborator_to_organization!
    flash[:success] = I18n.t('collaborators_controller.create.success')
  rescue StandardError => e
    Sentry.capture_exception(e)
    flash[:error] = I18n.t('collaborators_controller.create.failure')
  ensure
    redirect_to organization_path(params[:organization_id])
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

  def enrolled_in_learning_item
    authorize organization
    @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
    @registrations = Registration.where(learning_item: @learning_item, organization: params[:organization_id])
    render_modal('organizations/collaborators/enrolled_in_learning_item')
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
      success: I18n.t(
        'organizations_controller.upload_collaborators.success_message'
      )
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
      csv_file: collaborators_import_params[:file],
      organization:
    )
  end

  def add_collaborator_to_organization!
    Organizations::CreateCollaboratorService.call(
      organization,
      collaborator_params.to_h
    )
  end

  def organization
    @organization ||= Organization.find(params[:organization_id])
  end

  def collaborators_import_params
    params.require(:collaborator_import)
          .permit(
            :file
          )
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
