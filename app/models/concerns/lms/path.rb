# frozen_string_literal: true

require 'open-uri'
module Lms
  # import/sync methods for learning_paths
  module Path
    BASE_IMG_URL = 'https://app.360learning.com/api/medias/learning_path/template'
    extend ActiveSupport::Concern

    def default_image_config
      dimensions = default_image_dimensions
      return {} unless dimensions

      {
        url: default_image_url,
        width: dimensions[0],
        height: dimensions[1]
      }
    end

    def default_image_url
      "#{BASE_IMG_URL}/#{lms_data['_id']}?company=#{account.learning_company_id}"
    end

    def default_image_dimensions
      FastImage.size(default_image_url)
    end

    class_methods do
      def create_or_update_from_360(lms_learning_path, account_id)
        existing_learning_path = find_by(
          lms_id: lms_learning_path._id,
          account_id: account_id
        )
        if existing_learning_path
          existing_learning_path.assign_attributes(
            lms_title: lms_learning_path.name,
            lms_data: lms_learning_path,
            default_lms_image: existing_learning_path.default_image_config
          )
          existing_learning_path.save(validate: false)
        else
          create_from_360(lms_learning_path, account_id)
        end
      end

      def create_from_360(lms_learning_path, account_id)
        learning_path = new(
          lms_id: lms_learning_path._id,
          lms_data: lms_learning_path,
          lms_name: lms_learning_path.name,
          account_id: account_id
        )
        # learning_path.default_lms_image = learning_path.default_image_config
        learning_path.save!
      end

      def find_or_create_authors(lms_learning_path, account_id)
        lms_learning_path.authorsMail.each do |author_email|
          Author.find_or_create(
            email: author_email,
            account_id: account_id
          )
        end
      end
    end
  end
end
