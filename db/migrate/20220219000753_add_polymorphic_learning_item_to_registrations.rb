class AddPolymorphicLearningItemToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :learning_item, polymorphic: true, index: true
    Registration.find_each do |registration|
      session = Session.find(registration.session_id)
      if session
        registration.learning_item = session
        registration.save(validate: false)
      end
    end
  end
end
