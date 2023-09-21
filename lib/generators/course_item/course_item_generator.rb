module CourseItem
  class CourseItemGenerator < Rails::Generators::NamedBase
    source_root File.expand_path('templates', __dir__)
    class_option :lms_name, type: :string, desc: "Name of the LMS"
    class_option :belongs_to, type: :string, desc: "The parent model the course item belongs to"

    def generate_files
      @lms_name = options[:lms_name]
      generate_model
      generate_migration
      generate_concern
      update_learning_item_support 
      generate_html_view
    end

    private

    def generate_model
      template "model.rb", "app/models/#{@lms_name}/#{name.underscore}.rb"
    end

    def generate_migration
      migration_name = "create_#{@lms_name.underscore}_#{name.underscore.pluralize}"
      template "migration.rb", "db/migrate/#{Time.now.utc.strftime('%Y%m%d%H%M%S')}_#{migration_name}.rb"
    end

    def generate_concern
      template "concern.rb", "app/models/concerns/lms/#{@lms_name}/#{name.underscore}.rb"
    end

    def update_learning_item_support
      insert_into_file "models/concerns/learning_item_support.rb", after: "CanvasInstructure::Course\n" do
        "    #{options[:belongs_to].classify}::#{name.classify}\n"
      end

      insert_into_file "models/concerns/learning_item_support.rb", before: "end\n" do
        <<-RUBY
        when '#{options[:belongs_to].classify}::#{name.classify}'
          #{name.underscore.pluralize}
        RUBY
      end
      
      
      insert_into_file "models/concerns/learning_item_support.rb", before: "else\n      {}\n" do
        <<-RUBY
        when '#{options[:belongs_to].classify}::#{name.classify}'
          { #{name.underscore.pluralize}: :string_translations }
        RUBY
      end
      
      
      # Code for the above three steps
    end

    def generate_html_view
      template "course_content_item.html.erb", "app/views/#{@lms_name.underscore}/#{@item_name.underscore.pluralize}/_#{@item_name.underscore}.html.erb"
    end
    
  end
end
