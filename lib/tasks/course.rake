namespace :course do
  desc 'Reset db for development'
  task migrate_course_program_to_programs: :environment do
    CoursesProgram.find_each do |course_program|
      course = course_program.course
      account = course_program.account
      account.available_languages.each do |lang|
        Mobility.with_locale lang.code do
          course.yunoo_title = course_program.yunoo_title
          course.preview_video_url = course_program.preview_video_url
          course.save
        end
      end
    end
  end

  task cleanup: :environment do
    CoursesProgram.find_each do |cp|
      if cp.course.nil?
        cp.destroy
      end
    end
  end
end
