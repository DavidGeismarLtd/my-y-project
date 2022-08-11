require 'rails_helper'
require_relative 'shared_context'

RSpec.describe Organizations::RegisterCollaboratorToLearningItemService do
  include_context 'register_collaborator_to_learning_item_context'
  context 'when errors' do
    context 'ActiveRecord::RecordInvalid' do
      it 'should raise an error' do
        expect { subject }.to raise_error(
          Organizations::RegisterCollaboratorToLearningItemError,
          I18n.t('errors.unsufficient_credit_or_budget')
        )
      end
    end

    context 'Exceptions::FindOrCreateCollaboratorOn360ServiceError' do
      it 'should raise an error' do
        expect { subject }.to raise_error(
          Organizations::RegisterCollaboratorToLearningItemError,
          I18n.t('errors.unsufficient_credit_or_budget')
        )
      end
    end

    context 'Exceptions::InsufficientCreditOrBudgetErrorForOperation' do
      it 'should raise an error' do
        expect { subject }.to raise_error(
          Organizations::RegisterCollaboratorToLearningItemError,
          I18n.t('errors.unsufficient_credit_or_budget')
        )
      end
    end

    context 'Exceptions::RegisterLearnerToLearningItemError' do
      it 'should raise an error' do
        expect { subject }.to raise_error(
          Organizations::RegisterCollaboratorToLearningItemError,
          I18n.t('errors.unsufficient_credit_or_budget')
        )
      end
    end
  end
end
