class PolymorphicArguments < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods

  def change
    add_reference :arguments_programs, :argumentable, polymorphic: true, index: true

    # transfers all the data
    # this data migration can stay here because it does not reference any model
    # Is it the best way to update the data though
    # looping and querying
    # results = ActiveRecord::Base.connection.execute("select * from arguments_programs")
    #
    # query=<<-SQL.squish
    #   UPDATE arguments_programs
    #   SET argumentable_type = 'Program', argumentable_id ='?'
    #   WHERE argument_id = '?' AND program_id = '?'
    # SQL
    # results.each do |result|
    #   sql = sanitize_sql_array([
    #     query,
    #     result['program_id'],
    #     result['argument_id'],
    #     result['program_id'],
    #   ])
    #    ActiveRecord::Base.connection.execute(sql)
    # end
  end
end
