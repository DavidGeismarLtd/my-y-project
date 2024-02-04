# == Schema Information
#
# Table name: moodle_courses
#
#  id                    :bigint           not null, primary key
#  available_seats_count :integer
#  end_date              :datetime
#  fully_booked          :boolean          default(FALSE)
#  lifecycle             :string           default("live")
#  lms_data              :jsonb            not null
#  lms_name              :string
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
#  index_moodle_courses_on_lms_data               (lms_data) USING gin
#  index_moodle_courses_on_lms_id_and_account_id  (lms_id,account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module Moodle
  class Course < ApplicationRecord
    include Lms::Moodle::Course
    include LearningItemSupport
    include SessionSupport
    store_accessor :lms_data, :lang, :enddate, :summary, :idnumber, :shortname, :displayname, :startdate
    # lms_data accessors

    # associations
    has_many :sections, class_name: 'Moodle::Section', dependent: :destroy, foreign_key: 'course_id'

    def sessionable?
      false
    end

    # TODO: extract in concern for all productable ?
    def default_lms_image
      {}
    end

    def summary
      # extract only the text from the html
      # <p dir=\"ltr\" style=\"text-align:left;\">Retrouver nos pépites pharma, biotech et medical device 💎</p>
      Nokogiri::HTML(lms_data['summary']).text
    end

    def self.maglev_fetch_courses(site:, keyword:, max_items:)
      Mobility.with_locale(ActsAsTenant.current_tenant.default_language_code) do
        ActsAsTenant.current_tenant.moodle_courses.limit(max_items)
      end
    end

    def maglev_label
      displayname
    end

    def maglev_image
      nil
    end

    # Safely fetch a value of a custom field by its name
    def fetch_custom_field_value(field_name)
      # Fetch the custom fields array from the lms_data JSONB column
      custom_fields = lms_data['customfields']

      # Return nil immediately if custom_fields is nil or not an array
      return nil unless custom_fields.is_a?(Array)

      # Find the custom field hash
      custom_field = custom_fields.find { |field| field['name'] == field_name }

      # Return the value of the custom field, or nil if the custom field does not exist
      custom_field ? custom_field['value'] : nil
    end
  end
end
