module Seed
  class CreateDependencyService < ApplicationService
    attr_accessor :data, :openai, :context, :industry, :account_id, :sync_stripe, :sync_paystack, :shutterstock, :language_codes,
                  :data_folder

    def initialize(account_id:, data:, openai:, industry:, language_codes:, context: nil, sync_stripe: false, sync_paystack: false,
                   shutterstock: false, data_folder: 'demo_data')
      self.data = data
      self.openai = openai
      self.shutterstock = shutterstock
      self.context = context
      self.industry = industry
      self.account_id = account_id
      self.sync_stripe = sync_stripe
      self.sync_paystack = sync_paystack
      self.language_codes = language_codes
      self.data_folder = data_folder
    end

    def call
      data.symbolize_keys!
      # log info
      Rails.logger.info("Creating #{model_klass} for account_id: #{account_id} with data: #{data}")
      # log identifier
      Rails.logger.info("Identifier: #{data[identifier_attr]}")
      # log data identifier attr
      Rails.logger.info("Data identifier attr: #{data[identifier_attr]}")
      entity = model_klass.find_by(identifier_attr => data[identifier_attr], account_id:)
      return entity if entity.present?

      image_url = data.delete(:image) if data[:image].present?
      if openai && context.present?
        data.merge!(fetch_data_from_openai)
      else
        self.data = validate_data(data)
      end
      data.merge!(account_id:)
      entity = model_klass.new(data)

      entity.save!
      entity
      return unless image_url.present?

      attach_image(entity, image_url)
    end

    def openai_schema_fields
      raise NotImplementedError, 'Subclasses must define `openai_schema_fields`.'
    end

    def validate_data(data)
      raise NotImplementedError, 'Subclasses must define `validate_data`.'
    end

    def fetch_data_from_openai
      raise NotImplementedError, 'Subclasses must define `fetch_data_from_openai`.'
    end

    def model_klass
      raise NotImplementedError, 'Subclasses must define `model_klass`.'
    end

    def identifier_attr
      :identifier
    end

    def image_method
      :image
    end

    def attach_image(instance, image_url)
      downloaded_image = URI.open(image_url)
      instance.send(image_method).attach(
        io: downloaded_image,
        filename: File.basename(URI.parse(image_url).path),
        content_type: downloaded_image.content_type
      )
    rescue OpenURI::HTTPError => e
      Rails.logger.error("Error while attaching image to #{instance.class.name} with id #{instance.id}: #{image_url} not found")
    end
  end
end
