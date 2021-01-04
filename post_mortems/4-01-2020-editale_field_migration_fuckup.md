Post Mortem :
- modified config.yml for editables
- bundle exec rake editables:migrations:add_fields_or_pages is automatically ran
-  finds or create new page
- gets all fields and create them if they dont already exist
--> this step created the value_0 field that didnt exist previously
so at this point we have all the value_0 fields
- run rename_and_update_value_fields
- this script got page home and our_mission
- it updated the current value fields renaming them
value_1 -> value_0
value_2 -> value_1
so in the end  we got somewhere the right value_0 values but they got duplicated by the script basically

Why did this happen ?
- this happened because I first created a new field with a certain label
- then updated a preexisting field to match the same label

How to prevent that in the future ?

add a validation on update for editable fields
you cannot update a field that with the same label if there's already a field existing for this page that has this label
---> actually I had the validation but I removed validate when saving in the script --> major fuckup
