# spec/models/<%= @lms_name.underscore %>/<%= name.underscore %>_spec.rb
require 'rails_helper'

RSpec.describe <%= @lms_name.classify %>::<%= name.classify %>, type: :model do
  let(:<%= name.underscore %>) { create(:<%= @lms_name.underscore %>_<%= name.underscore %>) }

  describe 'validations' do
    it { should validate_presence_of(:lms_id) }
    it { should validate_presence_of(:lms_name) }
    it { should validate_presence_of(:lms_data) }
    it { should validate_presence_of(:account) }
    it { should validate_presence_of(:<%= options[:belongs_to].underscore %>) }
  end

  describe 'associations' do
    it { should belong_to(:account) }
    it { should belong_to(:<%= options[:belongs_to].underscore %>).class_name('<%= options[:belongs_to].classify %>') }
  end

  describe 'instance methods' do
    # Add your instance method tests here
  end

  describe 'class methods' do
    # Add your class method tests here
  end
end
