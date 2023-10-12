# require 'rails_helper'

# RSpec.describe Seed::CreateProductDependenciesService, type: :service do
#   let(:account_id) { 'account_123' }
#   let(:service) do
#     described_class.new(
#       account_id: account_id,
#       openai: true,
#       sync_stripe: true,
#       context: 'some_context',
#       industry: 'some_industry'
#     )
#   end

#   describe '#initialize' do
#     it 'initializes attributes correctly' do
#       expect(service.account_id).to eq(account_id)
#       expect(service.openai).to be_truthy
#       expect(service.sync_stripe).to be_truthy
#       expect(service.context).to eq('some_context')
#       expect(service.industry).to eq('some_industry')
#     end
#   end

#   describe '#call' do
#     before do
#       allow(service).to receive(:fetch_data_from_yaml).and_return([{}])
#       allow(CreateDependencyJob).to receive(:perform_later)
#     end

#     it 'sets jobs_counter in redis' do
#       expect($redis).to receive(:set).with("jobs_counter:#{account_id}", anything)
#       service.call
#     end

#     it 'calls CreateDependencyJob with correct parameters' do
#       service.call
#       expect(CreateDependencyJob).to have_received(:perform_later).with(
#         anything,
#         hash_including(
#           data: {},
#           account_id: account_id,
#           openai: true,
#           context: 'some_context',
#           industry: 'some_industry',
#           sync_stripe: true
#         )
#       )
#     end
#   end
# end
