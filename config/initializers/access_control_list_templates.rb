class AccessControlListTemplates
  def self.account_owner_level
    YAML.load_file('config/acl_template.yml')
  end
end