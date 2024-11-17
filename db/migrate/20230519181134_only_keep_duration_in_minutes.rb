class OnlyKeepDurationInMinutes < ActiveRecord::Migration[7.0]
  def change
    Product.find_each do |product|
      product.duration_in_minutes = (product.duration_in_minutes || 0) + (product.duration_in_hours || 0) * 60
      product.skip_sync_payment_processor = true
      product.save(validate: false)
    end
    remove_column :products, :duration_in_hours, :integer

    ThreeSixtyLearning::Course.find_each do |course|
      course.duration_in_minutes = (course.duration_in_minutes || 0) + (course.duration_in_hours || 0) * 60
      course.save(validate: false)
    end
    remove_column :three_sixty_learning_courses, :duration_in_hours, :integer

  end
end
