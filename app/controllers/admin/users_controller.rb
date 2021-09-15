# frozen_string_literal: true

module Admin
  # Administration for users
  class UsersController < Admin::SuperAdminBaseController
    helper_method :polymorphic_path

    def scoped_resource
      ActsAsTenant.without_tenant do
        User.all
      end
    end

    # WIP
    def polymorphic_path(array, opts = {})
      puts "array #{array.size}"
      puts array
      puts "opts #{opts}"

      _namespace = array.first
      resource = array.last

      admin_user_path(resource)
    end
  end
end
