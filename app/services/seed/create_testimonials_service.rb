module Seed
  class CreateTestimonialsService < ApplicationService
    attr_accessor :account

    def initialize(account:)
      self.account = account
    end

    def call
      testimonials_data.each do |product_data|
        create_product_from_data(product_data)
      end
    end

    private

    # we will need to associate
    # testimonials
    # arguments
    # frequently asked questions
    # authors
    # recommendations
    def create_product_from_data(product_data)
      # create the products
      product_data.merge!(account_id: account.id)
      learning_item_type = product_data.delete('learning_item_type')
      learning_item_lms_id = product_data.delete('learning_item_lms_id')
      image_cover_url = product_data.delete('image_cover')
      learning_item = learning_item_type.constantize.find_by(
        account_id: account.id,
        lms_id: learning_item_lms_id
      )
      translations = product_data.delete('translations')
      product = Product.new(product_data)
      product.learning_item = learning_item
      translations.each do |locale, translation_data|
        I18n.with_locale(locale) do
          translation_data.each do |key, value|
            product.send("#{key}=", value)
          end
        end
      end
      product.publication_status = account.available_languages_codes.each_with_object({}) do |lang_code, hash|
        hash[lang_code.to_s] = true
      end
      product.save!
      attach_image(product, image_cover_url)
    end

    def attach_image(product, image_cover_url)
      downloaded_image = URI.open(image_cover_url)
      product.image_cover.attach(
        io: downloaded_image,
        filename: File.basename(URI.parse(image_cover_url).path),
        content_type: downloaded_image.content_type
      )
    end

    def testimonials_data
      return @tesials_data if @tesials_data.present?

      # load the fixtures from the yml config file
      file_path = Rails.root.join('app', 'demo_data', account.lms_type, 'products.yml')
      @tesials_data = YAML.load_file(file_path)
    end
  end
end
