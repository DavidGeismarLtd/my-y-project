module Lms
  module Moodle
    class Course
      include ActiveModel::Model
      attr_accessor :id, :shortname, :categoryid, :categorysortorder, :fullname, :displayname, :idnumber, :summary,
                    :summaryformat, :format, :showgrades, :newsitems, :startdate, :enddate, :numsections, :maxbytes, :showreports, :visible, :groupmode, :groupmodeforce, :defaultgroupingid, :timecreated, :timemodified, :enablecompletion, :completionnotify, :lang, :forcetheme, :courseformatoptions, :showactivitydates, :showcompletionconditions, :hiddensections, :groupmode

      # def self.import
      #   moodle_courses_index.map { |course| new course }
      # end
      #
      # private_class_method def self.moodle_courses_index
      #   Moodle.moodle.courses.index
      # end
    end
  end
end
