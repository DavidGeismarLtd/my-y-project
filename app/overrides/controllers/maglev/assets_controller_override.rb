# frozen_string_literal: true

Maglev::AssetsController.class_eval do
  include SkipTenantSetter
end
