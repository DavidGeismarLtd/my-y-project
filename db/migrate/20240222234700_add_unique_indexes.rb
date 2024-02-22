class AddUniqueIndexes < ActiveRecord::Migration[7.0]
  def change
       # ThreeSixtyLearning::Step
      #  add_index :three_sixty_learning_steps, [:lms_id, :account_id], unique: true, name: 'index_steps_on_lms_id_and_account_id'

       # ThreeSixtyLearning::CoursesProgram
       add_index :three_sixty_learning_courses_programs, [:course_id, :program_id], unique: true, name: 'index_courses_programs_on_course_id_and_program_id'
   
       # MagicForms::Form
       add_index :magic_forms_forms, [:name, :account_id], unique: true, name: 'index_forms_on_name_and_account_id'
   
       # Testimonial
      #  add_index :testimonials, [:identifier, :account_id], unique: true, name: 'index_testimonials_on_identifier_and_account_id'
   
       # Registration
      #  add_index :registrations, [:user_id, :learning_item_id, :learning_item_type, :access_status], unique: true, name: 'index_registrations_on_user_id_learning_item_id_type_status'
   
       # Page
       add_index :pages, [:name, :account_id], unique: true, name: 'index_pages_on_name_and_account_id'
   
       # LearningItemsSkill
       add_index :learning_items_skills, [:skill_id, :learning_item_id, :learning_item_type], unique: true, name: 'index_learning_items_skills_on_skill_id_item_id_type'
   
       # EditableField
       add_index :editable_fields, [:label, :page_id], unique: true, name: 'index_editable_fields_on_label_and_page_id'
   
       # AccountsLanguage
      #  add_index :accounts_languages, [:account_id, :is_default], unique: true, name: 'index_accounts_languages_on_account_id_and_is_default'
   
       # Account
       add_index :accounts, :name, unique: true, name: 'index_accounts_on_name'
   
       # Yunoo::Course
       add_index :yunoo_courses, [:identifier, :account_id], unique: true, name: 'index_courses_on_identifier_and_account_id'
   
       # Yunoo::Path
       add_index :yunoo_paths, [:identifier, :account_id], unique: true, name: 'index_paths_on_identifier_and_account_id'
   
       # Language
       add_index :languages, :name, unique: true, name: 'index_languages_on_name'
   
       # RiseUp::CustomField
       add_index :rise_up_custom_fields, [:lms_name, :account_id], unique: true, name: 'index_custom_fields_on_lms_name_and_account_id'
   
       # Moodle::Course
      #  add_index :moodle_courses, [:lms_id, :account_id], unique: true, name: 'index_moodle_courses_on_lms_id_and_account_id'
   
       # Yunoo::PathsStep self_ref (example, adjust based on actual table and column names)
       # This is an example. Replace `:paths_steps` and column names as needed.
      #  add_index :paths_steps, :self_ref_id, unique: true, name: 'index_paths_steps_on_self_ref_id'
  end
end
