module Lms
  module <%= @lms_name.classify %>
    module <%= name.classify %>
      extend ActiveSupport::Concern


      def retrieve_from_lms
        # method tor retrieve session_object from LMS
        account.lms_client.<%= name.underscore %>(lms_id)
      end

      def learners_from_lms
        # method to retrieve all the session object registered users
      end

      def fully_booked_on_lms?
        # session_from_lms = retrieve_from_lms
        # return false unless session_from_lms.hasUserLimit

        # return false unless session_from_lms.userLimit

        # learners_from_lms.count >= session_from_lms.userLimit
      end

      def available_seats_on_lms?
        !fully_booked_on_lms?
      end

      class_methods do
        def upsert_from_<%= @lms_name.underscore %>(lms_<%= name.underscore %>, account)

          <%= options[:belongs_to] %> = ::<%= @lms_name.classify %>::<%= options[:belongs_to].classify %>.find_by(
            lms_id: lms_<%= name.underscore %>.<%= options[:belongs_to].underscore %>_id.to_s,
            account_id: account.id
          )

          if <%= options[:belongs_to] %>
            upsert({
              start_date: lms_<%= name %>.start_date,
              end_date: lms_<%= name %>.end_date,
              lms_name: lms_<%= name %>.name,
              lms_id: lms_<%= name %>.id,
              lms_data: lms_<%= name %>,
              <%= options[:belongs_to] %>_id: <%= options[:belongs_to] %>.id,
              account_id: account.id
              }, 
              unique_by: %i[lms_id account_id]
            )
          else
            Sentry.capture_message(
              "No corresponding <%= options[:belongs_to] %> found for <%=  name.underscore  %>. lms_<%= name.underscore %>.id",
            )
          end
        end
      end
    end
  end
end
