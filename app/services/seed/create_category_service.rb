module Seed
  class CreateCategoryService < CreateDependencyService
    def model_klass
      Category
    end

    def validate_data(data)
      data.merge({
                   slug: data[:slug],
                   name_fr: data[:name_fr][0..39],
                   name_en: data[:name_en][0..39],
                   description_fr: data[:description_fr][0..99],
                   description_en: data[:description_en][0..99]
                 })
    end

    def fetch_data_from_openai
      # Define the futures
      name_fr_future = if language_codes.include?(:fr)
                         Concurrent::Future.execute do
                           OpenaiContentGenerationService.call(
                             prompt: I18n.t('prompts.categories.name', context:, locale: :fr),
                             max_character: 39,
                             language: :fr,
                             truncate: false
                           )
                         end
                       end

      name_en_future = if language_codes.include?(:en)
                         Concurrent::Future.execute do
                           OpenaiContentGenerationService.call(
                             prompt: I18n.t('prompts.categories.name', context:, locale: :en),
                             max_character: 39,
                             language: :en,
                             truncate: false
                           )
                         end
                       end

      description_fr_future = if language_codes.include?(:fr)
                                Concurrent::Future.execute do
                                  OpenaiContentGenerationService.call(
                                    prompt: I18n.t('prompts.categories.description', context:, locale: :fr),
                                    max_character: 100,
                                    language: :fr,
                                    truncate: false
                                  )
                                end
                              end

      description_en_future = if language_codes.include?(:en)
                                Concurrent::Future.execute do
                                  OpenaiContentGenerationService.call(
                                    prompt: I18n.t('prompts.categories.description', context:, locale: :en),
                                    max_character: 100,
                                    language: :en,
                                    truncate: false
                                  )
                                end
                              end

      # Wait for all futures to complete and retrieve their values
      {
        name_fr: name_fr_future&.value!,
        name_en: name_en_future&.value!,
        description_fr: description_fr_future&.value!,
        description_en: description_en_future&.value!
      }
    end

    def identifier_attr
      :slug
    end

    def attach_image(instance, image_cover_url)
      if industry && shutterstock
        image_cover_url = Seed::ShutterstockImageService.call(
          topic: industry
        )
      end
      return if image_cover_url.blank?

      downloaded_image = URI.open(image_cover_url)
      instance.send(image_method).attach(
        io: downloaded_image,
        filename: File.basename(URI.parse(image_cover_url).path),
        content_type: downloaded_image.content_type
      )
    rescue OpenURI::HTTPError => e
      Rails.logger.error("Error while attaching image to #{instance.class.name} with id #{instance.id}: #{image_cover_url} not found")
    end
  end
end
