# app/models/concerns/custom_field_support.rb
#
# CustomFieldSupport
# ==================
# This concern lets you access per-account, per-entity *custom fields* as if
# they were regular attributes on the model:
#
#   org.club_number           # reader (defined on-demand)
#   org.club_number = "1234"  # writer (persists via Yunoo::CustomFieldValue)
#
# The trick:
# - We normalize a *field key* from the definition's name (e.g. "Club d'affiliation"
#   or "club number" -> "club_number").
# - When a method like `club_number` or `club_number=` is called, we intercept it in
#   `method_missing`, resolve the matching CustomFieldDefinition (scoped by
#   account + entity_type), and then define *real* singleton methods (reader/writer)
#   on that instance so subsequent calls are fast and do not go through
#   `method_missing`.
# - We also implement `respond_to_missing?` so that reflection/IDE helpers, etc.
#   behave as expected.
#
# Safety:
# - We guard against name collisions by refusing to define methods that would
#   override existing readers/writers on the instance or class.
# - Values are stored in a `value:text` column; we serialize/deserialize by field
#   type (integer/float/boolean/date/datetime/string-like).
#
# Notes:
# - We keep a small, per-instance cache of resolved definitions to avoid repeated
#   SELECTs for the same field name.
# - Defining methods on the *instance* (singleton methods) is dev-reload friendly
#   and tenant-safe (each instance may map to a different account).
#
module CustomFieldSupport
  extend ActiveSupport::Concern
  included do
    has_many :custom_field_values, as: :entity, class_name: 'Yunoo::CustomFieldValue', dependent: :destroy
    has_many :custom_field_definitions, through: :custom_field_values, class_name: 'Yunoo::CustomFieldDefinition'
    accepts_nested_attributes_for :custom_field_values, allow_destroy: true
  end

  class_methods do
    def normalize_cf_key(name)
      name.to_s.parameterize(separator: "_").underscore
    end

    def cf_entity_type_key
      name.demodulize.underscore
    end
     # -------------------------------------------------------------------------
    # Query helpers
    # -------------------------------------------------------------------------

    # Usage:
    #   @account.organizations.where_custom_field(name: 'club_number', value: '111')
    #
    # Notes:
    # - Works through joins; DISTINCT avoids duplicates when multiple matches exist.
    # - Enforces definition.account_id = model.account_id to stay tenant-safe.
    def where_custom_field(name:, value:)
      normalized = normalize_cf_key(name)

      cfd_table = Yunoo::CustomFieldDefinition.table_name
      cfv_table = Yunoo::CustomFieldValue.table_name
      model_tbl = table_name

      serialized = serialize_cf_query_value(value)

      rel = joins(:custom_field_values, :custom_field_definitions)
            .where("#{cfd_table}.name = ? AND #{cfd_table}.entity_type = ?", normalized, cf_entity_type_key)
            .where("#{cfd_table}.account_id = #{model_tbl}.account_id")

      # Support NULL lookups as well
      rel = if serialized.nil?
              rel.where("#{cfv_table}.value IS NULL")
            else
              rel.where("#{cfv_table}.value = ?", serialized)
            end

      rel.distinct
    end

    # Usage:
    #   @account.organizations.find_by_custom_field(name: 'club_number', value: '111')
    def find_by_custom_field(name:, value:)
      where_custom_field(name: name, value: value).first
    end

        private

    # Minimal serialization for query values to match how you store them in `value:text`
    # (mirrors the idea of serialize_cf_value but without needing the definition).
    # - Booleans => "1"/"0"
    # - Date/Time/ActiveSupport::TimeWithZone => iso8601
    # - Numeric => to_s
    # - nil => nil (so we can query IS NULL)
    def serialize_cf_query_value(value)
      case value
      when nil
        nil
      when TrueClass, FalseClass
        value ? "1" : "0"
      when Date
        value.iso8601
      when Time
        value.iso8601
      when ActiveSupport::TimeWithZone
        value.iso8601
      when Numeric
        value.to_s
      else
        # If a caller already passes "true"/"false" etc., keep as-is.
        # You can choose to normalize "true"/"false" here if desired.
        value.to_s
      end
    end
  end
  

  def set_custom_field(name, value)
    definition = Yunoo::CustomFieldDefinition.find_by!(
      name: name,
      entity_type: self.class.name.demodulize.underscore,
      account_id: self.account_id
    )

    cfv = custom_field_values.find_or_initialize_by(custom_field_definition: definition)
    cfv.value = value
    cfv.save!
  end

   # ---------------------------------------------------------------------------
  # Dynamic READERS ONLY (no dynamic writers)
  # ---------------------------------------------------------------------------
  def method_missing(method_name, *args, &block)
    key = method_name.to_s
    return super if key.end_with?('=') # we are not providing dynamic setters
    if (definition = find_cf_definition(key)) && safe_to_define_reader?(key)
      define_cf_reader_for(definition)     # define a real reader on this instance
      return public_send(key)              # and dispatch to it immediately
    end

    super
  end

  def respond_to_missing?(method_name, include_private = false)
    key = method_name.to_s
    return false if key.end_with?('=')     # we don't claim to respond to writers
    !!find_cf_definition(key) || super
  end

  private

  # Cache resolved definitions by normalized key for this instance
  def cf_def_cache
    @cf_def_cache ||= {}
  end

  # Find definition for this account + entity type + field name (normalized)
  def find_cf_definition(name)
    normalized = self.class.normalize_cf_key(name)
    cf_def_cache[normalized] ||= Yunoo::CustomFieldDefinition.find_by(
      account_id: account_id,
      entity_type: self.class.cf_entity_type_key,
      name: normalized
    )
  end

  def find_cf_definition!(name)
    find_cf_definition(name) || raise(ActiveRecord::RecordNotFound, "Custom field #{name.inspect} not found")
  end

  # Don’t override an existing concrete method
  def safe_to_define_reader?(key)
    m  = key.to_sym
    sc = singleton_class

    # Only look at *actually defined* methods; ignore respond_to_missing?
    already_defined =
      sc.method_defined?(m) || sc.private_method_defined?(m) ||
      self.class.method_defined?(m) || self.class.private_method_defined?(m)

    !already_defined
  end

  # Define a per-instance reader that returns a typed value
  def define_cf_reader_for(definition)
    key = self.class.normalize_cf_key(definition.name)

    define_singleton_method(key) do
      # Try in-memory association first, then query if needed
      cfv = custom_field_values.find { |v| v.custom_field_definition_id == definition.id } ||
            custom_field_values.find_by(custom_field_definition_id: definition.id)
      raw = cfv&.value
      deserialize_cf_value(definition, raw)
    end
  end

  # --- (De)serialization between string storage and Ruby types ---

  def serialize_cf_value(definition, value)
    case definition.field_type
    when "integer"  then value.nil? ? nil : value.to_i.to_s
    when "float"    then value.nil? ? nil : value.to_f.to_s
    when "boolean"  then ActiveModel::Type::Boolean.new.cast(value) ? "1" : "0"
    when "date"     then value.is_a?(Date) ? value.iso8601 : value.to_s
    when "datetime" then value.respond_to?(:iso8601) ? value.iso8601 : value.to_s
    else value.to_s
    end
  end

  def deserialize_cf_value(definition, raw)
    return nil if raw.nil?
    case definition.field_type
    when "integer"  then raw.present? ? raw.to_i : nil
    when "float"    then raw.present? ? raw.to_f : nil
    when "boolean"  then ActiveModel::Type::Boolean.new.cast(raw)
    when "date"     then raw.present? ? (Date.parse(raw) rescue nil) : nil
    when "datetime" then raw.present? ? (Time.zone.parse(raw) rescue nil) : nil
    else raw
    end
  end
end
