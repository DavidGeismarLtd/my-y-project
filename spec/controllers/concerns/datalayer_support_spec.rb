# require 'rails_helper'
#
# RSpec.describe DatalayerSupport, type: :controller do
#   pending
#   let!(:account) do
#     create(
#       :account,
#       :with_active_premium_plan,
#       :with_global_config,
#       :with_shop,
#       subdomain: 'test-program'
#     )
#   end
#
#   let(:informatique_skill) do
#     create(:skill, yunoo_name: 'informatique', account: account)
#   end
#
#   let(:java_skill) do
#     create(:skill, yunoo_name: 'java', account: account)
#   end
#
#   let(:social_skill) do
#     create(:skill, yunoo_name: 'social', account: account)
#   end
#
#   let(:program) do
#     create(:three_sixty_learning_program, account: account)
#   end
#
#   let!(:learning_items_skills) do
#     [
#       create(
#         :learning_items_skill,
#         account: account,
#         learning_item: program,
#         skill: informatique_skill,
#         visible: true
#       ),
#       create(
#         :learning_items_skill,
#         account: account,
#         learning_item: program,
#         skill: java_skill,
#         visible: true
#       ),
#       create(
#         :learning_items_skill,
#         account: account,
#         learning_item: program,
#         skill: social_skill,
#         visible: false
#       )
#     ]
#   end
#
#   let(:product) do
#     create(:product, learning_item: program, account: account, price_cents: 2000, yunoo_title: 'new program')
#   end
#
#   let(:controller_name) { 'fake' }
#   let(:action_name) { 'test' }
#
#   controller(ApplicationController) do
#     # module included dynamicaly below
#   end
#
#   let(:controller_class) { controller.class }
#
#   before do
#     allow(controller_class).to receive(:controller_name).and_return(controller_name)
#     controller_class.send(:include, described_class)
#     # allow(controller).to receive(:product).and_return(product)
#     allow(controller).to receive(:controller_name).and_return(controller_name)
#     allow(controller).to receive(:action_name).and_return(action_name)
#     allow(controller).to receive(:current_tenant).and_return(account)
#   end
#
#   describe '#datalayer_actions_payload' do
#     pending
#     context 'programs controller' do
#       let(:controller_name) { 'programs' }
#
#       context 'show action' do
#         before { controller.instance_variable_set(:@product, product) }
#
#         let(:action_name) { 'show' }
#
#         it 'returns the correct payload' do
#           pending
#           expect(
#             controller.send(:datalayer_actions_payload)
#           ).to eq({
#                     event: 'view_item',
#                     items: [{
#                       item_id: product.id,
#                       item_name: 'new program',
#                       currency: 'EUR',
#                       index: 0,
#                       item_category: 'informatique, java',
#                       price: 2000,
#                       quantity: 1
#                     }]
#                   })
#         end
#       end
#     end
#
#     context 'registrations controller' do
#       pending
#       let(:controller_name) { 'registrations' }
#
#       context 'create action' do
#         pending
#         let(:action_name) { 'create' }
#
#         it 'returns the correct payload' do
#           pending
#           expect(
#             controller.send(:datalayer_actions_payload)
#           ).to eq({
#                     event: 'sign_up'
#                   })
#         end
#       end
#     end
#
#     context 'sessions controller' do
#       pending
#       let(:controller_name) { 'sessions' }
#
#       context 'create action' do
#         pending
#         let(:action_name) { 'create' }
#
#         it 'returns the correct payload' do
#           pending
#           expect(
#             controller.send(:datalayer_actions_payload)
#           ).to eq({
#                     event: 'sign_in'
#                   })
#         end
#       end
#     end
#
#     context 'carts controller' do
#       let(:controller_name) { 'carts' }
#       before { controller.instance_variable_set(:@product, product) }
#
#       context 'show action' do
#         before do
#           allow(controller).to receive(:cart_items_for_gtm).and_return(
#             [{
#               index: 0,
#               item_id: product.id,
#               item_name: 'new program',
#               currency: 'EUR',
#               item_category: 'informatique, java',
#               price: 2000,
#               quantity: 1
#             }]
#           )
#         end
#         let(:action_name) { 'show' }
#
#         it 'returns the correct payload' do
#           pending
#           expect(
#             controller.send(:datalayer_actions_payload)
#           ).to eq({
#                     event: 'view_cart',
#                     items: [{
#                       index: 0,
#                       item_id: product.id,
#                       item_name: 'new program',
#                       currency: 'EUR',
#                       item_category: 'informatique, java',
#                       price: 2000,
#                       quantity: 1
#                     }]
#                   })
#         end
#       end
#
#       context 'add action' do
#         let(:action_name) { 'add' }
#
#         it 'returns the correct payload' do
#           pending
#           expect(
#             controller.send(:datalayer_actions_payload)
#           ).to eq({
#                     event: 'add_to_cart',
#                     items: [{
#                       index: 0,
#                       item_id: product.id,
#                       item_name: 'new program',
#                       currency: 'EUR',
#                       item_category: 'informatique, java',
#                       price: 2000,
#                       quantity: 1
#                     }]
#                   })
#         end
#       end
#
#       context 'remove action' do
#         let(:action_name) { 'remove' }
#
#         it 'returns the correct payload' do
#           pending
#           expect(
#             controller.send(:datalayer_actions_payload)
#           ).to eq({
#                     event: 'remove_from_cart',
#                     items: [{
#                       index: 0,
#                       item_id: product.id,
#                       item_name: 'new program',
#                       currency: 'EUR',
#                       item_category: 'informatique, java',
#                       price: 2000,
#                       quantity: 1
#                     }]
#                   })
#         end
#       end
#     end
#
#     context 'tickets controller' do
#       let(:controller_name) { 'tickets' }
#
#       context 'create action' do
#         let(:action_name) { 'create' }
#
#         it 'returns the correct payload' do
#           pending
#           expect(
#             controller.send(:datalayer_actions_payload)
#           ).to eq({
#                     event: 'form_submitted'
#                   })
#         end
#       end
#     end
#   end
# end
