# spec/requests/yunoo/paths_controller_spec.rb
require 'rails_helper'
require_relative '../shared_context'

RSpec.describe Yunoo::PathsController, type: :request, skip: 'skip' do
  pending 'Marking all tests as pending'
  include_context 'requests_context'

  let(:admin) { create(:user, :manager, account:) }
  let(:regular_user) { create(:user, account:) }
  let(:other_user) { create(:user, account:) }
  let(:path) { create(:yunoo_path, account:) }
  let(:unauthorized_path) { create(:yunoo_path, account:) }

  describe 'GET #show' do
    context 'when the user is authorized' do
      it 'allows an admin to view the path' do
        sign_in admin
        get yunoo_path_path(I18n.locale, path)

        expect(response).to have_http_status(:success)
        expect(assigns(:path)).to eq(path)
      end

      it 'allows a regular user with access to view the path' do
        create(:registration, user: regular_user, learning_item: path, access_status: 'granted', account:)
        sign_in regular_user
        get yunoo_path_path(I18n.locale, path)

        expect(response).to have_http_status(:success)
        expect(assigns(:path)).to eq(path)
      end
    end

    context 'when the user is not authorized' do
      it 'prevents access to the path' do
        sign_in other_user
        get yunoo_path_path(I18n.locale, unauthorized_path)

        expect(response).to have_http_status(:found) # Adjust as per your authorization setup
      end
    end
  end

  describe 'GET #index' do
    let!(:other_paths) { create_list(:yunoo_path, 2, account:) }

    context 'when the user is authorized' do
      it 'shows all paths to an admin user' do
        sign_in admin
        get yunoo_paths_path(I18n.locale)

        expect(response).to have_http_status(:success)
        expect(assigns(:paths)).to include(*other_paths)
      end

      it 'shows accessible paths to a regular user' do
        other_paths.each do |p|
          create(:registration, user: regular_user, learning_item: p, access_status: 'granted', account:)
        end
        sign_in regular_user
        get yunoo_paths_path(I18n.locale)

        expect(response).to have_http_status(:success)
        expect(assigns(:paths)).to match_array(other_paths)
      end
    end

    context 'when the user is not authorized' do
      it 'does not show paths the user has no access to' do
        sign_in other_user
        get yunoo_paths_path(I18n.locale)

        expect(response).to have_http_status(:success)
        expect(assigns(:paths)).to be_empty
      end
    end
  end

  describe 'GET #show_step' do
    # Assuming steps are created for the path
    let(:step) { path.paths_steps.first }

    context 'when the user is authorized' do
      it 'allows the user to view a specific step of a path' do
        sign_in admin
        get yunoo_path_step_path(I18n.locale, path_id: path.id, id: step.id)

        expect(response).to have_http_status(:success)
        # Validate assigns
      end
    end

    # Add context for unauthorized access if needed
  end

  describe 'POST #finish' do
    context 'when the user is authorized' do
      it 'completes the finish action for a path' do
        sign_in admin
        get finish_yunoo_path_path(I18n.locale, path)

        expect(response).to be_successful # Adjust as per your action logic
      end
    end

    # Add context for unauthorized access if needed
  end
end
