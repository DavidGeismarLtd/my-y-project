# frozen_string_literal: true

require 'open-uri'
module Lms
  # import/sync methods for programs
  module Program
    BASE_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    extend ActiveSupport::Concern
    class_methods do
      def tenant(account_id)
        return Account.find(account_id) if account_id

        ActsAsTenant.current_tenant
      end

      def import_from_360(account_id = nil)
        ActsAsTenant.current_tenant = tenant(account_id) if account_id
        ActsAsTenant.current_tenant
                    .lms_client
                    .program_templates
      end

      def learning_company_id
        ActsAsTenant.current_tenant.global_config.learning_company_id
      end

      def create_or_update_from_360(lms_program)
        existing_zed_program = find_by_lms_id(lms_program._id)
        if existing_zed_program
          existing_zed_program.update_attribute('lms_data', lms_program)
        else
          create_from_360(lms_program)
        end
      end

      def create_from_360(lms_program)
        default_img_url = "#{BASE_IMG_URL}/#{lms_program._id}?company=#{learning_company_id}"
        program = new(
          title: lms_program.name,
          description: sanitize_description(lms_program.description),
          lms_data: lms_program,
          author_id: find_or_create_author(lms_program)&.id
        )
        dimensions = FastImage.size(default_img_url)
        program.default_lms_image = {
          url: default_img_url,
          width: dimensions[0],
          height: dimensions[1]
        }
        program.save!(context: :import)
        # begin
        #   lms_default_image = URI.open(
        #     "https://app.360learning.com/api/medias/program/template/#{lms_program._id}?company=#{learning_company_id}"
        #   )
        #   program.image_cover.attach(
        #     io: lms_default_image,
        #     filename: 'default'
        #   )
        # rescue Errno::ENOENT, SocketError => e
        #   binding.pry
        # end
      end

      def find_or_create_author(lms_program)
        author = Author.find_by_email(lms_program.author)
        return author if author

        Author.new(email: lms_program.author).tap do |a|
          a.save(validate: false)
        end
      end

      def find_by_lms_group_id(lms_group_id)
        lms_program_session = ActsAsTenant.current_tenant.lms_client.retrieve_group_program_sessions(lms_group_id).first
        return unless lms_program_session

        find_by_lms_id(lms_program_session.programTemplate)
      end

      def find_by_lms_id(lms_program_id)
        where(
          'lms_data @> ?',
          { _id: lms_program_id }.to_json
        ).first
      end

      def sanitize_description(lms_description)
        ActionView::Base.full_sanitizer.sanitize(lms_description)
      end
    end
  end
end
