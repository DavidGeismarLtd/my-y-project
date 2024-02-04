class UpdateMoodleCourseSlugs < ActiveRecord::Migration[7.0]
  def up
    Moodle::Course.find_each do |course|
      course.slug = nil # Force friendly_id to regenerate the slug
      course.save! # This will trigger friendly_id to generate a new slug
    end
  end

  def down
    # If you want to remove slugs in a rollback, you can do so here.
    # Be cautious as this could affect existing URLs in use.
    Moodle::Course.update_all(slug: nil)
  end
end
