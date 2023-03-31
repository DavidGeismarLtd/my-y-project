bundle exec rake db:migrate
bundle exec rake editables:migrations:add_fields_or_pages
bundle exec rake cache:delete_keys
