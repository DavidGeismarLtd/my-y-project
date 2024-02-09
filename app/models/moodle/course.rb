# == Schema Information
#
# Table name: moodle_courses
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  custom_fields         :jsonb
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE)
#  lifecycle             :string           default("live")
#  lms_data              :jsonb            not null
#  lms_name              :string
#  slug                  :string
#  start_date            :datetime
#  yunoo_title           :string
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  account_id            :bigint           not null
#  lms_id                :string
#
# Indexes
#
#  index_moodle_courses_on_account_id             (account_id)
#  index_moodle_courses_on_custom_fields          (custom_fields) USING gin
#  index_moodle_courses_on_lms_data               (lms_data) USING gin
#  index_moodle_courses_on_lms_id_and_account_id  (lms_id,account_id)
#  index_moodle_courses_on_slug_and_account_id    (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module Moodle
  class Course < ApplicationRecord
    extend FriendlyId
    include Lms::Moodle::Course
    include LearningItemSupport
    include SessionSupport
    store_accessor :lms_data, :lang, :enddate, :summary, :idnumber, :shortname, :displayname, :startdate
    # lms_data accessors
    has_many :authors_authorables, as: :authorable, dependent: :destroy, class_name: 'AuthorsAuthorable'
    has_many :authors, through: :authors_authorables, source: :author
    friendly_id :lms_name, use: :scoped, scope: :account_id

    # associations
    has_many :sections, class_name: 'Moodle::Section', dependent: :destroy, foreign_key: 'course_id'
    scope :visible, -> { where("lms_data ->> 'visible' = '1'") }
    def sessionable?
      false
    end

    # TODO: extract in concern for all productable ?
    def default_lms_image
      {}
    end

    def summary
      Nokogiri::HTML(lms_data['summary']).text
    end

    def self.maglev_fetch_courses(site:, keyword:, max_items:)
      # is this syntax correct?
      ActsAsTenant.current_tenant.moodle_courses.where(
        'lms_name ILIKE ?', "%#{keyword}%"
      ).limit(max_items)
    end

    def maglev_label
      displayname
    end

    def maglev_image
      Product::DEFAULT_IMG_COVER
    end

    def image_cover_url_with_fallbacks(_options = {})
      Product::DEFAULT_IMG_COVER
    end

    # Safely fetch a value of a custom field by its name
    def fetch_custom_field_value(field_name)
      # Fetch the custom fields array from the lms_data JSONB column
      custom_fields = lms_data['customfields']

      # Return nil immediately if custom_fields is nil or not an array
      return nil unless custom_fields.is_a?(Array)

      # Find the custom field hash
      custom_field = custom_fields.find { |field| field['shortname'] == field_name }

      # Return the value of the custom field, or nil if the custom field does not exist
      custom_field ? custom_field['value'] : nil
    end
  end
end
