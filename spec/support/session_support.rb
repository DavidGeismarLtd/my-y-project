module Test
  module SessionSupport
    def set_session(vars = {})
      post 'http://subdomain.lvh.me:3000/test/session', params: { session_vars: vars }
      expect(response).to have_http_status(:created)

      # vars.each_key do |var|
      #   expect(session[var]).to be_present
      # end
    end
  end
end
