
<!-- happening in app/controllers/concerns/tenant_setter.rb:20:in `set_current_tenant_by_subdomain_and_domain' -->
 Account Load (0.3ms)  
<!-- loading account -->
 SELECT "accounts".* FROM "accounts"
 WHERE "accounts"."domain" = $1 AND "accounts"."subdomain" = $2 LIMIT $3  
 [["domain", "lvh.me"], ["subdomain", "demo"], ["LIMIT", 1]]

<!-- loading shop -->
Shop Load (0.2ms)  
SELECT "shops".* FROM "shops"
WHERE "shops"."account_id" = $1

<!-- loading global config -->
GlobalConfig Load (0.3ms)  
SELECT "global_configs".* FROM "global_configs"
WHERE "global_configs"."account_id" = $1  
[["account_id", 28]]

<!-- loading global config languages -->
GlobalConfigsLanguage Load (0.2ms)  
SELECT "global_configs_languages".* FROM "global_configs_languages"
WHERE "global_configs_languages"."global_config_id" = $1  
[["global_config_id", 23]]

<!-- loading languages -->
Language Load (0.2ms)  
SELECT "languages".* FROM "languages"
WHERE "languages"."id"
IN ($1, $2)  [["id", 2], ["id", 1]]

AppStyle Load (0.2ms)  
SELECT "app_styles".*
FROM "app_styles"
WHERE "app_styles"."account_id" = $1  
[["account_id", 28]]


ActiveStorage::Attachment Load (0.2ms)  
SELECT "active_storage_attachments".*
FROM "active_storage_attachments"
WHERE "active_storage_attachments"."record_type" = $1
AND "active_storage_attachments"."name" = $2
AND "active_storage_attachments"."record_id" = $3  
[["record_type", "AppStyle"], ["name", "app_logo"], ["record_id", 28]]

ActiveStorage::Blob Load (0.1ms)  
SELECT "active_storage_blobs".*
FROM "active_storage_blobs"
WHERE "active_storage_blobs"."id" = $1  [["id", 496]]


ActiveStorage::Attachment Load (0.2ms)  
SELECT "active_storage_attachments".*
FROM "active_storage_attachments"
WHERE "active_storage_attachments"."record_type" = $1
AND "active_storage_attachments"."name" = $2
AND "active_storage_attachments"."record_id" = $3  
[["record_type", "AppStyle"], ["name", "app_favicon"], ["record_id", 28]]


ActiveStorage::Blob Load (0.1ms)  
SELECT "active_storage_blobs".*
FROM "active_storage_blobs"
WHERE "active_storage_blobs"."id" = $1  
[["id", 164]]


ActiveStorage::Attachment Load (0.1ms)  
SELECT "active_storage_attachments".*
FROM "active_storage_attachments"
WHERE "active_storage_attachments"."record_type" = $1
AND "active_storage_attachments"."name" = $2
AND "active_storage_attachments"."record_id" = $3  
[["record_type", "AppStyle"], ["name", "app_logo_footer"], ["record_id", 28]]

ActiveStorage::Blob Load (0.1ms)  
SELECT "active_storage_blobs".*
FROM "active_storage_blobs"
WHERE "active_storage_blobs"."id" = $1  
[["id", 163]]


<!-- app/models/global_config.rb:62:in `available_languages_codes' -->
SELECT "languages"."code"
FROM "languages"
INNER JOIN "global_configs_languages"
ON "languages"."id" = "global_configs_languages"."language_id"
WHERE "global_configs_languages"."global_config_id" = $1  [["global_config_id", 23]]


<!-- app/controllers/application_controller.rb:80:in `set_global_editables' -->
Page Load (0.1ms)  
SELECT "pages".* FROM "pages"
WHERE "pages"."account_id" = $1
AND "pages"."name" = $2 LIMIT $3  [
["account_id", 28], ["name", "all"], ["LIMIT", 1]]


CACHE  (0.0ms)  
SELECT COUNT(*) FROM "languages"
INNER JOIN "global_configs_languages"
ON "languages"."id" = "global_configs_languages"."language_id"
WHERE "global_configs_languages"."global_config_id" = $1  [["global_config_id", 23]]
 ↳ app/views/shared/_header.html.erb:54

 Language Load (0.2ms)  
 SELECT "languages".* FROM "languages"
  WHERE "languages"."code" = $1 LIMIT $2  
  [["code", "fr"], ["LIMIT", 1]]
↳ app/helpers/application_helper.rb:7:in `current_language'
