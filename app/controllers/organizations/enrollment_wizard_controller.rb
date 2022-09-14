# module Organizations
#   class EnrollmentWizardController < ApplicationController
#     include Organizations::RegisterCollaboratorJobs
#     include Organizations::ProductSupport
#     before_action :prepend_view_paths
#     helper_method(
#       :product,
#       :collaborators,
#       :learning_item,
#       :organization
#     )
#
#     def validate_assignations
#       authorize organization
#       render layout: false
#     end
#
#     def collaborators
#       @collaborators ||= organization
#                          .collaborators
#                          .without_registrations
#                          .or(
#                            organization
#                              .collaborators
#                              .without_registration_to_learning_item(learning_item)
#                          ).distinct
#     end
#
#     private
#
#     def future_sessions_with_available_seats
#       @future_sessions_with_available_seats ||= program.sessions_with_future_end_date.available_seats
#     end
#
#     def program
#       @program ||= product.program
#     end
#
#     def learning_item
#       @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
#     end
#
#     def organization
#       @organization ||= Organization.find(params[:organization_id])
#     end
#
#     def product
#       @product ||= Product.find(params[:product_id]).decorate
#     end
#   end
# end
