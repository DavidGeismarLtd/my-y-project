# frozen_string_literal: true

# TODO: add logs
namespace :groups do
  desc 'create group products'
  task create_group_products: :environment do
    Program.find_each do |program|
      if program.groups.present?
        products = Product.where(learning_item: program)
        program.groups.each do |group|
          products.each do |product|
            GroupsProduct.create(
              group: group,
              product: product,
              account: product.account
            )
          end
        end
      end
    end
  end

  task migrate_group_products_to_group_items: :environment do
    GroupsProduct.find_each do |groups_product|
      GroupItem.create(
        group: groups_product.three_sixty_learning_group,
        item: groups_product.product,
        account: groups_product.account
      )
    end
  end
end
