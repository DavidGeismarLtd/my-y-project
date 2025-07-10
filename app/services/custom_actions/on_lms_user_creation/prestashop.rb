module CustomActions
  module OnLmsUserCreation
    class Prestashop < ApplicationService
      attr_accessor :user, :payment_transaction

      def initialize(user:, payment_transaction:)
        self.user = user
        self.payment_transaction = payment_transaction
      end

      def call
        return unless custom_fields_request_params.present?

        LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldsToUser.call(user:,
                                                                                  attributes: { values: custom_fields_request_params })
      end

      private

      def custom_fields_request_params
        return @custom_fields_request_params if @custom_fields_request_params

        @custom_fields_request_params = []
        if payment_transaction
          @custom_fields_request_params.push({
                                               'customFieldId' => '635fba48d112c8c20bf33165',
                                               'value' => payment_transaction.stripe_checkout_session['customer_details']['address']['country']
                                             })
        end
        if user.organizations.present?
          @custom_fields_request_params.push({
                                               'customFieldId' => '63ad4383113224a7ae404ddc',
                                               'value' => user.organizations.pluck(:name).join(', ')
                                             })
        end

        @custom_fields_request_params
      end
    end
  end
end
