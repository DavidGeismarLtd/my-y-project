class RenameEditableFromAboutToMission < ActiveRecord::Migration[6.0]
  def up
    about_page = Page.find_by(name: 'about')
    if about_page
      about_page.name = 'our_mission'
      about_page.save!
      about_fields = about_page.editable_fields.where("label ILIKE ?", "about_%")
      about_fields.each do |field|
        field.update!(label: field.label.sub('about_', 'mission_'))
      end
    end
  end
end
