module Riseup
  class Training < ApplicationRecord
    # BASE_LMS_IMG_URL = 'https://app.360learning.com/api/medias/program/template'
    include Lms::RiseUp::Training
    # include SessionableSupport
  end
end
