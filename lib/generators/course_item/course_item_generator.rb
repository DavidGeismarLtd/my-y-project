# module Generators

module CourseItem
  class CourseItemGenerator < Rails::Generators::NamedBase
    source_root File.expand_path('templates', __dir__)
    class_option :lms_name, type: :string, desc: "Name of the LMS"
    class_option :belongs_to, type: :string, desc: "The parent model the course item belongs to"

    def generate_files
      @lms_name = options[:lms_name]
      generate_model
      generate_factory
      generate_model_spec
      add_belongs_to_association_to_course_model
      add_course_content_class_to_learning_item_support
      generate_migration
      generate_concern
      update_learning_item_support 
      generate_html_view
    end

    private

    def generate_model
      template "model.rb", "app/models/#{@lms_name}/#{name.underscore}.rb"
    end

    def generate_factory
      template "factory.rb", "spec/factories/#{@lms_name}/#{name.underscore}.rb"
    end

    def add_belongs_to_association_to_course_model
      insert_into_file "app/models/#{@lms_name}/#{options[:belongs_to]}.rb", before: "# associations" do
        <<-RUBY
          has_many :#{name.underscore.pluralize}, class_name: "#{@lms_name.classify}::#{name.classify}", dependent: :destroy, foreign_key: "#{options[:belongs_to]}_id"
        RUBY
      end
    end

    def generate_model_spec
      template "model_spec.rb", "spec/models/#{@lms_name}/#{name.underscore}_spec.rb"
    end

    def generate_migration
      migration_name = "create_#{@lms_name.underscore}_#{name.underscore.pluralize}"
      template "migration.rb", "db/migrate/#{Time.now.utc.strftime('%Y%m%d%H%M%S')}_#{migration_name}.rb"
    end

    def generate_concern
      template "concern.rb", "app/models/concerns/lms/#{@lms_name}/#{name.underscore}.rb"
    end

    def update_learning_item_support
      insert_into_file "app/models/concerns/learning_item_support.rb", before: "# INSERT_NEW_COURSE_PRELOAD_ASSOCIATION" do
        <<-RUBY
        when '#{@lms_name.classify}::#{options[:belongs_to].classify}'
          { #{name.underscore.pluralize}: :string_translations }
        RUBY
      end    
      
      insert_into_file "app/models/concerns/learning_item_support.rb", before: "# INSERT_NEW_COURSE_CONTENT_ASSOCIATION" do
        <<-RUBY
        when '#{@lms_name.classify}::#{options[:belongs_to].classify}'
           #{name.underscore.pluralize}
        RUBY
      end
      # Code for the above three steps
    end

    def add_course_content_class_to_learning_item_support
      file = "app/models/concerns/learning_item_support.rb"
      insert_into_file file, before: "# INSERT_NEW_COURSE_CONTENT_CLASS" do
        <<-RUBY
        '#{options[:belongs_to].classify}',
        RUBY
      end
    end

    def generate_html_view
      template "course_content_item.html.erb", "app/views/#{@lms_name.underscore}/#{name.underscore.pluralize}/_#{name.underscore}.html.erb"
    end
    
  end
end
# end