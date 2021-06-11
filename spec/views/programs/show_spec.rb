describe 'Programs#show' do
  context 'program published and has a product and in session mode auto' do
    let(:program) { create(:program, :published, :with_product) }
    it 'renders the program_buy_cta' do
      render 'programs#show'
      expect(page).to have_content('acheter')
    end
  end

  context 'program published, has a product and in session mode selectable' do
    it 'renders the session selectable cta'
  end

  context 'program published and has no product' do
    let(:program) { create(:program, :published) }
    it 'doesnt render the program_buy_cta'

    context 'program has an upcoming session' do
      let(:session) { create(:session, program: program)}
      it 'renders the upcoming tag' do
      end
    end
  end

  context 'program is upcoming status' do
    context 'program has no upcoming date' do
      it 'should show the upcoming tag'
    end
    context 'program has an upcoming date' do
      it 'should show the upcoming date'
    end
    context 'program has a session in the future' do
      it 'should show the session start date'
    end
  end

  context 'program with courses_program' do
    it
  end
end
