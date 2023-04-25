class AddPolymorphicLearningItemToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :learning_item, polymorphic: true, index: true

    # this migration can be kept here
    # model Registration is still present in the app
    # model Session is still present in the app
    # How to test ?
    # At the moment all registrations should be associated to a session
    # After this all registrations should be associated to a learning_item of type Session
    # learning_item_id should be equal to session_id
    # Registration.find_each do |registration|
    #   session = Session.find(registration.session_id)
    #   if session
    #     registration.learning_item = session
    #     registration.save(validate: false)
    #   end
    # end
  end
end
