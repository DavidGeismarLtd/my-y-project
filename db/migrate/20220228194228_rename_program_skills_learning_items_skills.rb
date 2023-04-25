class RenameProgramSkillsLearningItemsSkills < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods

  def change
    add_reference :programs_skills, :learning_item, polymorphic: true, index: true
    # results = ActiveRecord::Base.connection.execute("select * from programs_skills ")
    # query=<<-SQL.squish
    #   UPDATE programs_skills
    #   SET learning_item_type = 'Program', learning_item_id ='?'
    #   WHERE id = '?'
    # SQL
    # results.each do |result|
    #   sql = sanitize_sql_array([
    #     query,
    #     result['program_id'],
    #     result['id']
    #   ])
    #    ActiveRecord::Base.connection.execute(sql)
    # end
    rename_table :programs_skills, :learning_items_skills
  end
end
# test
# LearningItemsSkill.where.not(learning_item_id: nil).count == LearningItemsSkill.count
