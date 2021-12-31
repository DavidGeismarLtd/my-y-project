module ProgramSupport
  module AdminPresenters
    extend ActiveSupport::Concern

    class_methods do
      def self.present_publication_status_select
        Program.publication_statuses.reject { |pub_status| pub_status == 'upcoming' }.map do |k, _v|
          Translator.new(k) do |k|
            I18n.t "activerecord.attributes.program.publication_statuses.#{k}"
          end
        end
      end

      def self.present_session_subscription_modes_select
        Program.session_subscription_modes.map do |k, _v|
          Translator.new(k) do |k|
            I18n.t "activerecord.attributes.program.session_subscription_modes.#{k}"
          end
        end
      end
    end

    def present_publication_status
      I18n.t(
        "activerecord.attributes.program.publication_statuses.#{publication_status}"
      )
    end

    def present_session_subscription_mode
      I18n.t(
        "activerecord.attributes.program.session_subscription_modes.#{session_subscription_mode}"
      )
    end

    def open_for_registrations_session_presenter
      session = open_for_registrations_session
      return I18n.t('activerecord.attributes.program.no_available_open_session') unless session

      "#{I18n.t('views.sessions.from')} \
      #{Date.parse(session.startDate).strftime('%d/%m/%Y')} \
       #{I18n.t('views.sessions.to')} \
       #{Date.parse(session.endDate).strftime('%d/%m/%Y')}"
    end

    def present_active_product
      if active_product
        humanized_money_with_symbol(active_product.price)
      else
        'NA'
      end
    end
  end
end
