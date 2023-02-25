class RenameAdministratorManager < ActiveRecord::Migration[6.0]
  def change
    # sql = "Select * from users where type = 'Administrator'"
    # admins = ActiveRecord::Base.connection.execute(sql).to_a
    # admins.each do |admin|
    #   update_sql = "Update users set type = 'Manager' where id = #{admin["id"]}"
    #   ActiveRecord::Base.connection.execute(update_sql)
    # end
  end
end
