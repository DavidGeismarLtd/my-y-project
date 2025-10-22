module Admin
  class OrganizationsController < Admin::ApplicationController
    include AdministrateExportable::Exporter
    helper_method :learners_count_select_values

    def new
      resource = new_resource
      authorize_resource(resource)
      @organization_form = OrganizationForm.new
      render locals: {
        page: Administrate::Page::Form.new(dashboard, resource)
      }
    end

    def create
      @organization_form = OrganizationForm.new(organization_form_params, nil)
      authorize_resource(@organization_form.organization)
      if @organization_form.save
        redirect_to(
          admin_organization_path(@organization_form.organization),
          notice: translate_with_resource('create.success')
        )
      else
        render :new, locals: {
          page: Administrate::Page::Form.new(dashboard, @organization_form)
        }, status: :unprocessable_entity
      end
    end

    def remove_organization_owner
      organization = Organization.find(params[:id])
      organization_owner = organization.organization_owner
      if organization_owner.destroy
        flash[:notice] = I18n.t('admin.organizations.remove_organization_owner.success')
        redirect_to admin_organization_path(organization)
      else
        render :new, locals: {
          page: Administrate::Page::Form.new(dashboard, resource)
        }, status: :unprocessable_entity
      end
    end

    def update
      if requested_resource.update(resource_params)
        if params[:organization][:collaborators_file]
          return failed_upload_redirect unless import_collaborators_job.save

          async_import_collaborators_job

        end
        redirect_to(
          [namespace, requested_resource],
          notice: translate_with_resource('update.success')
        )
      else
        render :edit, locals: {
          page: Administrate::Page::Form.new(dashboard, requested_resource)
        }, status: :unprocessable_entity
      end
    end

    def import_collaborators_job
      @import_collaborators_job ||= current_user.import_jobs.create(
        csv_file: params[:organization][:collaborators_file],
        organization_id: params[:id]
      )
    end

    def async_import_collaborators_job
      Organizations::CsvCollaboratorsImportJob.perform_later(
        import_collaborators_job.id,
        params[:id]
      )
    end

    def scoped_resource
      resource_class.where(lifecycle: 'live').order(created_at: :desc)
    end

    # shall we not just destroy them ?
    # def destroy
    #   if requested_resource.update(lifecycle: 'archived')
    #     flash[:notice] = translate_with_resource('destroy.success')
    #   else
    #     flash[:error] = requested_resource.errors.full_messages.join('<br/>')
    #   end
    #   redirect_to after_resource_destroyed_path(requested_resource)
    # end

    # Override this method to specify custom lookup behavior.
    # This will be used to set the resource for the `show`, `edit`, and `update`
    # actions.
    #
    # def find_resource(param)
    #   Foo.find_by!(slug: param)
    # end

    # The result of this lookup will be available as `requested_resource`

    # Override this if you have certain roles that require a subset
    # this will be used to set the records shown on the `index` action.

    # def valid_action?(name, resource = resource_class)
    #   %w[].exclude?(name.to_s) && super
    # end

    def setup_redirection
      params[:after_action_redirect] = admin_organization_path(
        id: params[:id],
        translation_locale: params[:translation_locale]
      )
    end

    def learners_count_select_values
      Ticket.learners_counts.keys.map do |key|
        [I18n.t("activerecord.attributes.ticket.learners_counts.#{key}"), key]
      end
    end

    def failed_upload_redirect
      redirect_to(
        admin_edit_organization_path(params[:id]),
        error: I18n.t(
          'organizations_controller.upload_collaborators.error_message',
          errors: import_collaborators_job.errors.full_messages.join(', ')
        )
      )
    end

    private

    def organization_form_params
      params
        .require(:organization_form)
        .permit(
          :name,
          :phone,
          :learners_count,
          :first_name,
          :last_name,
          :email,
          :catalog,
          :catalog_id
        )
    end
  end
end
