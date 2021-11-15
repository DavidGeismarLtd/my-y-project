if Rails.env.development? || Rails.env.test?
  ActiveRecordQueryTrace.enabled = true
  ActiveRecordQueryTrace.level = :app
  ActiveRecordQueryTrace.lines = 5
end
