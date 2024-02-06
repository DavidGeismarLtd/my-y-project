module Maglev::LifecycleHelper
  def lifecycle_new_courses
    @lifecycle_new_courses ||= Moodle::Course.where.not("lms_data -> 'customfields' @> ?",
                                                        [{ shortname: 'new', value: nil }].to_json)
  end

  def lifecycle_visible_courses
    @lifecycle_visible_courses ||= Moodle::Course.where("lms_data ->> 'visible' = '1'")
  end

  def lifecycle_product
    @lifecycle_product ||= Product.find_by(slug: 'abonnement-lifecycle')
  end
end
