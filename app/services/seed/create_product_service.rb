# Seed::CreateProductService.call(
#   product_data: Seed::FetchProductDataService.call(lms_type: 'rise_up', product_index: 0),
#   account_id: 80,
#   language_codes: ['en'],
#   sync_paystack: true,
# )
module Seed
  class CreateProductService < ApplicationService
    attr_accessor :product_data, :account_id, :openai, :sync_stripe, :sync_paystack, :context, :industry, :product_title,
                  :language_codes, :with_lms_item

    def initialize(product_data:, account_id:, language_codes:, openai: false, industry: nil, sync_paystack: false, sync_stripe: false, context: nil,
                   product_title: nil, with_lms_item: false)
      self.product_data = product_data
      self.account_id = account_id
      self.openai = openai
      self.sync_stripe = sync_stripe
      self.sync_paystack = sync_paystack
      self.context = context
      self.industry = industry
      self.product_title = product_title
      self.language_codes = language_codes.map(&:to_sym)
      self.with_lms_item = with_lms_item
    end

    def call
      # add logs
      Rails.logger.info("Creating product for account_id: #{account_id}")
      # log all details
      Rails.logger.info("Product data: #{product_data}")
      Rails.logger.info("Account id: #{account_id}")
      Rails.logger.info("Openai: #{openai}")
      Rails.logger.info("Sync stripe: #{sync_stripe}")
      Rails.logger.info("Context: #{context}")
      Rails.logger.info("Industry: #{industry}")
      Rails.logger.info("Product title: #{product_title}")
      Rails.logger.info("Language codes: #{language_codes}")
      Rails.logger.info("With lms item: #{with_lms_item}")
      product_data.symbolize_keys!
      image_url = product_data.delete(:image)
      author_id = author_id(product_data.delete(:author))
      skill_ids = skill_ids(product_data.delete(:skills))
      argument_ids = argument_ids(product_data.delete(:arguments))
      # we still need to delete categories FIXTHIS
      product_data.delete(:categories)
      frequently_asked_question_ids = frequently_asked_question_ids(product_data.delete(:frequently_asked_questions))
      testimonial_ids = testimonial_ids(product_data.delete(:testimonials))

      learning_item = if product_data[:learning_item_type]
                        fetch_learning_item(
                          product_data.delete(:learning_item_type),
                          product_data.delete(:learning_item_lms_id)
                        )
                      end
      product_data.merge!(fetch_product_data_from_openai) if openai && context.present?
      product_data.merge!(
        account_id:,
        skill_ids:,
        author_id:,
        learning_item:
      )
      product_data.merge!(publication_status:)
      # log product_data after all operations
      Rails.logger.info("Product data after all operations: #{product_data}")
      product = Product.new(product_data)
      product.skip_sync_stripe = !sync_stripe

      if sync_stripe || sync_paystack
        product.paystack_test_product_id = nil
        product.paystack_live_product_id = nil
        product.stripe_test_price_id = nil
        product.stripe_live_price_id = nil
        product.stripe_test_product_id = nil
        product.stripe_live_product_id = nil
      end

      product.save!

      product.recommended_products = account.products.sample(3)

      argument_ids.each do |argument_id|
        ArgumentsArgumentable.create!(
          argumentable_id: product.id,
          argumentable_type: 'Product',
          argument_id:
        )
      end
      frequently_asked_question_ids.each do |frequently_asked_question_id|
        FrequentlyAskedQuestionsProduct.create!(
          frequently_asked_question_id:,
          product_id: product.id,
          account_id:
        )
      end
      category_ids.each do |category_id|
        CategoriesProduct.create!(
          category_id:,
          product_id: product.id,
          account_id:
        )
      end
      testimonial_ids.each do |testimonial_id|
        ProductsTestimonial.create!(
          testimonial_id:,
          product_id: product.id,
          account_id:
        )
      end
      product
      CatalogsProduct.create(
        catalog: account.default_catalog,
        product:,
        account:
      )
      attach_image(product, image_url)
    end

    def publication_status
      language_codes.each_with_object({}) do |language_code, hash|
        hash[language_code] = true
      end
    end

    def account
      @account ||= Account.find(account_id)
    end

    def author_id(author)
      author.symbolize_keys!
      Author.find_by(email: author[:email], account_id:)&.id
    end

    def argument_ids(arguments)
      arguments.map do |argument|
        argument.symbolize_keys!
        Argument.find_by(identifier: argument[:identifier], account_id:)&.id
      end.uniq.compact
    end

    def category_ids
      # pick 3 category ids from this account
      account.categories.sample(3).map(&:id)
    end

    def frequently_asked_question_ids(frequently_asked_questions)
      frequently_asked_questions.map do |frequently_asked_question|
        frequently_asked_question.symbolize_keys!
        FrequentlyAskedQuestion.find_by(identifier: frequently_asked_question[:identifier], account_id:)&.id
      end.uniq.compact
    end

    def skill_ids(skills)
      skills.map do |skill|
        skill.symbolize_keys!
        Skill.find_by(identifier: skill[:identifier], account_id:)&.id
      end.uniq.compact
    end

    def testimonial_ids(testimonials)
      testimonials.map do |testimonial|
        testimonial.symbolize_keys!
        Testimonial.find_by(identifier: testimonial[:identifier], account_id:)&.id
      end.uniq.compact
    end

    def final_context(locale)
      if product_title
        product_title["yunoo_title_#{locale}".to_sym]
      else
        context
      end
    end

    def fetch_product_data_from_openai
      # Define the futures
      description_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.description', context: final_context(:fr), locale: :fr),
          language: :fr,
          max_character: 800
        )
      end

      description_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.description', context: final_context(:en), locale: :en),
          language: :en,
          max_character: 800
        )
      end

      yunoo_title_fr_future = if language_codes.include?(:fr) && product_title[:yunoo_title_fr].blank?
                                Concurrent::Future.execute do
                                  OpenaiContentGenerationService.call(
                                    prompt: I18n.t('prompts.products.yunoo_title', context: final_context(:fr),
                                                                                   locale: :fr),
                                    max_character: 249,
                                    language: :fr
                                  )
                                end
                              end

      yunoo_title_en_future = if language_codes.include?(:en) && product_title[:yunoo_title_en].blank?
                                Concurrent::Future.execute do
                                  OpenaiContentGenerationService.call(
                                    prompt: I18n.t('prompts.products.yunoo_title', context: final_context(:en),
                                                                                   locale: :en),
                                    max_character: 249,
                                    language: :en
                                  )
                                end
                              end

      short_description_fr_future = if language_codes.include?(:fr)
                                      Concurrent::Future.execute do
                                        OpenaiContentGenerationService.call(
                                          prompt: I18n.t('prompts.products.short_description',
                                                         context: final_context(:fr), locale: :fr),
                                          max_character: 249,
                                          language: :fr
                                        )
                                      end
                                    end

      short_description_en_future = if language_codes.include?(:en)
                                      Concurrent::Future.execute do
                                        OpenaiContentGenerationService.call(
                                          prompt: I18n.t('prompts.products.short_description',
                                                         context: final_context(:en), locale: :en),
                                          max_character: 249,
                                          language: :en
                                        )
                                      end
                                    end

      goals_en_future = if language_codes.include?(:en)
                          Concurrent::Future.execute do
                            OpenaiContentGenerationService.call(
                              prompt: I18n.t('prompts.products.goals', context: final_context(:en), locale: :en),
                              language: :en,
                              max_character: 800
                            )
                          end
                        end

      goals_fr_future = if language_codes.include?(:fr)
                          Concurrent::Future.execute do
                            OpenaiContentGenerationService.call(
                              prompt: I18n.t('prompts.products.goals', context: final_context(:fr), locale: :fr),
                              language: :fr,
                              max_character: 800
                            )
                          end
                        end

      prerequisites_fr_future = if language_codes.include?(:fr)
                                  Concurrent::Future.execute do
                                    OpenaiContentGenerationService.call(
                                      prompt: I18n.t('prompts.products.prerequisites', context: final_context(:fr),
                                                                                       locale: :fr),
                                      language: :fr,
                                      max_character: 800
                                    )
                                  end
                                end

      prerequisites_en_future = if language_codes.include?(:en)
                                  Concurrent::Future.execute do
                                    OpenaiContentGenerationService.call(
                                      prompt: I18n.t('prompts.products.prerequisites', context: final_context(:en),
                                                                                       locale: :en),
                                      language: :en,
                                      max_character: 800
                                    )
                                  end
                                end

      headline_fr_future = if language_codes.include?(:fr)
                             Concurrent::Future.execute do
                               OpenaiContentGenerationService.call(
                                 prompt: I18n.t('prompts.products.headline', context:, locale: :fr),
                                 language: :fr,
                                 max_character: 249
                               )
                             end
                           end

      headline_en_future = if language_codes.include?(:en)
                             Concurrent::Future.execute do
                               OpenaiContentGenerationService.call(
                                 prompt: I18n.t('prompts.products.headline',
                                                context:, locale: :en),
                                 language: :en,
                                 max_character: 249
                               )
                             end
                           end
      results = {
        description_fr: description_fr_future&.value!,
        description_en: description_en_future&.value!,
        yunoo_title_fr: product_title ? product_title[:yunoo_title_fr] : yunoo_title_fr_future&.value!,
        yunoo_title_en: product_title ? product_title[:yunoo_title_en] : yunoo_title_en_future&.value!,
        short_description_fr: short_description_fr_future&.value!,
        short_description_en: short_description_en_future&.value!,
        goals_en: goals_en_future&.value!,
        goals_fr: goals_fr_future&.value!,
        prerequisites_fr: prerequisites_fr_future&.value!,
        prerequisites_en: prerequisites_en_future&.value!,
        headline_fr: headline_fr_future&.value!,
        headline_en: headline_en_future&.value!,
        main_video_fr: main_youtube_video_embed_url_fr,
        main_video_en: main_youtube_video_embed_url_en
      }

      if sync_stripe
        if language_codes.include?(:en)
          stripe_product_description = results[:short_description_en]
          stripe_product_name = results[:yunoo_title_en]
        elsif language_codes.include?(:fr)
          stripe_product_description = results[:short_description_fr]
          stripe_product_name = results[:yunoo_title_fr]
        else
          raise 'Unsupported language'
        end
        results.merge!(
          stripe_product_description:,
          stripe_product_name:
        )
      end
      # log results
      Rails.logger.info("Results for product: #{results}")
      results
    end

    def main_youtube_video_embed_url_en
      @main_youtube_video_embed_url_en ||= if language_codes.include?(:en)
                                             generate_youtube_embed_url(youtube_query_en)
                                           end
    end

    def main_youtube_video_embed_url_fr
      @main_youtube_video_embed_url_fr ||= if language_codes.include?(:fr)
                                             generate_youtube_embed_url(youtube_query_fr)
                                           end
    end

    def generate_youtube_embed_url(query)
      videos = Yt::Collections::Videos.new
      search_results = videos.where(q: query, type: 'video').first(50)

      return unless search_results.any?

      video_id = search_results.sample.id
      "https://www.youtube.com/embed/#{video_id}"
    rescue Yt::Errors::Forbidden => e
      Sentry.capture_exception(e)
      nil
    end

    def youtube_query_fr
      "Cours complet sur#{product_title[:yunoo_title_fr]}"
    end

    def youtube_query_en
      "Full course on #{product_title[:yunoo_title_en]}"
    end

    def attach_image(product, image_cover_url)
      if industry && openai
        image_cover_url = Seed::ShutterstockImageService.call(
          topic: industry
        )
      end

      return unless image_cover_url

      downloaded_image = URI.open(image_cover_url)
      product.send(:image_cover).attach(
        io: downloaded_image,
        filename: File.basename(URI.parse(image_cover_url).path),
        content_type: downloaded_image.content_type
      )
    rescue OpenURI::HTTPError => e
      Rails.logger.error("Error while attaching image to #{instance.class.name} with id #{instance.id}: #{image_cover_url} not found")
    end

    def fetch_learning_item(learning_item_type, learning_item_lms_id)
      learning_item_type.constantize.find_by!(lms_id: learning_item_lms_id, account_id:)
    end
  end
end
