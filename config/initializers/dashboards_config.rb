# frozen_string_literal: true

# hold fields config for dashboard
class DashboardsConfig
  include Singleton
  attr_accessor :entries

  def self.add(dashboard_name, config)
    instance.add dashboard_name, config
    self
  end

  def add(dashboard_name, config)
    entries[dashboard_name] = config
  end

  def find_by_name(dashboard_name)
    entries[dashboard_name]
  end

  def initialize
    self.entries = {}.with_indifferent_access
  end
end


path = Rails.root.join('app', 'dashboards', 'fields', "program.yml")
file = File.read(path)
attributes = YAML.safe_load(file)

DashboardsConfig
  .add(:program, attributes)
