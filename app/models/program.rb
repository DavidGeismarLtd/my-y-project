# frozen_string_literal: true

class Program < ApplicationRecord
  default_scope { order(position: :asc, updated_at: :desc) }
  has_many :products, dependent: :nullify, as: :item
  belongs_to :group, optional: true
  has_and_belongs_to_many :arguments
  has_one_attached :image_cover
  belongs_to :author
  belongs_to :category, optional: true
  with_options(on: :published) do |published|
    published.validates :headline, :description, :category, :group, :duration_in_hours, presence: true
  end
  with_options(on: %i[published draft]) do |draft|
    draft.validates_length_of :title, maximum: 100
    draft.validates_length_of :headline, maximum: 255
  end
  with_options(on: %i[import draft published]) do |at_import|
    at_import.validates :title, :author, presence: true
  end
  store_accessor :lms_data, :name, :elements
  scope :featured, -> { published.with_product.where(featured: true) }
  scope :not_published, -> { where(published: false) }
  scope :published, -> { where(published: true) }
  scope :with_product, -> { joins(:products) }
  delegate :price_in_euros, to: :active_product
  delegate :price_in_cents, to: :active_product
  delegate :dpc?, to: :category
  delegate :masterclass?, to: :category
  delegate :university_certification?, to: :category

  def self.import_from_360(client)
    client.get_templates
  end

  def self.create_or_update_from_360(lms_program, _lms_client = nil)
    existing_zed_program = find_by_lms_id(lms_program['_id'])
    if existing_zed_program
      existing_zed_program.update_attribute('lms_data', lms_program)
    else
      new(
        title: lms_program['name'],
        lms_data: lms_program,
        author_id: Author.find_by_email(
          lms_program['author']
        )&.id || Author.new(
          email: lms_program['author']
        ).save(validate: false)
      ).save!(context: :import)
    end
  end

  def self.find_by_lms_group_id(lms_group_id, lms_client)
    lms_program_session = lms_client.get_group_programs(lms_group_id).first
    return unless lms_program_session

    find_by_lms_id(lms_program_session['programTemplate'])
  end

  def self.find_by_lms_id(lms_program_id)
    where(
      'lms_data @> ?',
      { _id: lms_program_id }.to_json
    ).first
  end

  def get_group_program(lms_group_id)
    lms_program_session = @client.get_group_programs(lms_group_id).first
    return unless lms_program_session

    existing_program(lms_program_session['programTemplate'])
  end

  def active_product
    products&.last
  end
end
