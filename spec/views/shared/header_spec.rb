describe 'shared - header' do
  context 'logged in as a user with no registrations' do
    it 'doesnt display Espace Pedagogique button'
  end

  context 'logged in as a user with registrations' do
    context 'with lms_base url set' do
      it 'displays the Espace Pédagogique button directly pointing to lms_base_url'
    end

    context 'with lms_base_url and sso_secret set' do
      it 'displays the Espace Pédagogique button pointing to sso_path'
    end
  end
end
