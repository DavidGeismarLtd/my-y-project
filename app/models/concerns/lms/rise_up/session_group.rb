# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for programs
    module SessionGroup
      extend ActiveSupport::Concern
      #
      # def lms_access_url
      #   tenant_lms_base_url = ActsAsTenant.current_tenant.global_config.three_sixty_learning_base_url
      #   lms_base_url = 'https://app.360learning.com/'
      #   lms_base_url = tenant_lms_base_url if tenant_lms_base_url.present?
      #
      #   "#{lms_base_url}session/#{_id}/home"
      # end

      # def retrieve_from_lms
      #   account
      #     .lms_client
      #     .get_session(_id)
      # end

      # def learners_from_lms
      #   account
      #     .lms_client
      #     .retrieve_program_session_users(_id)
      # end

      # def fully_booked_on_lms?
      #   session_from_lms = retrieve_from_lms
      #   return false unless session_from_lms.hasUserLimit
      #
      #   return false unless session_from_lms.userLimit
      #
      #   learners_from_lms.count >= session_from_lms.userLimit
      # end
      #
      # def available_seats_on_lms?
      #   !fully_booked_on_lms?
      # end
      def retrieve_from_lms
        account
          .lms_client
          .get_session_group(lms_id)
      end

      def learners_from_lms
        account
          .lms_client
          .retrieve_session_group_subscriptions(id)
      end

      class_methods do
        def create_or_update_from_rise_up(lms_session_group, account_id)
          existing_session_group = find_by(
            lms_id: lms_session_group.id,
            account_id:
          )
          if existing_session_group
            existing_session_group.lms_data = lms_session_group
            existing_session_group.save(validate: false)
          else
            create_from_rise_up(lms_session_group, account_id)
          end
          create_or_update_sessions(
            lms_session_group.sessions,
            account_id,
            find_by_lms_id(lms_session_group.id)
          )
          # binding.pry
          session_group = find_by(lms_id: lms_session_group.id)
          session_group.update(
            start_date: existing_session_group.sessions.minimum(:start_date).start_date,
            end_date: existing_session_group.sessions.maximum(:end_date).end_date
          )
        end

        def create_or_update_sessions(sessions, account_id, existing_session_group)
          sessions.map do |session|
            ::RiseUp::Session.create_or_update_from_rise_up(
              ::RiseUp::ApiResource::Session.new(session),
              account_id
            )
            ::RiseUp::SessionsSessionGroup.create(
              session_group: existing_session_group,
              session: ::RiseUp::Session.find_by_lms_id(session['id'])
            )
          end
        end

        def create_from_rise_up(lms_session_group, account_id)
          create(
            available_seats_count: lms_session_group.seats,
            lms_id: lms_session_group.id,
            lms_data: lms_session_group,
            training: ::RiseUp::Training.find_by(
              lms_id: lms_session_group.idtraining,
              account_id:
            ),
            account_id:
          )
        end
      end
    end
  end
end
