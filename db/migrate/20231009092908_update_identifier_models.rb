class UpdateIdentifierModels < ActiveRecord::Migration[7.0]
  def change
    Account.find_each do |account|
      account.arguments.find_each do |argument|
        if argument.identifier.nil?
          argument.identifier = argument.send("descrition_#{account.default_language_code}").parameterize
          argument.save!
        end
      end
      account.frequently_asked_questions.find_each do |faq|
        if faq.identifier.nil?
          faq.identifier = faq.send("yunoo_title_#{account.default_language_code}").parameterize
          faq.save!
        end
      end
      account.testimonials.find_each do |testimonial|
        if testimonial.identifier.nil?
          testimonial.identifier = testimonial.send("learner_title_#{account.default_language_code}").parameterize
          testimonial.save!
        end
      end
    end
    change_column_null :arguments, :identifier, false
    change_column_null :frequently_asked_questions, :identifier, false
    change_column_null :testimonials, :identifier, false

  end
end
