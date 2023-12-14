module Seed
  class CreateTutorialProductService < ApplicationService
    attr_accessor :product_data, :account_id

    def initialize(product_data:, account_id:)
      self.product_data = product_data
      self.account_id = account_id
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
      product_data.merge!(
        account_id:,
        skill_ids:,
        author_id:
      )
      product_data.merge!(publication_status:)
      product = Product.new(product_data)
      # product.skip_sync_stripe = !sync_stripe
      # if sync_stripe
      #   product.stripe_test_price_id = nil
      #   product.stripe_live_price_id = nil
      #   product.stripe_test_product_id = nil
      #   product.stripe_live_product_id = nil
      # end

      # if with_lms_item
      #   lms_item_data = "Seed::#{account.lms_type.classify}::CreateProductLmsItemService".constantize.call(
      #     product: product
      #   )
      #   product_data.merge!(lms_item_data)
      # end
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
      attach_image(product, image_url)
    end

    def publication_status
      account.available_languages_codes.each_with_object({}) do |language_code, hash|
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

    def attach_image(product, image_cover_url)
      downloaded_image = URI.open(image_cover_url)
      product.send(:image_cover).attach(
        io: downloaded_image,
        filename: File.basename(URI.parse(image_cover_url).path),
        content_type: downloaded_image.content_type
      )
    rescue OpenURI::HTTPError => e
      Rails.logger.error("Error while attaching image to #{instance.class.name} with id #{instance.id}: #{image_cover_url} not found")
    end
  end
end
