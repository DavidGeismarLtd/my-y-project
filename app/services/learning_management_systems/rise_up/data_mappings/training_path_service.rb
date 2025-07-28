module LearningManagementSystems
  module RiseUp
    module DataMappings
      # now we can handle translations too
      class TrainingPathService < ApplicationService
        attr_accessor :lms_learning_path, :learning_item, :account

        def initialize(learning_item:)
          self.lms_learning_path  = learning_item.lms_data
          self.learning_item = learning_item
          self.account       = learning_item.account
          super()
        end

       
        def call
          {
            "yunoo_title_#{account.default_language_code}": lms_learning_path["title"],
            "description_#{account.default_language_code}": Nokogiri::HTML(lms_learning_path["description"]).text.strip,
          }
        end
      end
    end
  end
end
