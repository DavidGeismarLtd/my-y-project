# app/dashboards/stat_dashboard.rb
require 'administrate/custom_dashboard'

class SyncDashboard < Administrate::CustomDashboard
  resource 'Syncs' # used by administrate in the views
end
