# frozen_string_literal: true

module Lms
  module RiseUp
    module SessionGroup
      extend ActiveSupport::Concern
      def retrieve_from_lms
        account
          .lms_client
          .retrieve_session_group(lms_id)
      end

      def learners_from_lms
        account
          .lms_client
          .retrieve_session_group_subscriptions(idsessiongroup: lms_id)
      end

      def fully_booked_on_lms?
        session_group_from_lms = retrieve_from_lms
        return false unless session_group_from_lms.seats

        learners_from_lms.count >= session_group_from_lms.seats
      end

      def available_seats_on_lms?
        !fully_booked_on_lms?
      end

      class_methods do
        def upsert_from_rise_up(lms_session_group, account)
          existing_session_group = find_or_initialize_by(lms_id: lms_session_group.id, account_id: account.id)
          existing_session_group.lms_data = lms_session_group
          existing_session_group.available_seats_count = lms_session_group.seats
          existing_session_group.lms_name = lms_session_group.title
          training = ::RiseUp::Training.find_by(lms_id: lms_session_group.idtraining.to_s,
                                                account_id: account.id)
          if training
            existing_session_group.training = training
            existing_session_group.save!

            upsert_sessions(lms_session_group.sessions, account, existing_session_group)

            existing_session_group.update!(
              start_date: existing_session_group.sessions.minimum(:start_date),
              end_date: existing_session_group.sessions.maximum(:end_date)
            )
          else
            Sentry.capture_message(
              "RU Training #{lms_session_group.idtraining} not found for session group #{lms_session_group.id}",
              extra: { lms_session_group: }
            )
          end
        end

        def upsert_sessions(sessions, account, existing_session_group)
          sessions.each do |session|
            ::RiseUp::Session.upsert_from_rise_up(::RiseUp::ApiResource::Session.new(session), account)
            ::RiseUp::SessionsSessionGroup.create(
              session_group: existing_session_group,
              session: ::RiseUp::Session.find_by(lms_id: session['id'].to_s, account_id: account.id)
            )
          end
        end
      end
    end
  end
end
