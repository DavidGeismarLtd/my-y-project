module Seed
  class CreateProductsService < ApplicationService
    attr_accessor :account, :sync_stripe

    def initialize(account:, sync_stripe: false)
      self.account = account
      self.sync_stripe = sync_stripe
    end

    def call
      products_data.each do |product_data|
        faqs = create_frequently_asked_questions(product_data.delete('frequently_asked_questions'))
        arguments = create_arguments(product_data.delete('arguments'))
        testimonials = create_testimonials(product_data.delete('testimonials'))
        author = create_author(product_data.delete('author'))
        skills = create_skills(product_data.delete('skills'))
        categories = create_categories(product_data.delete('categories'))
        learning_item = fetch_learning_item(product_data.delete('learning_item_type'),
                                            product_data.delete('learning_item_lms_id'))
        image_cover_url = product_data.delete('image_cover')
        product_data.merge!(
          account_id: account.id,
          author_id: author.id,
          learning_item:
        )
        product = Product.new(product_data)
        product.skip_sync_stripe = !sync_stripe

        if product.save!
          create_associations(
            product,
            faqs,
            arguments,
            testimonials,
            skills,
            categories
          )
        end
        attach_image(product, image_cover_url, :image_cover)
      end
    end

    private

    def create_associations(product, faqs, arguments, testimonials, skills, categories)
      # might be a good idea to remove account_id from the join tables
      categories.each do |category|
        CategoriesProduct.find_or_create_by!(product:, category:, account_id: account.id)
      end
      arguments.each do |argument|
        ArgumentsArgumentable.find_or_create_by!(argument:, argumentable: product)
      end
      testimonials.each do |testimonial|
        ProductsTestimonial.find_or_create_by!(product:, testimonial:, account_id: account.id)
      end
      faqs.each do |faq|
        FrequentlyAskedQuestionsProduct.find_or_create_by!(product:, frequently_asked_question: faq,
                                                           account_id: account.id)
      end
      skills.each do |skill|
        ProductsSkill.find_or_create_by!(product:, skill:)
      end
    end

    def fetch_learning_item(learning_item_type, learning_item_lms_id)
      learning_item_type.constantize.find_by!(lms_id: learning_item_lms_id, account_id: account.id)
    end

    def create_frequently_asked_questions(data)
      data.map do |faq_data|
        FrequentlyAskedQuestion.find_or_create_by!(identifier: faq_data['identifier'], account_id: account.id) do |faq|
          faq.yunoo_title_fr = faq_data['yunoo_title_fr']
          faq.yunoo_title_en = faq_data['yunoo_title_en']
          faq.content_fr = faq_data['content_fr']
          faq.content_en = faq_data['content_en']
        end
      end.compact
    end

    def create_arguments(data)
      data.map do |argument_data|
        Argument.find_or_create_by!(identifier: argument_data['identifier'], account_id: account.id) do |argument|
          argument.description_fr = argument_data['description_fr']
          argument.description_en = argument_data['description_en']
        end
      end
    end

    def create_testimonials(data)
      data.map do |testimonial_data|
        image_url = testimonial_data.delete('image')
        testimonial = Testimonial.find_or_create_by!(identifier: testimonial_data['identifier'],
                                                     account_id: account.id) do |testimonial|
          testimonial.content_fr = testimonial_data['content_fr']
          testimonial.content_en = testimonial_data['content_en']
          testimonial.learner_title_fr = testimonial_data['learner_title_fr']
          testimonial.learner_title_en = testimonial_data['learner_title_en']
          # attach image
        end
        attach_image(testimonial, image_url, :image)
        testimonial
      end.compact
    end

    def create_author(data)
      image_url = data.delete('avatar')
      author = Author.find_or_initialize_by(email: data['email'], account_id: account.id) do |a|
        a.first_name = data['first_name']
        a.last_name = data['last_name']
        a.linkedin_url = data['linkedin_url']
        a.twitter_url = data['twitter_url']
        a.headline_fr = data['headline_fr']
        a.bio_fr = data['bio_fr']
        a.bio_en = data['bio_en']
      end

      attach_image(author, image_url, :avatar)
      author.save!
      author
    end

    def create_skills(data)
      data.map do |skill_data|
        identifier = skill_data['yunoo_name_fr'].parameterize
        Skill.find_or_create_by!(identifier:, account_id: account.id) do |skill|
          skill.identifier = identifier
          skill.yunoo_name_fr = skill_data['yunoo_name_fr']
          skill.yunoo_name_en = skill_data['yunoo_name_en']
        end
      end.compact
    end

    def create_categories(data)
      data.map do |category_data|
        identifier = category_data['name_fr'].parameterize
        category_data.merge!(account_id: account.id)
        image_url = category_data.delete('image')
        category = Category.find_or_create_by!(identifier:, account_id: account.id) do |category|
          category.name_fr = category_data['name_fr']
          category.name_en = category_data['name_en']
          category.description_fr = category_data['description_fr']
          category.description_en = category_data['description_en']
        end
        attach_image(category, image_url, :image)
        category
      end.compact
    end

    def attach_image(instance, image_cover_url, image_method)
      downloaded_image = URI.open(image_cover_url)
      instance.send(image_method).attach(
        io: downloaded_image,
        filename: File.basename(URI.parse(image_cover_url).path),
        content_type: downloaded_image.content_type
      )
    rescue OpenURI::HTTPError => e
      Rails.logger.error("Error while attaching image to #{instance.class.name} with id #{instance.id}: #{image_cover_url} not found")
    end

    def products_data
      return @products_data if @products_data.present?

      base_file_path = Rails.root.join('app', 'demo_data', 'base_products.yml')
      account_file_path = Rails.root.join('app', 'demo_data', "#{account.lms_type}_products.yml")

      base_data = YAML.load_file(base_file_path)
      account_data = File.exist?(account_file_path) ? YAML.load_file(account_file_path) : []

      # Merge the base data with the account-specific data
      @products_data = base_data.map.with_index do |base_product, index|
        account_product = account_data[index] || {}
        base_product.merge(account_product)
      end
    end
  end
end
