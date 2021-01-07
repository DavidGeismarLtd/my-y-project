# frozen_string_literal: true
require 'rails_helper'
describe Sync360ZedentalService do
  before do
    allow_any_instance_of(Learning360::Client).to receive(:get_templates)
      .and_return(
        [
          {
            '_id' => '5f58f89755fcd368997fbcf9',
            'name' => " Parodontologie\n",
            'description' => 'Un cours de parodonto'
          }
        ]
      )
    allow_any_instance_of(Learning360::Client).to receive(:get_groups)
      .and_return(
        [
          {
            '_id' => '5f760c123b0aa8974e155335',
            'name' => 'Les auteurs  de Zedental',
            'public' => false,
            'parent' => '5e3fcc75ed7c2c8812bfaf97'
          }
        ]
      )

    allow_any_instance_of(Learning360::Client).to receive(:get_group_programs)
      .and_return(
        [
          {
            '_id' => '5ff5787ad215535086122c48',
            'author' => 'cath.djian1@gmail.com',
            'endDate' => '2021-01-31T08:44:00.000Z',
            'hasUserLimit' => false,
            'name' => 'parcours test',
            'programTemplate' => '5f58f89755fcd368997fbcf9',
            'skills' => [],
            'startDate' => '2021-01-06T08:44:00.000Z',
            'tutors' => ['cath.djian1@gmail.com'],
            'description' => '',
            'programDuration' => nil,
            'sessionCustom' => '',
            'templateCustom' => '',
            'validateRegistrations' => false
          }
        ]
      )
    described_class.call
  end
  context 'resources dont exist' do
    it 'creates the programs' do
      expect(Program.first.lms_data['_id']).to eq '5f58f89755fcd368997fbcf9'
    end

    it 'creates the groups' do
      expect(Group.first.lms_data['_id']).to eq '5f760c123b0aa8974e155335'
    end

    it 'associates the group ot the right Program' do
      group_program = Group.first.program
      expect(group_program.lms_data['_id']).to eq '5f58f89755fcd368997fbcf9'
    end
  end

  context 'resources exist already' do
    it 'updates the program'

    it 'updates the group'
  end
end
