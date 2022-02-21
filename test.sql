SELECT "programs".*
FROM "programs"

INNER JOIN "mobility_text_translations"
  ON "mobility_text_translations"."translatable_type" = 'Program'
  AND "mobility_text_translations"."key" = 'yunoo_title'
  AND "mobility_text_translations"."translatable_id" = "programs"."id"

INNER JOIN "mobility_string_translations"
  ON "mobility_string_translations"."translatable_type" = 'Program'
  AND "mobility_string_translations"."key" = 'yunoo_title'
  AND "mobility_string_translations"."translatable_id" = "programs"."id"

WHERE "programs"."account_id" = 38
  AND "mobility_text_translations"."key" = 'yunoo_title'
  AND "mobility_text_translations"."translatable_type" = 'Program'
  AND "mobility_text_translations"."value" LIKE '%commerce%'
