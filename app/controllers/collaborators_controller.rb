class CollaboratorsController < ApplicationController
  def create
    authorize Collaborator.new(organization_id: organization.id), :create?
    add_collaborator_to_organization!
    flash[:success] = I18n.t('collaborators_controller.create.success')
  rescue StandardError => e
    Sentry.capture_exception(e)
    flash[:error] = I18n.t('collaborators_controller.create.failure')
  ensure
    redirect_to organization_path(params[:organization_id])
  end

  def edit
    authorize Collaborator.find(params[:id])
    @collaborator = Collaborator.find(params[:id])
  end

  def update
    @collaborator = Collaborator.find(params[:id])
    authorize @collaborator
    if @collaborator.update(collaborator_params)
      flash[:success] = I18n.t('collaborators_controller.update.success')
      redirect_to organization_collaborator_path(I18n.locale, params[:organization_id], @collaborator)
    else
      flash[:error] = I18n.t('collaborators_controller.update.failure')
      render :edit
    end
  end

  def show
    @collaborator = Collaborator.find(params[:id])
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
        errors: import_collaborators_job.errors.full_messages.join(', ')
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
    Rails.logger.info "Starting async import job for collaborators"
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
            :email,
            :preferred_language,
            :avatar
          )
  end
end
