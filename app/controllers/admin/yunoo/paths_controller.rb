module Admin
  module Yunoo
    class PathsController < Admin::ApplicationController
      # Overwrite any of the RESTful controller actions to implement custom behavior
      # For example, you may want to send an email after a foo is updated.
      #
      def create
        Mobility.with_locale @translation_locale do
          path = ::Yunoo::Path.new(path_params.except(:course_ids, :skill_ids))
          if path.save
            create_paths_steps(path, path_params[:course_ids])
            create_learning_items_skills(path, path_params[:skill_ids])
            redirect_to [namespace, path], notice: 'Path created successfully.'
          else
            render :new, locals: {
              page: Administrate::Page::Form.new(dashboard, path)
            }
          end
        end
      end

      def update
        Mobility.with_locale @translation_locale do
          path = find_resource(params[:id])
          if path.update(path_params.except(:course_ids, :skill_ids))
            update_paths_steps(path, path_params[:course_ids])
            update_learning_items_skills(path, path_params[:skill_ids])
            redirect_to [namespace, path], notice: 'Path updated successfully.'
          else
            render :edit, locals: {
              page: Administrate::Page::Form.new(dashboard, path)
            }
          end
        end
      end

      private

      def create_paths_steps(path, course_ids)
        course_ids.each_with_index do |course_id, index|
          next if course_id.blank?

          path.paths_steps.create(step: ::Yunoo::Course.find(course_id), position: index)
        end
      end

      def create_learning_items_skills(path, skill_ids)
        skill_ids.each_with_index do |skill_id, _index|
          next if skill_id.blank?

          path.learning_items_skills.create(skill: ::Skill.find(skill_id))
        end
      end

      def update_learning_items_skills(path, skill_ids)
        # Clear existing steps if course_ids is empty or nil
        if skill_ids.blank?
          path.skills.destroy_all
          return
        end

        # Update existing steps and create new ones if necessary
        skill_ids.each_with_index do |skill_id, _index|
          next if skill_id.blank?

          learning_items_skill = path.learning_items_skills.find_or_initialize_by(skill: ::Skill.find(skill_id))
          learning_items_skill.save
        end

        # Remove any steps that are no longer included
        path.learning_items_skills.where.not(skill_id: skill_ids).destroy_all
      end

      def update_paths_steps(path, course_ids)
        # Clear existing steps if course_ids is empty or nil
        if course_ids.blank?
          path.paths_steps.destroy_all
          return
        end

        # Update existing steps and create new ones if necessary
        course_ids.each_with_index do |course_id, index|
          next if course_id.blank?

          step = path.paths_steps.find_or_initialize_by(step: ::Yunoo::Course.find(course_id))
          step.position = index
          step.save
        end

        # Remove any steps that are no longer included
        path.paths_steps.where.not(step_id: course_ids).destroy_all
      end

      def path_params
        params.require(:yunoo_path).permit(:name_fr, :description_fr, :name_en, :description_en, :identifier,
                                           course_ids: [], skill_ids: [])
      end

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
      #
      # def scoped_resource
      #   if current_user.super_admin?
      #     resource_class
      #   else
      #     resource_class.with_less_stuff
      #   end
      # end

      # Override `resource_params` if you want to transform the submitted
      # data before it's persisted. For example, the following would turn all
      # empty values into nil values. It uses other APIs such as `resource_class`
      # and `dashboard`:
      #
      # def resource_params
      #   params.require(resource_class.model_name.param_key).
      #     permit(dashboard.permitted_attributes).
      #     transform_values { |value| value == "" ? nil : value }
      # end

      # See https://administrate-prototype.herokuapp.com/customizing_controller_actions
      # for more information
    end
  end
end
