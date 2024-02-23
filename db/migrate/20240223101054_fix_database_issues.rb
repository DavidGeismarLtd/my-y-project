class FixDatabaseIssues < ActiveRecord::Migration[7.0]
  def change
     # Add unique indexes
    #  add_index :three_sixty_learning_steps, [:lms_id, :account_id], unique: true, name: 'index_360_steps_on_lms_id_and_account_id'
    duplicates = ActiveRecord::Base.connection.execute(<<-SQL)
      SELECT identifier, account_id, COUNT(*)
      FROM testimonials
      GROUP BY identifier, account_id
      HAVING COUNT(*) > 1;
    SQL

    duplicates.each do |duplicate|
      testimonials_to_update = Testimonial
                                .where(identifier: duplicate['identifier'], account_id: duplicate['account_id'])
                                .order(created_at: :asc) # or any other order preference
                                .offset(1) # skip the first one to keep it unchanged

      testimonials_to_update.each_with_index do |testimonial, index|
        # Generate a new, presumably unique identifier. Adjust this logic as needed.
        testimonial.identifier = "#{testimonial.identifier}_#{index + 1}_#{Time.now.to_i}"
        testimonial.save(validate: false)
      end
    end
     add_index :testimonials, [:identifier, :account_id], unique: true
  end
end
