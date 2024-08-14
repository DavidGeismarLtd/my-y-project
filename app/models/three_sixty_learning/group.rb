# == Schema Information
#
# Table name: three_sixty_learning_groups
#
#  id         :bigint           not null, primary key
#  lifecycle  :string           default("live")
#  lms_data   :jsonb            not null
#  lms_name   :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_three_sixty_learning_groups_on_account_id             (account_id)
#  index_three_sixty_learning_groups_on_lms_data               (lms_data) USING gin
#  index_three_sixty_learning_groups_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#  index_tsl_groups_on_slug_and_account_id                     (slug,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
module ThreeSixtyLearning
  class Group < ApplicationRecord
    include Lms::LearningItemSupport
    include SkillsSupport
    include Lms::ThreeSixtyLearning::Group
    # associations
    has_many :group_items, dependent: :destroy, class_name: 'ThreeSixtyLearning::GroupItem', inverse_of: :group
    has_many :products, as: :learning_item, dependent: :destroy
    has_many :registrations, as: :learning_item, dependent: :destroy
    # lms accessors
    store_accessor :lms_data, :name, :_id, :parent, :public

    def fully_booked_on_lms?
      false
    end

    def available_seats_on_lms?
      true
    end

    def author
      nil
    end

    def short_yunoo_title
      lms_name.truncate(69)
    end

    def default_lms_image
      {}
    end

    def sessionable?
      false
    end

    def categories_for_gtm
      ''
    end
  end
end
