class String
  def arel_sql
    return Arel.sql(self)
  end
end
