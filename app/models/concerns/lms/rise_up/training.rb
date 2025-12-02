# frozen_string_literal: true

require 'open-uri'
module Lms
  module RiseUp
    # import/sync methods for programs
    module Training
      extend ActiveSupport::Concern
      class_methods do
        # TODO: check if this is actually doing what we want
        # if yest all LMSs should implement that ahah
        def upsert_from_rise_up(lms_training, account)
          attrs = {
            lms_id:   lms_training.id.to_s,           # normalize as String
            lms_name: lms_training.title,
            lms_data: lms_training,
            account_id: account.id
          }.merge(rise_up_translatable_attributes(lms_training, account))

          training = find_or_initialize_by(lms_id: lms_training.id.to_s, account_id: account.id)
          training.assign_attributes(attrs)
          training.save! # raises if invalid

          associate_partners(training, lms_training, account)
          training.reload
        end

        # Maps Rise Up translations onto per-locale columns.
        # - For each account language (e.g. "en", "fr"), we try:
        #   1) exact locale match ("en-US" == "en-us"),
        #   2) primary language match ("en" -> any "en-*"),
        #   3) fallback to the top-level/default language.
        # - yunoo_title_<code> comes from translation['title'] (or top-level title as a last resort)
        # - description_<code> comes from translation['description'] (or top-level description if available)
        def rise_up_translatable_attributes(lms_training, account)
          # Some Rise Up module payloads (or test doubles) might not expose
          # `translations` or `language`. Be defensive and fall back to the
          # top‑level attributes so we don't explode on NoMethodError.
          translations = []
          translations = Array(lms_training.translations) if lms_training.respond_to?(:translations)

          if lms_training.respond_to?(:language)
            top_lang = normalize_locale(lms_training.language)
          else
            top_lang = normalize_locale(I18n.locale)
          end

          Rails.logger.info("[RiseUp::Training] Building translatable attributes " \
                            "for training=#{lms_training.id} default_lang=#{top_lang} " \
                            "account_langs=#{account.available_languages_codes.inspect}")

          account.available_languages_codes.each_with_object({}) do |code, hash|
            want = normalize_locale(code)
            tr   = pick_translation_for(want, translations, top_lang)

            # Title: prefer translation title, then top-level title
            title = tr&.dig('title') || lms_training.title
            # Description: prefer translation description, then top-level description if present
            description = tr&.dig('description')
            description ||= lms_training.respond_to?(:description) ? lms_training.description : nil

            hash["yunoo_title_#{code}"] = title
            hash["description_#{code}"] = description

            Rails.logger.info("[RiseUp::Training] Mapped lang='#{code}' -> " \
                              "picked_lang='#{tr&.dig('language') || top_lang}' " \
                              "title_present=#{title.present?} description_present=#{description.present?}")
          end
        end

        # Choose the best translation for the requested language code.
        # Assumes `translations` is an array of hashes with string keys.
        def pick_translation_for(want, translations, top_lang)
          return nil if translations.blank?

          # 1) exact locale match
          exact = translations.find { |t| normalize_locale(t['language']) == want }
          if exact
            Rails.logger.debug("[RiseUp::Training] pick_translation_for want=#{want} -> exact=#{exact['language']}")
            return exact
          end

          # 2) primary language match (e.g., "en" -> any "en-*")
          want_prefix = want.split('-').first
          prefix = translations.find { |t| normalize_locale(t['language']).split('-').first == want_prefix }
          if prefix
            Rails.logger.debug("[RiseUp::Training] pick_translation_for want=#{want} -> primary=#{prefix['language']}")
            return prefix
          end

          # 3) fallback to the default (top-level) language
          top = translations.find { |t| normalize_locale(t['language']) == top_lang } ||
                translations.find { |t| normalize_locale(t['language']).split('-').first == top_lang.split('-').first }

          Rails.logger.debug("[RiseUp::Training] pick_translation_for want=#{want} -> fallback_to_top=#{top&.dig('language') || top_lang}")
          top
        end

        def normalize_locale(locale)
          locale.to_s.strip.tr('_', '-').downcase
        end

        def associate_partners(training, lms_training, account)
          partner_ids = lms_training.scopes.filter_map { |scope| scope['partner'] }.uniq

          # Delete associations that are no longer in the current scope.
          ::RiseUp::PartnersTraining.where(training_id: training.id, account_id: account.id)
            .where.not(partner_id: partner_ids.presence)
            .delete_all

          return if partner_ids.empty?

          partners = ::RiseUp::Partner.where(lms_id: partner_ids, account_id: account.id)
          return if partners.empty?

          partners.each do |partner|
            association = ::RiseUp::PartnersTraining.find_or_initialize_by(
              training_id: training.id,
              partner_id: partner.id,
              account_id: account.id
            )
            association.updated_at = Time.current
            association.save!
          end
        end  
      end
    end
  end
end
