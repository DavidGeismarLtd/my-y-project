# frozen_string_literal: true

module Lms
  module RiseUp
    # import/sync methods for groups
    module Module
      extend ActiveSupport::Concern

      class_methods do
        def upsert_from_rise_up(lms_module, account)
          puts "[DEBUG] upsert_from_rise_up called with lms_module.id=#{lms_module.id}, account.id=#{account.id}"

          training = ::RiseUp::Training.find_by(lms_id: lms_module.idtraining, account_id: account.id)
          puts "[DEBUG] Found training: #{training&.id || 'nil'}"

          return unless training

          attrs = {
            lms_data: lms_module,
            lms_id: lms_module.id,
            lms_name: lms_module.title,
            rise_up_training_id: training.id,
            account_id: account.id,
            position: lms_module.position
          }.merge(rise_up_translatable_attributes(lms_module, account))

          puts "[DEBUG] Merged attrs keys: #{attrs.keys}"

          ru_module = find_or_initialize_by(lms_id: lms_module.id.to_s, account_id: account.id)
          puts "[DEBUG] Module #{ru_module.persisted? ? 'found' : 'initialized'}, id=#{ru_module.id}"

          ru_module.assign_attributes(attrs)
          puts "[DEBUG] About to save module with attrs assigned"

          ru_module.save!
          puts "[DEBUG] Module saved successfully, id=#{ru_module.id}"

          ru_module.reload
        end

        # Maps Rise Up translations onto per-locale columns.
        # - For each account language (e.g. "en", "fr"), we try:
        #   1) exact locale match ("en-US" == "en-us"),
        #   2) primary language match ("en" -> any "en-*"),
        #   3) fallback to the top-level/default language.
        # - yunoo_title_<code> comes from translation['title'] (or top-level title as a last resort)
        # - description_<code> comes from translation['description'] (or top-level description if available)
        def rise_up_translatable_attributes(lms_module, account)
          # Some Rise Up module payloads (or test doubles) might not expose
          # `translations` or `language`. Be defensive and fall back to the
          # top‑level attributes so we don't explode on NoMethodError.
          translations = []
          translations = Array(lms_module.translations) if lms_module.respond_to?(:translations)

          if lms_module.respond_to?(:language)
            top_lang = normalize_locale(lms_module.language)
          else
            top_lang = normalize_locale(I18n.locale)
          end

          Rails.logger.info("[RiseUp::Module] Building translatable attributes " \
                            "for module=#{lms_module.id} default_lang=#{top_lang} " \
                            "account_langs=#{account.available_languages_codes.inspect}")

          account.available_languages_codes.each_with_object({}) do |code, hash|
            want = normalize_locale(code)
            tr   = pick_translation_for(want, translations, top_lang)

            # Title: prefer translation title, then top-level title
            title = tr&.dig('title') || lms_module.title
            # Description: prefer translation description, then top-level description if present
            description = tr&.dig('description')
            description ||= lms_module.respond_to?(:description) ? lms_module.description : nil

            hash["yunoo_title_#{code}"] = title
            hash["description_#{code}"] = description

            Rails.logger.info("[RiseUp::Module] Mapped lang='#{code}' -> " \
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
            Rails.logger.debug("[RiseUp::Module] pick_translation_for want=#{want} -> exact=#{exact['language']}")
            return exact
          end

          # 2) primary language match (e.g., "en" -> any "en-*")
          want_prefix = want.split('-').first
          prefix = translations.find { |t| normalize_locale(t['language']).split('-').first == want_prefix }
          if prefix
            Rails.logger.debug("[RiseUp::Module] pick_translation_for want=#{want} -> primary=#{prefix['language']}")
            return prefix
          end

          # 3) fallback to the default (top-level) language
          top = translations.find { |t| normalize_locale(t['language']) == top_lang } ||
                translations.find { |t| normalize_locale(t['language']).split('-').first == top_lang.split('-').first }

          Rails.logger.debug("[RiseUp::Module] pick_translation_for want=#{want} -> fallback_to_top=#{top&.dig('language') || top_lang}")
          top
        end

        def normalize_locale(locale)
          locale.to_s.strip.tr('_', '-').downcase
        end
      end
    end
  end
end
