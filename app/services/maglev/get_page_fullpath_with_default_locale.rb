# frozen_string_literal: true

require 'maglev/get_page_fullpath'

module Maglev
  # Get the full path of a page (locale + path).
  # It relies on the GetBaseUrl service to get the base url.
  class GetPageFullpathWithDefaultLocale < ::Maglev::GetPageFullpath
    protected

    def prefix_by_default_locale?
      true
    end
  end
end
