module Seed
  class CreateProductService < ApplicationService
    attr_accessor :product_data, :account_id, :openai, :sync_stripe, :context, :industry

    def initialize(product_data:, account_id:, openai:, industry:, sync_stripe: false, context: nil)
      self.product_data = product_data
      self.account_id = account_id
      self.openai = openai
      self.sync_stripe = sync_stripe
      self.context = context
      self.industry = industry
    end

    def call
      product_data.symbolize_keys!
      image_url = product_data.delete(:image)
      author_id = author_id(product_data.delete(:author))
      skill_ids = skill_ids(product_data.delete(:skills))
      argument_ids = argument_ids(product_data.delete(:arguments))
      category_ids = category_ids(product_data.delete(:categories))
      frequently_asked_question_ids = frequently_asked_question_ids(product_data.delete(:frequently_asked_questions))
      testimonial_ids = testimonial_ids(product_data.delete(:testimonials))

      learning_item = fetch_learning_item(
        product_data.delete(:learning_item_type),
        product_data.delete(:learning_item_lms_id)
      )
      product_data.merge!(fetch_product_data_from_openai) if openai && context.present?
      product_data.merge!(
        account_id:,
        skill_ids:,
        author_id:,
        learning_item:
      )
      product = Product.new(product_data)
      product.skip_sync_stripe = !sync_stripe
      if sync_stripe
        product.stripe_test_price_id = nil
        product.stripe_live_price_id = nil
        product.stripe_test_product_id = nil
        product.stripe_live_product_id = nil
      end
      product.save!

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
      attach_image(product, image_url)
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

    def category_ids(categories)
      categories.map do |category|
        category.symbolize_keys!
        Category.find_by(identifier: category[:identifier], account_id:)&.id
      end.uniq.compact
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

    def fetch_product_data_from_openai
      # Define the futures
      description_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.description', context:, locale: :fr),
          language: :fr,
          max_character: 800
        )
      end

      description_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.description', context:, locale: :en),
          language: :en,
          max_character: 800
        )
      end

      yunoo_title_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.yunoo_title', context:, locale: :fr),
          max_character: 249,
          language: :fr
        )
      end

      yunoo_title_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.yunoo_title', context:, locale: :en),
          max_character: 249,
          language: :en
        )
      end

      short_description_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.short_description', context:, locale: :fr),
          max_character: 249,
          language: :fr
        )
      end

      short_description_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.short_description', context:, locale: :en),
          max_character: 249,
          language: :en
        )
      end

      goals_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.goals', context:, locale: :en),
          language: :en,
          max_character: 800
        )
      end

      goals_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.goals', context:, locale: :fr),
          language: :fr,
          max_character: 800
        )
      end

      prerequisites_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.prerequisites', context:, locale: :fr),
          language: :fr,
          max_character: 800
        )
      end

      prerequisites_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.prerequisites', context:, locale: :en),
          language: :en,
          max_character: 800
        )
      end

      headline_fr_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.headline', context:, locale: :fr),
          language: :fr,
          max_character: 249
        )
      end

      headline_en_future = Concurrent::Future.execute do
        OpenaiContentGenerationService.call(
          prompt: I18n.t('prompts.products.headline',
                         context:, locale: :en),
          language: :en,
          max_character: 249
        )
      end

      # Wait for all futures to complete and retrieve their values
      results = {
        description_fr: description_fr_future.value!,
        description_en: description_en_future.value!,
        yunoo_title_fr: yunoo_title_fr_future.value!,
        yunoo_title_en: yunoo_title_en_future.value!,
        short_description_fr: short_description_fr_future.value!,
        short_description_en: short_description_en_future.value!,
        goals_en: goals_en_future.value!,
        goals_fr: goals_fr_future.value!,
        prerequisites_fr: prerequisites_fr_future.value!,
        prerequisites_en: prerequisites_en_future.value!,
        headline_fr: headline_fr_future.value!,
        headline_en: headline_en_future.value!
      }

      if sync_stripe
        results.merge!(
          stripe_product_description: results[:short_description_en],
          stripe_product_name: results[:yunoo_title_en]
        )
      end

      results
    end

    def attach_image(product, image_cover_url)
      if industry && openai
        image_cover_url = Seed::ShutterstockImageService.call(
          topic: industry
        )
      end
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
